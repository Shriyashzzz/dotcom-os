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
  bondi: ['#3fd0d9', '#ffb070', '#9be37a', '#c8a2ff', '#ff7a6b', '#7d9fa5', '#eefafb'],
  geocities: ['#ff00ff', '#00ffff', '#00ff00', '#ffff00', '#ff3333', '#808080', '#ffffff'],
  irc: ['#55ffff', '#ffff55', '#55ff55', '#ff55ff', '#ff5555', '#6a6a6a', '#ffffff'],
  dos: ['#ffffff', '#c0c0c0', '#ffff55', '#55ffff', '#ff5555', '#8a8a8a', '#c0c0c0'],
  ticker: ['#ffb000', '#4fc3ff', '#3ddc84', '#ffb000', '#ff4040', '#6a6a6a', '#ffffff'],
  matrix: ['#b6ff9e', '#5cff5c', '#2fd12f', '#b6ff9e', '#ff6b6b', '#3d7a3d', '#d8ffd8'],
  pager: ['#d4f0bf', '#a8c98f', '#c2e0a8', '#d4f0bf', '#ff8a70', '#7c9a6d', '#d4f0bf'],
  win98: ['#ffff7f', '#ffffff', '#ffffff', '#ffff7f', '#ffff7f', '#ffffff', '#ffffff'],
  winamp: ['#3cff3c', '#3cff3c', '#7fd6ff', '#d6ff3c', '#ff9f3c', '#7fb87f', '#ffffff'],
  receipt: ['#f5efe2', '#f5efe2', '#e2d9c6', '#f0b45a', '#ff8a7a', '#a39a86', '#f5efe2'],
  arcade: ['#ffffff', '#ffffff', '#00e5ff', '#ff8fe0', '#ff4d4d', '#9f9ab8', '#ffffff'],
  blueprint: ['#ffffff', '#ffffff', '#ffe08a', '#ffe08a', '#ffc2b3', '#8fb8e3', '#ffffff'],
  metro: ['#ffffff', '#ffffff', '#2fbf71', '#f2b84b', '#ff6b6b', '#8b939f', '#ffffff'],
  heist: ['#ffffff', '#ffffff', '#ffffff', '#ff4d56', '#ff4d56', '#b8b8b8', '#ffffff'],
  spreadsheet: ['#d7dbe0', '#f3f5f7', '#d7dbe0', '#f0b45a', '#ff8a80', '#9aa1ab', '#f3f5f7'],
  vitals: ['#ffffff', '#ffffff', '#6ad7ff', '#ffc857', '#ff5a5a', '#7f968a', '#ffffff'],
  mission: ['#ffffff', '#ffb000', '#7fd0ff', '#ffb000', '#ff8a80', '#8a96b0', '#ffffff'],
  script: ['#c9b27c', '#ffffff', '#ffffff', '#ffffff', '#ff9a8c', '#a39d90', '#ffffff'],
  weather: ['#ffffff', '#ffffff', '#cdd8e6', '#ffcc4d', '#ffcc4d', '#8fa3bb', '#ffffff'],
  pill: ['#c4b5fd', '#a78bfa', '#86efac', '#fcd34d', '#fca5a5', '#8b8b99', '#e4e4ec'],
  swiss: ['#f2f2ee', '#ffffff', '#f2f2ee', '#f2f2ee', '#ff4b3e', '#9a9a94', '#ffffff'],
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

// ── the terminal's dotcom.os theme ───────────────────────────────────
// Read from its settings file (what `dotcom theme` saves) again and again,
// so a switch in the middle of a session shows up, and worked out the same
// way the shell does: auto by the clock, lime and tangerine as their near
// twins, your own themes from ~/.config/dotcom-os/themes, DOTCOM_COLOR_*.

let settings: Record<string, string> = {}
let ownThemes: Record<string, string[]> = {}
let readAt = 0

const FOLDED: Record<string, string> = { lime: 'aqua-night', tangerine: 'sunset' }
const ROLES = ['user', 'dir', 'branch', 'spark', 'error', 'dim', 'text']
const HEX = /^#[0-9a-fA-F]{6}$/

const asText = (x: unknown) => (typeof x === 'string' ? x : '')
const hour = (value: string | undefined, fallback: number) => {
  const n = Number.parseInt(value ?? '', 10)
  return Number.isFinite(n) ? n : fallback
}

async function readSettings($: EngineInterface) {
  readAt = Date.now()
  const dir = `${await configDir($)}/dotcom-os`
  const next: Record<string, string> = {}
  try {
    for (const line of asText(await $.fs.read(`${dir}/config`)).split('\n')) {
      const m = /^(DOTCOM_[A-Z_]+)=(.*)$/.exec(line.trim())
      if (m) next[m[1]!] = m[2]!.trim().replace(/^(['"])(.*)\1$/, '$2')
    }
  } catch {
    // no settings yet: the defaults
  }
  // a theme you made yourself, read when one is in use
  const own: Record<string, string[]> = {}
  for (const name of [next.DOTCOM_THEME, next.DOTCOM_THEME_DAY, next.DOTCOM_THEME_NIGHT]) {
    if (!name || THEMES[name] || own[name] || !/^[a-z0-9][a-z0-9-]{0,23}$/.test(name)) continue
    try {
      const keys: Record<string, string> = {}
      for (const line of asText(await $.fs.read(`${dir}/themes/${name}.theme`)).split('\n')) {
        const m = /^([a-z]+)=\s*(#[0-9a-fA-F]{6})\s*$/.exec(line.trim())
        if (m) keys[m[1]!] = m[2]!.toLowerCase()
      }
      const row = ROLES.map(role => keys[role])
      if (row.every(Boolean)) own[name] = row as string[]
    } catch {
      // a theme file that can't be read is skipped, as in the shell
    }
  }
  settings = next
  ownThemes = own
}

// like _dotcom_resolve_theme in lib/themes.zsh
function themeNow() {
  let name = settings.DOTCOM_THEME || 'soft-silver'
  if (name === 'auto') {
    const now = new Date().getHours()
    const day = hour(settings.DOTCOM_DAY_STARTS, 7)
    const night = hour(settings.DOTCOM_NIGHT_STARTS, 18)
    name = now >= day && now < night ? settings.DOTCOM_THEME_DAY || 'soft-silver' : settings.DOTCOM_THEME_NIGHT || 'sunset'
  }
  if (!THEMES[name] && !ownThemes[name]) name = FOLDED[name] ?? name
  return THEMES[name] || ownThemes[name] ? name : 'soft-silver'
}

function colorsNow() {
  const name = themeNow()
  const row = [...(THEMES[name] ?? ownThemes[name]!)]
  ROLES.forEach((role, i) => {
    const mine = settings[`DOTCOM_COLOR_${role.toUpperCase()}`]
    if (mine && HEX.test(mine)) row[i] = mine.toLowerCase()
  })
  return row
}

// read again when the settings are a few seconds old (never waits for it)
const freshen = ($: EngineInterface) => {
  if (Date.now() - readAt < 5000) return
  readSettings($).catch(() => {})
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
    await readSettings($)
    colors = colorsNow()

    await $.command.register({ name: 'dotcom', description: 'Your Claude account statement, dot-com style' })

    const usage = await $.session.usage()
    reading = { limits: usage.rateLimits, context: usage.context.percent, usd: usage.cost?.usd }
    await saveReading($, reading)
    return next(e)
  })

  on('session.measure', async ($, e, next) => {
    await readSettings($)
    colors = colorsNow()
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
    freshen($)
    colors = colorsNow()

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
    colors = colorsNow()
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
