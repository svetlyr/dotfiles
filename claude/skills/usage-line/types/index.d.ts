export type UsageLinePart = { text: string; percent: number; color: string }

declare module 'claude-code' {
  interface PluginState {
    'usage-line': { parts: UsageLinePart[] }
  }
}
