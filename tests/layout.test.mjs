import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import vm from 'node:vm'
import { qmlFunction } from './qml.mjs'

const qml = readFileSync(new URL('../Workspaces.qml', import.meta.url), 'utf8')
const manifest = JSON.parse(readFileSync(new URL('../manifest.json', import.meta.url)))
const dots = { id: manifest.id }
const stock = { id: 'omarchy.workspaces' }
const functions = ['firstOnBar', 'hasStockWidget', 'close', 'keepDots']
  .map(name => qmlFunction(qml, name)).join('\n')

test('one instance per bar, including after a copy is removed', () => {
  assert.equal(manifest.barWidget.allowMultiple, false)
  assert.equal(manifest.barWidget.defaultSection, 'left')
  assert.equal(manifest.omarchy.clonedFrom, stock.id)
  const left = { barWindow: {} }
  const right = { barWindow: left.barWindow }
  const otherMonitor = { barWindow: {} }
  const peers = [left, right, otherMonitor]
  const bar = { moduleWidgets: id => id === dots.id ? peers : [] }
  const shown = root => vm.runInNewContext(functions + '\nfirstOnBar()', {
    root, bar, moduleName: dots.id, barWindow: root.barWindow
  })
  assert.deepEqual(peers.map(shown), [true, false, true])
  peers.shift()
  assert.equal(shown(right), true)
})

test('a stock row after the clock or elsewhere triggers the conflict control', () => {
  const detect = vm.runInNewContext(functions + '\nhasStockWidget')
  assert.equal(detect({ left: [dots], center: [{ id: 'omarchy.clock' }, stock] }), true)
  for (const section of ['left', 'centerBegin', 'center', 'centerEnd', 'right', 'tray']) {
    assert.equal(detect({ [section]: [stock.id] }), true)
  }
  for (const layout of [undefined, {}, { left: [dots], right: [null, 'my.workspaces'] }]) {
    assert.equal(detect(layout), false)
  }
})

test('cancel, stale confirmations and ordinary loads never change the layout', () => {
  const calls = []
  const ui = vm.createContext({ conflict: true, choosing: false, bar: { run: cmd => calls.push(cmd) } })
  vm.runInContext(functions, ui)
  ui.keepDots()
  ui.choosing = true
  ui.close()
  ui.keepDots()
  ui.choosing = true
  ui.conflict = false
  ui.keepDots()
  assert.deepEqual(calls, [])
  ui.conflict = true
  ui.choosing = true
  ui.keepDots()
  ui.keepDots()
  assert.deepEqual(calls, ['omarchy plugin disable omarchy.workspaces'])
})
