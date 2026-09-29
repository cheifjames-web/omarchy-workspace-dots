import assert from 'node:assert/strict'
import { readFileSync } from 'node:fs'
import { test } from 'node:test'
import vm from 'node:vm'

function qmlFunction(qml, name) {
  const start = qml.indexOf(`  function ${name}(`)
  assert.notEqual(start, -1, 'QML must define workspaceIds')
  const bodyStart = qml.indexOf('{', start)
  let depth = 0
  let end = bodyStart
  for (; end < qml.length; end++) {
    if (qml[end] === '{') depth++
    if (qml[end] === '}' && --depth === 0) break
  }
  return qml.slice(start, end + 1).trim()
}

// Execute the shipped QML functions with only Hyprland mocked.
function workspaceIdsFor(ids) {
  const qml = readFileSync(new URL('../Workspaces.qml', import.meta.url), 'utf8')
  const context = { Hyprland: { workspaces: { values: ids.map(id => ({ id })) } } }
  const source = `${qmlFunction(qml, 'validWorkspaceId')}\n${qmlFunction(qml, 'workspaceIds')}\nworkspaceIds()`
  return Array.from(vm.runInNewContext(source, context))
}

test('workspace IDs include all positive numeric IDs without duplicates', () => {
  assert.deepEqual(workspaceIdsFor([6, 10, 11, 12, 100, -99, 0, 11, '13', 2.5]),
    [1, 2, 3, 4, 5, 6, 10, 11, 12, 100])
})

test('workspace IDs follow creation and removal', () => {
  assert.deepEqual(workspaceIdsFor([6, 11]), [1, 2, 3, 4, 5, 6, 11])
  assert.deepEqual(workspaceIdsFor([12, 100]), [1, 2, 3, 4, 5, 12, 100])
})

test('focus dispatcher accepts only positive numeric IDs', () => {
  const qml = readFileSync(new URL('../Workspaces.qml', import.meta.url), 'utf8')
  const commands = []
  const context = {
    root: { bar: { run: command => commands.push(command) } },
    Util: { shellQuote: value => `'${value}'` },
  }
  const source = `${qmlFunction(qml, 'validWorkspaceId')}\n${qmlFunction(qml, 'focusWorkspace')}\nfocusWorkspace`
  const focusWorkspace = vm.runInNewContext(source, context)
  for (const id of [-1, 0, '11', '11; rm -rf /', 1.5, NaN, Infinity]) focusWorkspace(id)
  assert.deepEqual(commands, [])
  focusWorkspace(100)
  assert.deepEqual(commands, ['hyprctl dispatch \'hl.dsp.focus({ workspace = "100" })\''])
})
