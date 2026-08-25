const fs = require("node:fs")
const path = require("node:path")
const vm = require("node:vm")

// QML shared JS libraries start with `.pragma library`, which keeps them
// stateless and shared across importers. It is valid QML but not valid
// JavaScript, so Node cannot require() these files directly.
//
// Stripping the pragma here — rather than dropping it from the source — keeps
// the library idiomatic for the runtime that actually ships it. The shim is a
// test concern and stays in the test tree.
const QML_PRAGMA = /^\s*\.pragma\s+library\s*$/gm

function qmlRequire(relativePath) {
  const filePath = path.resolve(__dirname, relativePath)
  const source = fs.readFileSync(filePath, "utf8").replace(QML_PRAGMA, "")

  const module = { exports: {} }

  // Compiled in the current realm, not a fresh one. A new context would give
  // the library its own Object/Array prototypes, and every deepStrictEqual
  // against its return values would fail on prototype identity alone.
  const wrapper = vm.runInThisContext(
    "(function (module, exports, console) {\n" + source + "\n})",
    { filename: filePath }
  )

  wrapper(module, module.exports, console)

  return module.exports
}

module.exports = { qmlRequire }
