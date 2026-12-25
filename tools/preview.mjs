// Serve only the exported Godot game, never the legacy HTML root.
import { createServer } from 'node:http';
import { createReadStream, mkdirSync, readFileSync, realpathSync, renameSync, statSync, writeFileSync } from 'node:fs';
import { resolve, extname, join, sep } from 'node:path';
import { fileURLToPath } from 'node:url';
import { sourceFingerprint } from './source-fingerprint.mjs';

const project = realpathSync(fileURLToPath(new URL('../', import.meta.url)));
const expected = join(project, 'whiskerwood_godot/build/web');
let output;
try { output = realpathSync(expected); } catch { throw new Error('No fresh Web export. Run bash build.sh first.'); }
let stamp;
try { stamp = readFileSync(join(output,'source.sha256'),'utf8').trim(); } catch { throw new Error('Missing build fingerprint; run bash build.sh.'); }
if (stamp !== sourceFingerprint()) throw new Error('Web export is stale. Run bash build.sh; do not publish it.');
if (!output.startsWith(project + sep)) throw new Error('Export must be inside the project');
for (const name of ['index.html', 'index.js', 'index.wasm', 'index.pck']) {
  if (!statSync(join(output,name)).isFile() || statSync(join(output,name)).size === 0)
    throw new Error('Missing Godot export file: ' + name);
}
const html = readFileSync(join(output,'index.html'),'utf8');
if (!html.includes('GODOT_CONFIG') || !html.includes('engine.startGame') ||
    !html.includes('id="canvas"') || html.includes('id="world"'))
  throw new Error('Export is not the Godot launcher; refusing to serve a legacy dashboard.');
if (process.env.OPENCODE_WEB_DIR) {
  const directory = process.env.OPENCODE_WEB_DIR;
  mkdirSync(directory,{recursive:true});
  const manifest = join(directory,'deployment-output.json');
  const tmp = manifest + '.tmp-' + process.pid;
  // OMGithub validates that project is the repository/project root, not the export subdirectory.
  writeFileSync(tmp, JSON.stringify({project,directory:output}));
  renameSync(tmp,manifest);
}
const MIME = {
  '.html':'text/html; charset=utf-8','.js':'application/javascript; charset=utf-8',
  '.wasm':'application/wasm','.pck':'application/octet-stream','.png':'image/png',
  '.json':'application/json','.svg':'image/svg+xml','.css':'text/css; charset=utf-8',
  '.ogg':'audio/ogg','.mp3':'audio/mpeg','.wav':'audio/wav','.webp':'image/webp'
};
const server = createServer((req,res) => {
  if (!['GET','HEAD'].includes(req.method)) { res.writeHead(405); res.end(); return; }
  try {
    const pathname = decodeURIComponent(new URL(req.url,'http://localhost').pathname);
    const file = resolve(output, '.'+(pathname==='/'?'/index.html':pathname));
    if (!file.startsWith(output+sep)) { res.writeHead(403); res.end(); return; }
    const info = statSync(file);
    if (!info.isFile()) { res.writeHead(404); res.end(); return; }
    const actual = realpathSync(file);
    if (!actual.startsWith(output+sep)) { res.writeHead(403); res.end(); return; }
    res.writeHead(200,{'Content-Type': MIME[extname(actual)] ?? 'application/octet-stream',
      'Content-Length':info.size,'Cache-Control':'no-store'});
    if (req.method==='HEAD') { res.end(); return; }
    createReadStream(actual).on('error',()=>res.destroy()).pipe(res);
  } catch { res.writeHead(404); res.end('Not found'); }
});
const port=Number(process.env.PORT||3000);
if (!Number.isInteger(port)||port<1||port>65535) throw new Error('Invalid PORT');
server.listen(port,'0.0.0.0',()=>console.log('Whiskerwood Godot export: '+output+' (port '+port+')'));
