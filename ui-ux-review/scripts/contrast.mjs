#!/usr/bin/env node
// Usage: node contrast.mjs <foreground> <background>   (solid #rgb or #rrggbb)
const [a, b] = process.argv.slice(2)
const parse = (s) => {
  let h = (s || '').replace(/^#/, '')
  if (/^[0-9a-f]{3}$/i.test(h)) h = [...h].map((c) => c + c).join('')
  if (!/^[0-9a-f]{6}$/i.test(h)) {
    console.error(`Not a solid hex colour: ${s}. Usage: contrast.mjs '#777' '#fff'`)
    process.exit(2)
  }
  return [0, 2, 4].map((i) => parseInt(h.slice(i, i + 2), 16) / 255)
}
const lum = (c) => {
  const [r, g, bl] = c.map((v) => (v <= 0.04045 ? v / 12.92 : ((v + 0.055) / 1.055) ** 2.4))
  return 0.2126 * r + 0.7152 * g + 0.0722 * bl
}
const [hi, lo] = [lum(parse(a)), lum(parse(b))].sort((x, y) => y - x)
const r = (hi + 0.05) / (lo + 0.05)
const v = (min) => (r >= min ? 'pass' : 'FAIL')
// Truncate so 4.499 is never displayed as a passing 4.50.
console.log(`${Math.floor(r * 100) / 100}:1  text(4.5) ${v(4.5)}  large text / UI parts(3) ${v(3)}`)
