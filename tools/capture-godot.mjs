// Project-owned desktop and mobile evidence capture for the exported Godot app.
import { createRequire } from 'node:module';
import { mkdirSync, readFileSync } from 'node:fs';
import { isAbsolute, join } from 'node:path';
import { performance } from 'node:perf_hooks';

const url = process.env.CAPTURE_URL;
const output = process.env.CAPTURE_DIR;
if (!url || !output || !isAbsolute(output)) {
  console.error('Set CAPTURE_URL and an absolute CAPTURE_DIR.');
  process.exit(1);
}
try {
  const parsed = new URL(url);
  if (!['http:', 'https:'].includes(parsed.protocol)) throw new Error('CAPTURE_URL must use HTTP or HTTPS.');
} catch (error) {
  console.error(error);
  process.exit(1);
}

const timed = async (label, operation) => {
  const started = performance.now();
  try {
    return await operation();
  } finally {
    console.log(`timing ${label}: ${((performance.now() - started) / 1000).toFixed(3)}s`);
  }
};
const infrastructureError = (error, label) => {
  error.exitCode = 75;
  error.message = `${label}: ${error.message}`;
  return error;
};

const runtime = join(process.env.HOME || '', '.local/share/omgithub-playwright');
let chromium, config;
try {
  const require = createRequire(join(runtime, 'package.json'));
  ({ chromium } = require('playwright'));
  config = JSON.parse(readFileSync(join(runtime, process.platform === 'darwin' ? 'metal.json' : 'linux.json'), 'utf8'));
  if (process.platform === 'linux') {
    process.env.DISPLAY ||= ':' + readFileSync(join(runtime, 'display'), 'utf8').trim();
  }
} catch (error) {
  console.error(infrastructureError(error, 'Browser setup failed'));
  process.exit(75);
}

try {
  await timed('create capture directory', async () => mkdirSync(output, { recursive: true }));
} catch (error) {
  console.error(error);
  process.exit(1);
}

let browser;
let exitCode = 0;
try {
  browser = await timed('launch browser', () => chromium.launch({ ...config.browser.launchOptions, timeout: 30000 })
    .catch(error => { throw infrastructureError(error, 'Browser launch failed'); }));

  for (const [name, width, height, mobile] of [['desktop', 1920, 1080, false], ['mobile', 844, 390, true]]) {
    const context = await timed(`${name} browser context`, () => browser.newContext({
      viewport: { width, height }, deviceScaleFactor: 1, hasTouch: mobile, isMobile: mobile,
    }).catch(error => { throw infrastructureError(error, `${name} browser context failed`); }));
    try {
      const page = await timed(`${name} browser page`, () => context.newPage()
        .catch(error => { throw infrastructureError(error, `${name} browser page failed`); }));
      const failures = [];
      page.on('pageerror', error => failures.push(error.message));
      page.on('response', response => {
        if (response.status() >= 400 && ['index.js', 'index.pck', 'index.wasm'].some(asset => new URL(response.url()).pathname.endsWith('/' + asset))) {
          failures.push(`HTTP ${response.status()}: ${response.url()}`);
        }
      });

      let response;
      try {
        response = await timed(`${name} navigate to exact CAPTURE_URL`, () => page.goto(url, { waitUntil: 'load', timeout: 45000 }));
      } catch (error) {
        throw infrastructureError(error, `${name} navigation/browser failure`);
      }
      if (!response) throw infrastructureError(new Error('Navigation returned no HTTP response.'), `${name} navigation failed`);
      if (response.status() === 408 || response.status() === 429 || response.status() >= 500) {
        throw infrastructureError(new Error(`Preview returned HTTP ${response.status()}.`), `${name} preview temporarily unavailable`);
      }
      if (!response.ok()) throw new Error(`${name} preview returned HTTP ${response.status()}.`);

      if (await page.locator('#world').count()) throw new Error('Legacy Canvas 2D dashboard was served.');
      if (await page.locator('script[src="index.js"]').count() !== 1) throw new Error('Godot launcher was not served.');
      await timed(`${name} wait for visible game canvas`, () => page.locator('canvas#canvas').waitFor({ state: 'visible', timeout: 90000 }));
      await timed(`${name} wait for completed Godot startup`, () => page.waitForFunction(() => {
        const status = document.getElementById('status');
        const notice = document.getElementById('status-notice');
        return !status || (notice?.textContent?.trim() && getComputedStyle(notice).display !== 'none');
      }, {}, { timeout: 120000 }));
      const notice = await page.locator('#status-notice').count();
      if (notice) throw new Error('Godot startup did not finish: ' + await page.locator('#status-notice').textContent());
      await timed(`${name} rendering settle`, () => page.waitForTimeout(1500));
      if (failures.length) throw new Error(failures.join('; '));
      await timed(`${name} screenshot`, () => page.screenshot({ path: join(output, `final-${name}.png`), timeout: 30000 }));
      console.log(`Rendered Godot ${name} view ${width}x${height}: ${join(output, `final-${name}.png`)}`);
    } finally {
      await timed(`${name} close browser context`, () => context.close()
        .catch(error => { throw infrastructureError(error, `${name} browser cleanup failed`); }));
    }
  }
} catch (error) {
  console.error(error);
  exitCode = error.exitCode || 1;
} finally {
  if (browser) {
    try {
      await timed('close capture browser', () => browser.close());
    } catch (error) {
      console.error(infrastructureError(error, 'Browser cleanup failed'));
      exitCode ||= 75;
    }
  }
}
process.exitCode = exitCode;
