import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import vm from 'node:vm'

import { qmlFunction } from './qml.mjs'

const Commons = { I18n: { formatNumber: String } }
const english = JSON.parse(readFileSync(new URL('../i18n/en.json', import.meta.url), 'utf8'))
const qml = readFileSync(new URL('../Workspaces.qml', import.meta.url), 'utf8')
const models = [...qml.matchAll(/^\s*model: (Math\.[^\n]+)$/gm)].map(match => match[1])

test('shipped dot expressions fill bottom then top, capped at eight', () => {
  assert.equal(models.length, 2)
  const cases = [[0,0,0],[1,0,1],[2,0,2],[3,0,3],[4,0,4],[5,1,4],[6,2,4],[7,3,4],[8,4,4],[9,4,4],[100,4,4]]
  for (const [windowCount, top, bottom] of cases) {
    const context = { workspaceButton: { windowCount } }
    assert.equal(vm.runInNewContext(models[0], context), top)
    assert.equal(vm.runInNewContext(models[1], context), bottom)
  }
})

test('shipped label displays full multi-digit workspace numbers', () => {
  const expression = qml.match(/^\s*text: (Commons\.I18n\.formatNumber\(modelData\))$/m)?.[1]
  assert.ok(expression)
  for (const modelData of [1, 5, 6, 10, 12, 100]) {
    assert.equal(vm.runInNewContext(expression, { modelData, Commons }), String(modelData))
  }
})

test('shipped tooltip keeps exact count and discloses overflow', () => {
  assert.match(qml, /tooltipText: root.windowTooltip\(modelData, windowCount\)/)
  const context = vm.createContext({ english, Commons })
  const tooltip = vm.runInContext(`
    String.prototype.arg = function(value) { return this.replace(/%[12]/, value) }
    const strings = {
      t: key => english[key],
      tn: (key, n) => english[key][n === 1 ? 'one' : 'other']
    }
    ${qmlFunction(qml, 'windowTooltip')}
    windowTooltip
  `, context)
  for (const [windowCount, expected] of [[0,'Workspace 12: 0 windows'],[1,'Workspace 12: 1 window'],[8,'Workspace 12: 8 windows'],[9,'Workspace 12: 9 windows (showing 8 dots)']]) {
    assert.equal(tooltip(12, windowCount), expected)
  }
})

test('Qt 6.12 resolves the active number and both dot rows through the Omarchy palette', () => {
  assert.match(qml, /import qs\.Commons as Commons/)
  assert.doesNotMatch(qml, /(?<![.\w])Color\./)
  assert.match(qml, /ink: focused \? Commons\.Color\.accent : foreground/)
  assert.equal(qml.match(/color: workspaceButton\.ink/g).length, 3)
})
