import { chromium } from 'playwright-core';
import assert from 'node:assert/strict';
import { spawn } from 'node:child_process';
import { mkdir } from 'node:fs/promises';

const url = "http://127.0.0.1:4173";
const server = spawn(process.execPath, ["node_modules/vite/bin/vite.js","preview","--host","127.0.0.1","--port","4173","--strictPort"], {stdio:"inherit"});
let browser;
try {
  for (let i=0; i<40; i++) {
    const ok = await fetch(url).then(r=>r.ok).catch(()=>false);
    if (ok) break;
    if (i===39) throw new Error("Preview did not start");
    await new Promise(r=>setTimeout(r,250));
  }
  browser = await chromium.launch({ executablePath: process.env.CHROMIUM_PATH || '/usr/bin/chromium', headless:true, args:['--no-sandbox','--disable-dev-shm-usage'] });
  const page = await browser.newPage({viewport:{width:390,height:844}, deviceScaleFactor:2, isMobile:true, hasTouch:true});
  const errors=[];
  page.on("pageerror",err=>errors.push(err.message));
  await page.goto(url+"?trip=FL-2042");
  await page.getByRole("heading",{name:"FL-2042 snapshot"}).waitFor();
  assert.equal(await page.getByText("Road diversion near Maple Junction.",{exact:false}).count(),1);
  assert.equal(await page.getByRole("button",{name:"Ask ↗",exact:true}).isDisabled(),true);
  await page.getByRole("button",{name:/FL-2043/}).click();
  await page.getByRole("heading",{name:"FL-2043 snapshot"}).waitFor();
  assert.ok(page.url().includes("trip=FL-2043"));
  await page.getByRole("button",{name:"What is the ETA?",exact:true}).click();
  assert.equal(await page.getByRole("textbox",{name:"Ask about FL-2043"}).inputValue(),"What is the ETA?");
  assert.ok(await page.evaluate(()=>document.documentElement.scrollWidth <= window.innerWidth));
  await page.getByRole("button",{name:/FL-2042/}).click();
  await page.getByRole("heading",{name:"FL-2042 snapshot"}).waitFor();
  await mkdir("../evidence",{recursive:true});
  await page.screenshot({path:"../evidence/mobile-web.png", fullPage:true});
  await page.getByRole("button",{name:"Connect AI ↗"}).click();
  await page.waitForTimeout(800);
  // The connection picker is the real SDK; we do not impersonate wallet auth.
  await page.getByRole("button",{name:"Sign in with OpenRouter"}).waitFor({timeout:10000});
  await page.screenshot({path:"../evidence/connection-picker.png",fullPage:false});
  assert.deepEqual(errors,[]);
  const desktop=await browser.newPage({viewport:{width:1280,height:960},deviceScaleFactor:1});
  await desktop.goto(url);
  await desktop.getByRole("heading",{name:"FL-2041 snapshot"}).waitFor();
  await desktop.screenshot({path:"../evidence/desktop-web.png",fullPage:true});
  console.log("PASS: mobile deep link, selection, suggestions, disconnected guard, layout, real SDK picker, desktop default; no uncaught browser errors.");
} finally {
  await browser?.close();
  server.kill("SIGTERM");
}
