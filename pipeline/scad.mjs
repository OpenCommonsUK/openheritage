// Runs one OpenSCAD file for pipeline/scad.py. Contributors' files are programs, so they run in OpenSCAD's WebAssembly
// version, which has a folder of its own in memory and can't see this computer. scad.py also starts Node with leave to
// read only this script and OpenSCAD itself, and stops it if it takes too long.
//
// It reads {"files": {path: text}, "main": path} and writes {"mesh": text or null, "says": [lines]}.
import { readFileSync, writeSync } from 'node:fs'
import { pathToFileURL } from 'node:url'

const [folder, format] = process.argv.slice(2)
const { files, main } = JSON.parse(readFileSync(0, 'utf8'))
const says = []
const { default: start } = await import(pathToFileURL(`${folder}/openscad.mjs`))
const openscad = await start({
  noInitialRun: true,
  wasmBinary: readFileSync(`${folder}/openscad.wasm`),
  print: (line) => says.push(line),
  printErr: (line) => says.push(line),
})
for (const [path, text] of Object.entries(files)) openscad.FS.writeFile(path, text)
let mesh = null
try {
  const failed = openscad.callMain([main, '--backend=manifold', '-o', `/made.${format}`])
  if (!failed) mesh = openscad.FS.readFile(`/made.${format}`, { encoding: 'utf8' })
} catch (error) {
  says.push(`ERROR: ${error?.message ?? error}`)
}
const answer = Buffer.from(JSON.stringify({ mesh, says: says.slice(0, 5000) }))
for (let at = 0; at < answer.length; ) at += writeSync(1, answer, at)
// Not process.exit(), which waits for V8's other thread. That can be waiting for this one, and then neither ever ends
process.kill(process.pid, 'SIGKILL')
