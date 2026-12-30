import assert from "node:assert/strict"
import { readFileSync } from "node:fs"
import vm from "node:vm"

const read = name => readFileSync(new URL(name, import.meta.url), "utf8")
const keys = vm.createContext({})
vm.runInContext(read("KeyMap.js"), keys)

assert.equal(keys.latestClient(""), null)
const latest = keys.latestClient("10 C-Space /dev/pts/1 Work\n30 C-b /dev/pts/2 my notes\n20 C-Space /dev/pts/3 x\n")
assert.equal(latest.name, "/dev/pts/2")
assert.equal(latest.session, "my notes")
assert.equal(latest.prefix, "C-b")

assert.equal(keys.itemFor("h").id, "splitBelow")
assert.equal(keys.itemFor("7").id, "goToWindow")
assert.equal(keys.itemFor("Up").id, "movePane")
assert.equal(keys.itemFor("?").id, "allKeys")
for (const key of ["", "0", "q", "Arrows ", "&"]) assert.equal(keys.itemFor(key), null)
assert.equal(keys.itemFor("k").confirm && keys.itemFor("K").confirm, true)
assert.equal(keys.prefixLabel("C-Space"), "Ctrl+Space")

const en = Object.keys(JSON.parse(read("i18n/en.json"))).sort()
assert.deepEqual(Object.keys(JSON.parse(read("i18n/es.json"))).sort(), en)
for (const { id, items } of keys.groups)
  for (const name of [id, ...items.map(item => item.id)]) assert.ok(en.includes(name), name)
console.log("ok")
