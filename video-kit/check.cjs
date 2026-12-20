const os=require('node:os');
try {os.networkInterfaces()} catch {
  os.networkInterfaces=()=>({lo:[{address:'127.0.0.1',internal:true,family:'IPv4'}]});
}
const {bundle}=require('@remotion/bundler');
const {renderMedia,selectComposition}=require('@remotion/renderer');
(async()=>{
  const {default:chromium}=await import('@sparticuz/chromium');
  const opts={serveUrl:await bundle({entryPoint:require.resolve('./scene.jsx'),enableCaching:false}),
    browserExecutable:await chromium.executablePath()};
  const composition=await selectComposition({...opts,id:'Teste'});
  await renderMedia({...opts,composition,codec:'h264',outputLocation:'test.mp4',concurrency:2});
})().catch(e=>{console.error(e);process.exit(1)});
