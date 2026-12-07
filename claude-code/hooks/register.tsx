// dotcom.os for Claude Code.
//
// - a stock-ticker status line: your 5-hour and weekly limits, context and
//   what this session has burned, with a MARGIN CALL when you run low
// - dot-com words for the spinner and the "took 3s" line
// - a dotcom.os welcome banner with a made-up headline
// - /dotcom: your account statement
// - writes your limits to ~/.config/dotcom-os/claude-limits, so the zsh
//   theme's `dotcom claude` and prompt badge can show them too
//
// Colors follow the dotcom.os theme your terminal uses.

import type { EngineInterface, Register } from 'claude-code'

type Limit = { kind: string; percentUsed: number; resetsAt?: string }
type Reading = { limits: Limit[]; context?: number; usd?: number }

// user dir branch spark error dim text, from themes.zsh
const THEMES: Record<string, string[]> = {
  'soft-silver': ['#c5b8ef', '#8fb3ff', '#9fd3a8', '#e8b4d8', '#f08a8a', '#6b7792', '#e7ecf5'],
  'aqua-night': ['#3fa9ff', '#ff9a2e', '#a6e22e', '#ff6ac1', '#ff5f57', '#5d6c88', '#eef3fb'],
  ice: ['#7fe7ff', '#e6f1ff', '#9be38a', '#c9a7ff', '#ff6b81', '#557080', '#f0f7ff'],
  sunset: ['#ff7bd5', '#ffb86b', '#7fe7ff', '#ffe66d', '#ff5f87', '#7d72a0', '#ffffff'],
  bondi: ['#00788a', '#c45f0c', '#3b7f14', '#8a4fd0', '#c8322a', '#8aa3ab', '#10262e'],
  geocities: ['#ff00ff', '#00ffff', '#00ff00', '#ffff00', '#ff3333', '#808080', '#ffffff'],
  irc: ['#55ffff', '#ffff55', '#55ff55', '#ff55ff', '#ff5555', '#6a6a6a', '#ffffff'],
  dos: ['#000080', '#000000', '#800000', '#006e6e', '#a00000', '#5a5a5a', '#000080'],
  ticker: ['#ffb000', '#4fc3ff', '#3ddc84', '#ffb000', '#ff4040', '#6a6a6a', '#ffffff'],
  matrix: ['#b6ff9e', '#5cff5c', '#2fd12f', '#b6ff9e', '#ff6b6b', '#3d7a3d', '#d8ffd8'],
  pager: ['#0c1208', '#1d2614', '#26331a', '#0c1208', '#4a1010', '#4f5b37', '#0c1208'],
  win98: ['#ffff7f', '#ffffff', '#ffffff', '#ffff7f', '#ffff7f', '#ffffff', '#ffffff'],
  winamp: ['#3cff3c', '#3cff3c', '#7fd6ff', '#d6ff3c', '#ff9f3c', '#7fb87f', '#ffffff'],
  receipt: ['#2b2b2b', '#2b2b2b', '#2b2b2b', '#8a5a00', '#b3261e', '#6f6857', '#2b2b2b'],
  arcade: ['#ffffff', '#ffffff', '#00e5ff', '#ff8fe0', '#ff4d4d', '#9f9ab8', '#ffffff'],
  blueprint: ['#ffffff', '#ffffff', '#ffe08a', '#ffe08a', '#ffc2b3', '#8fb8e3', '#ffffff'],
  metro: ['#ffffff', '#ffffff', '#2fbf71', '#f2b84b', '#ff6b6b', '#8b939f', '#ffffff'],
  heist: ['#ffffff', '#ffffff', '#ffffff', '#ff4d56', '#ff4d56', '#b8b8b8', '#ffffff'],
  spreadsheet: ['#1f1f1f', '#1f1f1f', '#1f1f1f', '#b06000', '#b3261e', '#5f6368', '#1f1f1f'],
  vitals: ['#ffffff', '#ffffff', '#6ad7ff', '#ffc857', '#ff5a5a', '#7f968a', '#ffffff'],
  mission: ['#ffffff', '#ffb000', '#7fd0ff', '#ffb000', '#ff8a80', '#8a96b0', '#ffffff'],
  script: ['#c9b27c', '#ffffff', '#ffffff', '#ffffff', '#ff9a8c', '#a39d90', '#ffffff'],
  weather: ['#ffffff', '#ffffff', '#cdd8e6', '#ffcc4d', '#ffcc4d', '#8fa3bb', '#ffffff'],
  pill: ['#c4b5fd', '#a78bfa', '#86efac', '#fcd34d', '#fca5a5', '#8b8b99', '#e4e4ec'],
  swiss: ['#111111', '#111111', '#111111', '#111111', '#c8001a', '#5f5f5a', '#111111'],
  http: ['#ffffff', '#ffffff', '#9ece6a', '#e0af68', '#ff6b6b', '#858d9c', '#ffffff'],
  dialup: ['#ffffff', '#ffffff', '#7fd1ff', '#7fd1ff', '#ff6b6b', '#8a93a6', '#ffffff'],
}

const SPINNER = [
  'Dialing up', 'Raising a Series B', 'Pivoting', 'Synergizing', 'Monetizing eyeballs',
  'Burning runway', 'Defragmenting', 'Buffering', 'Filing the S-1', 'Ringing the opening bell',
  'Disrupting the mailbox', 'Adding .com to the name', 'Installing 14 toolbars',
  'Updating the visitor counter', 'Uploading at 56k', 'Rewriting the business plan',
  'Waiting for the modem', 'Ordering more beanbags', 'Leveraging synergies', 'Going viral',
]
const DONE = ['Burned', 'Raised', 'Pivoted', 'Monetized', 'Synergized', "IPO'd", 'Downloaded', 'Disrupted', 'Shipped', 'Leveraged']
const HEADLINES = [
  'Y2K bug still not found; engineers keep looking',
  'Analysts rename $0 revenue "pre-profit"',
  'Startup hires 400 people before deciding what it does',
  'Eyeballs now accepted as currency in Silicon Valley',
  'Company adds .com to its name, stock triples',
  'Engineer finds the Y2K bug; it was a sticky note',
  'Burn rate exceeds speed of light; physicists baffled',
  'Venture capitalists fund each other in an infinite loop',
  'AI startup raises $80M to count its own tokens',
  'Assistant writes code, asks for stock options',
]

// the same word for the same turn, a different one for the next
const pick = (list: readonly string[], seed: string) => {
  let n = 0
  for (const ch of seed) n = (n * 31 + ch.charCodeAt(0)) >>> 0
  return list[n % list.length] ?? list[0]!
}

const bar = (pct: number, width = 16) => {
  const filled = Math.max(0, Math.min(width, Math.round((pct / 100) * width)))
  return '█'.repeat(filled) + '░'.repeat(width - filled)
}

const whenResets = (iso?: string) => {
  if (!iso) return ''
  const at = new Date(iso)
  if (Number.isNaN(at.getTime())) return ''
  const hours = (at.getTime() - Date.now()) / 3_600_000
  const time = at.toLocaleTimeString('en-US', { hour: 'numeric', minute: '2-digit' }).toLowerCase()
  return hours < 20 ? `resets ${time}` : `resets ${at.toLocaleDateString('en-US', { weekday: 'short' })} ${time}`
}

const configDir = async ($: EngineInterface) =>
  (await $.env.get('XDG_CONFIG_HOME')) ?? `${await $.env.get('HOME')}/.config`

// hands the figures to the zsh theme
async function saveReading($: EngineInterface, reading: Reading) {
  const lines = [`updated=${Date.now()}`]
  for (const l of reading.limits) {
    lines.push(`${l.kind}=${l.percentUsed}`)
    if (l.resetsAt) lines.push(`${l.kind}_resets=${l.resetsAt}`)
  }
  if (reading.context !== undefined) lines.push(`context=${reading.context}`)
  if (reading.usd !== undefined) lines.push(`session_usd=${reading.usd.toFixed(2)}`)
  try {
    await $.fs.write(`${await configDir($)}/dotcom-os/claude-limits`, lines.join('\n') + '\n')
  } catch {
    // nowhere to write: the status line still works
  }
}

// the dotcom.os theme the terminal uses, from its settings file
async function terminalTheme($: EngineInterface) {
  try {
    const config = await $.fs.read(`${await configDir($)}/dotcom-os/config`)
    const text = typeof config === 'string' ? config : ''
    return /^DOTCOM_THEME=(.+)$/m.exec(text)?.[1]?.trim()
  } catch {
    return undefined
  }
}

export const register: Register = on => {
  let colors = THEMES['soft-silver']!
  let reading: Reading = { limits: [] }
  let warned = new Set<string>()

  const limit = (kind: string) => reading.limits.find(l => l.kind === kind)

  const market = () => {
    const worst = Math.max(0, ...reading.limits.map(l => l.percentUsed))
    if (worst >= 100) return { word: 'TRADING HALTED', color: colors[4]! }
    if (worst >= 80) return { word: 'MARGIN CALL', color: colors[4]! }
    return { word: 'MARKET OPEN', color: colors[2]! }
  }

  const levelColor = (pct: number) => (pct >= 80 ? colors[4]! : pct >= 50 ? colors[3]! : colors[2]!)

  const statement = () => {
    const rows = ['dotcom.os · CLAUDE ACCOUNT STATEMENT', '']
    const five = limit('five_hour')
    const week = limit('seven_day')
    if (five) rows.push(`5-hour limit   ${bar(five.percentUsed)}  ${five.percentUsed}%   ${whenResets(five.resetsAt)}`)
    if (week) rows.push(`weekly limit   ${bar(week.percentUsed)}  ${week.percentUsed}%   ${whenResets(week.resetsAt)}`)
    if (!five && !week) rows.push('No limit readings yet: they arrive with the first reply, on a Claude subscription.')
    if (reading.context !== undefined) rows.push(`context        ${bar(reading.context)}  ${Math.round(reading.context)}%`)
    if (reading.usd !== undefined) rows.push(`burned this session: $${reading.usd.toFixed(2)} (an estimate, not the bill)`)
    rows.push('', `market status: ${market().word}`, 'All-time token totals: run `dotcom claude` in your terminal.')
    return rows.join('\n')
  }

  on('session.start', async ($, e, next) => {
    // match the terminal's dotcom.os theme
    // (lime and tangerine were folded into their near twins)
    const was: Record<string, string> = { lime: 'aqua-night', tangerine: 'sunset' }
    const found = await terminalTheme($)
    const theme = found && !THEMES[found] ? was[found] ?? found : found
    if (theme && THEMES[theme]) colors = THEMES[theme]!

    await $.command.register({ name: 'dotcom', description: 'Your Claude account statement, dot-com style' })

    const usage = await $.session.usage()
    reading = { limits: usage.rateLimits, context: usage.context.percent, usd: usage.cost?.usd }
    await saveReading($, reading)
    return next(e)
  })

  on('session.measure', async ($, e, next) => {
    reading = { limits: e.rateLimits, context: e.context.percent, usd: e.cost?.usd }
    await saveReading($, reading)

    for (const l of e.rateLimits) {
      const name = l.kind === 'five_hour' ? '5-hour' : l.kind === 'seven_day' ? 'weekly' : l.kind
      for (const [line, words] of [
        [100, 'TRADING HALTED'],
        [95, 'MARGIN CALL'],
        [80, 'Margin call'],
      ] as const) {
        const key = `${l.kind}:${line}`
        if (l.percentUsed >= line && !warned.has(key)) {
          warned.add(key)
          $.ui.toast(`${words}: your ${name} limit is ${l.percentUsed}% used. ${whenResets(l.resetsAt)}`)
          break
        }
      }
      // a window that reset can warn again
      if (l.percentUsed < 50) for (const line of [80, 95, 100]) warned.delete(`${l.kind}:${line}`)
    }
    return next(e)
  })

  on('command.run', { command: 'dotcom' }, async $ => {
    const usage = await $.session.usage()
    reading = { limits: usage.rateLimits, context: usage.context.percent, usd: usage.cost?.usd }
    return { text: statement() }
  })

  // ── the status line: you are $CLAUDE ─────────────────────────────────
  on('ui.render', { component: 'StatusLine' }, ($, e) => {
    const { Box, Text } = $.ui.resolve(e)
    if (e.props.maxRows < 1) return <Box />

    const user = colors[0]!
    const dim = colors[5]!
    const text = colors[6]!
    const five = limit('five_hour')
    const week = limit('seven_day')
    const m = market()

    // One line of text with styled pieces inside it, never separate boxes,
    // so it can't break across rows; a narrow window cuts it with "…".
    type Piece = { text: string; color: string; bold?: boolean }
    const pieces: Piece[] = [{ text: '$CLAUDE ', color: user, bold: true }]
    const add = (piece: Piece) => {
      if (pieces.length > 1) pieces.push({ text: ' · ', color: dim })
      pieces.push(piece)
    }
    add(five
      ? { text: `5h ${five.percentUsed}% ${five.percentUsed >= 50 ? '▲' : '▴'}`, color: levelColor(five.percentUsed) }
      : { text: '5h --', color: dim })
    add(week ? { text: `wk ${week.percentUsed}%`, color: levelColor(week.percentUsed) } : { text: 'wk --', color: dim })
    if (reading.context !== undefined) {
      add({ text: `ctx ${Math.round(reading.context)}%`, color: levelColor(reading.context) })
    }
    if (reading.usd !== undefined) add({ text: `$${reading.usd.toFixed(2)} burned`, color: text })
    add({ text: m.word, color: m.color, bold: true })

    return (
      <Box flexDirection="column">
        {e.props.text ? <Text>{e.props.text}</Text> : null}
        <Text wrap="end">
          {pieces.map((p, i) => (
            <Text key={String(i)} color={p.color} bold={p.bold}>
              {p.text}
            </Text>
          ))}
        </Text>
      </Box>
    )
  })

  // ── words ────────────────────────────────────────────────────────────
  on('ui.render', { component: 'Spinner' }, ($, e, next) =>
    next({ ...e, props: { ...e.props, word: pick(SPINNER, e.props.word), suffix: '…' } }),
  )

  on('ui.render', { component: 'TurnDuration' }, ($, e, next) =>
    next({ ...e, props: { ...e.props, word: pick(DONE, e.props.word) } }),
  )

  // ── welcome banner ───────────────────────────────────────────────────
  on('ui.render', { component: 'Welcome' }, ($, e) => {
    const { Box, Text } = $.ui.resolve(e)
    const [user, dir, branch, spark, , dim, text] = colors
    const headline = pick(HEADLINES, e.props.model + new Date().toDateString())
    const five = limit('five_hour')

    return (
      <Box flexDirection="column" borderStyle="round" borderColor={dim} paddingX={2}>
        <Text>
          <Text color={user} bold>dotcom.os</Text>
          <Text color={dim}> ── </Text>
          <Text color={text}>Claude Code {e.props.version}</Text>
          <Text color={dim}> ── </Text>
          <Text color={branch} bold>ONLINE</Text>
          <Text color={spark}> ✦</Text>
        </Text>
        <Text>
          <Text color={dim}>model </Text>
          <Text color={dir}>{e.props.model}</Text>
          {five ? <Text color={dim}>   5h limit {five.percentUsed}% used</Text> : null}
        </Text>
        <Text>
          <Text color={spark}>▸ </Text>
          <Text color={text}>{headline}</Text>
        </Text>
      </Box>
    )
  })
}
