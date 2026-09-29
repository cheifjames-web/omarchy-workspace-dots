import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import vm from 'node:vm'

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
  const expression = qml.match(/^\s*text: (String\(modelData\))$/m)?.[1]
  assert.ok(expression)
  for (const modelData of [1, 5, 6, 10, 12, 100]) {
    assert.equal(vm.runInNewContext(expression, { modelData }), String(modelData))
  }
})

test('shipped tooltip keeps exact count and discloses overflow', () => {
  const expression = qml.match(/^\s*tooltipText: (.*)$/m)?.[1]
  assert.ok(expression)
  for (const [windowCount, expected] of [[0,'Workspace 12: 0 windows'],[1,'Workspace 12: 1 window'],[8,'Workspace 12: 8 windows'],[9,'Workspace 12: 9 windows (showing 8 dots)']]) {
    assert.equal(vm.runInNewContext(expression, { modelData: 12, windowCount }), expected)
  }
})
