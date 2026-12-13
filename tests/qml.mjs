import assert from 'node:assert/strict'

export function qmlFunction(qml, name) {
  const start = qml.indexOf(`  function ${name}(`)
  assert.notEqual(start, -1, `QML must define ${name}`)
  const bodyStart = qml.indexOf('{', start)
  let depth = 0
  let end = bodyStart
  for (; end < qml.length; end++) {
    if (qml[end] === '{') depth++
    if (qml[end] === '}' && --depth === 0) break
  }
  return qml.slice(start, end + 1).trim()
}
