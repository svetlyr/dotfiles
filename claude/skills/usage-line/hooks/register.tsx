import { atom, read, update } from 'claude-code'
import type { EngineInterface, Register } from 'claude-code'

import type { UsageLinePart } from '../types'

const parts = atom({ plugin: 'usage-line', key: 'parts' } as const, [])

const short = (n: number) =>
  n >= 1e6 ? `${+(n / 1e6).toFixed(1)}M` : `${Math.round(n / 1e3)}k`

// Ghostty Horizon palette
const HORIZON = { red: '#e95678', green: '#29d398', peach: '#fab795', blue: '#26bbd9', magenta: '#ee64ac', cyan: '#59e1e3' }

const color = ({ percent, color }: UsageLinePart) => (percent > 75 ? HORIZON.red : percent > 50 ? HORIZON.peach : color)

const measure = async ($: EngineInterface) => {
  const [model, { context, rateLimits }] = await Promise.all([$.session.model(), $.session.usage()])
  const tokens = context.tokens ?? 0
  const windows = [
    ['five_hour', 'session', HORIZON.green],
    ['seven_day', 'week', HORIZON.blue],
  ].flatMap(([kind, label, color]): UsageLinePart[] => {
    const limit = rateLimits.find(l => l.kind === kind)

    return limit ? [{ text: `${label} ${Math.round(limit.percentUsed)}%`, percent: limit.percentUsed, color }] : []
  })
  const next: UsageLinePart[] = [
    { text: model, percent: 0, color: HORIZON.magenta },
    { text: `${short(tokens)}/${short(context.window)}`, percent: (tokens / context.window) * 100, color: HORIZON.cyan },
    ...windows,
  ]

  await update($, parts, () => next)
}

export const register: Register = on => {
  on('session.start', async ($, e, next) => {
    await measure($)

    return next(e)
  })

  on('session.measure', async ($, e, next) => {
    await measure($)

    return next(e)
  })

  // The dim mode labels at the right of the prompt footer, drawn as our own
  // tree so each part takes its colour.
  on('ui.render', { component: 'SessionMode' }, async ($, e, next) => {
    const drawn = await read($, parts)

    if (drawn.length === 0) {
      return next(e)
    }

    const { Text } = $.ui.resolve(e)

    return (
      <Text dimColor>
        {e.props.modes.map(mode => `${mode} & `).join('')}
        {drawn.map((part, i) => (
          <Text key={part.text}>
            {i > 1 ? ' · ' : i === 1 ? ' ' : ''}
            <Text color={color(part)}>{part.text}</Text>
          </Text>
        ))}
      </Text>
    )
  })
}
