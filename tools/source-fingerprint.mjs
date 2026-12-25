import { createHash } from 'node:crypto';
import { readFileSync,readdirSync } from 'node:fs';
import { join,relative,resolve } from 'node:path';
import { fileURLToPath } from 'node:url';
const project=resolve(fileURLToPath(new URL('../whiskerwood_godot',import.meta.url)));
export function sourceFingerprint() {
  const hash=createHash('sha256');
  const walk=(dir)=>{
    for(const e of readdirSync(dir,{withFileTypes:true}).sort((a,b)=>a.name.localeCompare(b.name,'en'))){
      const p=join(dir,e.name);
      if(e.isDirectory()){if(!['.godot','build'].includes(e.name))walk(p);}
      else if(e.isFile()&&!/\.(import|uid)$/.test(e.name)){
        hash.update(relative(project,p));hash.update('\0');hash.update(readFileSync(p));hash.update('\0');
      }
    }
  };
  walk(project);return hash.digest('hex');
}
if(process.argv[1] && resolve(process.argv[1])===fileURLToPath(import.meta.url)) console.log(sourceFingerprint());
