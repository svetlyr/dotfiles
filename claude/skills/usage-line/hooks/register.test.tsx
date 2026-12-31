import { expect, test } from 'claude-code/testing'

test('the footer carries model, context fill and both limit percentages, each in its Horizon colour, peach past 50 and red past 75', async ($, on) => {
  on('session.model', () => ({ value: 'claude-opus-5-5' }))
  on('session.usage', () => ({
    value: {
      startedAt: 0,
      context: { tokens: 620400, window: 1000000 },
      rateLimits: [
        { kind: 'five_hour', percentUsed: 23.4 },
        { kind: 'seven_day', percentUsed: 81 },
        { kind: 'spend_limit', percentUsed: 5 },
      ],
    },
  }))
  on('session.measure', (_, e) => ({ changed: e.changed }))
  on('ui.render', { component: 'SessionMode' }, ($, e) => {
    const { Text } = $.ui.resolve(e)

    return <Text>{e.props.modes.join(' & ')}</Text>
  })

  await $.session.measure({ context: { window: 1000000 }, rateLimits: [], changed: ['context'] })
  const ui = await $.ui.mount({
    plugin: 'usage-line',
    surface: 'terminal',
    component: 'SessionMode',
    props: { modes: ['focus'] },
  })

  const texts = (await ui.findAll({ type: 'Text' })).map(t => [t.text, t.props.color])

  expect(texts).toContainEqual(['claude-opus-5-5', '#ee64ac'])
  expect(texts).toContainEqual(['620k/1M', '#fab795'])
  expect(texts).toContainEqual(['session 23%', '#29d398'])
  expect(texts).toContainEqual(['week 81%', '#e95678'])
})
