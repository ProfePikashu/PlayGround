// Project-owned landscape evidence for OMGithub. A loaded legacy canvas is a hard failure.
import { createRequire } from 'node:module';
import { mkdirSync, readFileSync } from 'node:fs';
import { join } from 'node:path';
const url=process.env.CAPTURE_URL, output=process.env.CAPTURE_DIR;
if (!url || !output) throw new Error('Set CAPTURE_URL and CAPTURE_DIR.');
const runtime=join(process.env.HOME,'.local/share/omgithub-playwright');
const require=createRequire(join(runtime,'package.json'));
const { chromium }=require('playwright');
const config=JSON.parse(readFileSync(join(runtime,process.platform==='darwin'?'metal.json':'linux.json'),'utf8'));
if (process.platform==='linux') process.env.DISPLAY ||= ':'+readFileSync(join(runtime,'display'),'utf8').trim();
mkdirSync(output,{recursive:true});
let browser;
try {
  browser=await chromium.launch({...config.browser.launchOptions,timeout:30000}).catch(error=>{error.exitCode=75;throw error;});
  for (const [name,width,height,mobile] of [['desktop',1920,1080,false],['mobile',844,390,true]]) {
    const context=await browser.newContext({viewport:{width,height},deviceScaleFactor:1,hasTouch:mobile,isMobile:mobile});
    try {
      const page=await context.newPage();
      const failures=[];
      page.on('pageerror',err=>failures.push(err.message));
      page.on('response',response=>{
        if (response.status()>=400 && ['index.js','index.pck','index.wasm'].some(name => new URL(response.url()).pathname.endsWith('/'+name)))
          failures.push('HTTP '+response.status()+': '+response.url());
      });
      const response=await page.goto(url,{waitUntil:'load',timeout:45000}).catch(error=>{error.exitCode=75;throw error;});
      if (!response?.ok()) throw new Error('Preview returned '+response?.status());
      if (await page.locator('#world').count()) throw new Error('Legacy Canvas 2D dashboard was served.');
      if (await page.locator('script[src="index.js"]').count()!==1) throw new Error('Godot launcher was not served.');
      await page.locator('canvas#canvas').waitFor({state:'visible',timeout:90000});
      await page.waitForFunction(()=>!document.getElementById('status') ||
         (document.getElementById('status-notice')?.textContent?.trim() &&
          getComputedStyle(document.getElementById('status-notice')).display!=='none'),{},{timeout:120000});
      const notice=await page.locator('#status-notice').count();
      if (notice) throw new Error('Godot startup did not finish: '+await page.locator('#status-notice').textContent());
      await page.waitForTimeout(1500);
      if (failures.length) throw new Error(failures.join('; '));
      await page.screenshot({path:join(output,'final-'+name+'.png'),timeout:30000});
      console.log('Godot landscape '+name+' '+width+'x'+height+' captured; human visual review still required.');
    } finally { await context.close(); }
  }
} catch (error) { console.error(error); process.exitCode=error.exitCode||1; }
finally { await browser?.close().catch(console.error); }
