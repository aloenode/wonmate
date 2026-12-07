const path = require('node:path');
const {pathToFileURL} = require('node:url');
// NODE_PATH can point to Playwright in a shared runtime.
const {chromium} = require('playwright');
const root=__dirname;
(async()=>{
  const browser=await chromium.launch({headless:true});
  try {
    const page=await browser.newPage({viewport:{width:1600,height:900}});
    const html=path.join(root,'output','WonMate_서비스소개.html');
    await page.goto(pathToFileURL(html).href+'?print-pdf');
    await page.waitForFunction(()=>window.presentationReady===true);
    await page.emulateMedia({media:'print'});
    await page.evaluate(()=>document.fonts.ready);
    await page.pdf({path:path.join(root,'output','WonMate.pdf'),printBackground:true,preferCSSPageSize:true,width:'1600px',height:'900px',margin:{top:'0',bottom:'0',left:'0',right:'0'},displayHeaderFooter:false});
    console.log('PDF exported from the same HTML');
  } finally {await browser.close();}
})().catch(e=>{console.error(e);process.exitCode=1;});
