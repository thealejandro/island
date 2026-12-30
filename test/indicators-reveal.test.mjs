import { test } from "node:test"
import assert from "node:assert/strict"
import { load } from "./load.mjs"

const G = load("IslandGeometry.js")

const node = (props = {}, children = []) => ({ children, ...props })
const indicators = (props = {}) => node({
  moduleName: "omarchy.indicators", hoverRevealHeld: true, alwaysShowIndicators: false, inTraySection: false, ...props,
})

test("findAll: every match, not just the first, and the slot is skipped", () => {
  const a = indicators(), b = indicators()
  const slot = node({ moduleName: "omarchy.indicators" }, [a])
  const tree = node({}, [slot, node({}, [node({}, [b])]), node({ moduleName: "omarchy.clock" })])
  const found = G.findAll(tree, G.isIndicators, 100)
  assert.equal(found.length, 2)
  assert.ok(found.includes(a) && found.includes(b))
})

test("findAll: no root, no match, the limit and broken children", () => {
  assert.deepEqual([...G.findAll(null, () => true)], [])
  assert.deepEqual([...G.findAll(node({}, [node()]), G.isIndicators)], [])
  const many = node({}, Array.from({ length: 50 }, () => indicators()))
  assert.equal(G.findAll(many, G.isIndicators, 10).length, 9)
  const broken = node({}, [{ get children() { throw new Error("gone") } }, indicators()])
  assert.equal(G.findAll(broken, G.isIndicators, 100).length, 1)
})

test("isIndicators needs the writable flag: older Omarchy has none", () => {
  assert.equal(G.isIndicators(indicators()), true)
  assert.equal(G.isIndicators(node({ moduleName: "omarchy.indicators" })), false)
  assert.equal(G.isIndicators(node({ moduleName: "omarchy.clock", hoverRevealHeld: true })), false)
})

test("retractReveal puts the flag down", () => {
  const item = indicators()
  assert.equal(G.retractReveal(item), true)
  assert.equal(item.hoverRevealHeld, false)
  assert.equal(G.retractReveal(item), false)
})

test("retractReveal respects alwaysShow and the tray", () => {
  const always = indicators({ alwaysShowIndicators: true })
  const tray = indicators({ inTraySection: true })
  assert.equal(G.retractReveal(always), false)
  assert.equal(G.retractReveal(tray), false)
  assert.equal(always.hoverRevealHeld, true)
  assert.equal(tray.hoverRevealHeld, true)
})

test("retractReveal never throws: read-only flag, torn-down item, nothing", () => {
  const readOnly = indicators()
  Object.defineProperty(readOnly, "hoverRevealHeld", { value: true, writable: false })
  assert.doesNotThrow(() => G.retractReveal(readOnly))
  const gone = { get hoverRevealHeld() { throw new Error("destroyed") } }
  assert.equal(G.retractReveal(gone), false)
  assert.equal(G.retractReveal(null), false)
})
