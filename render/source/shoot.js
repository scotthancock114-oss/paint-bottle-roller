const {chromium}=require('playwright');const fs=require('fs'),http=require('http'),path=require('path');
(async()=>{const srv=http.createServer((q,r)=>{const p=path.join(__dirname,q.url.split('?')[0]);if(!fs.existsSync(p)){r.writeHead(404);return r.end();}r.writeHead(200,{'content-type':p.endsWith('.js')?'text/javascript':p.endsWith('.html')?'text/html':'application/octet-stream'});fs.createReadStream(p).pipe(r);}).listen(0);
const a=process.argv.slice(2);const out=a[0];const list=a[1].includes('-')?(()=>{const[s,e,st=1]=a[1].split('-').map(Number);const L=[];for(let i=s;i<e;i+=st)L.push(i);return L;})():a[1].split(',').map(Number);
const over=JSON.parse(a[2]||'{}');fs.mkdirSync(out,{recursive:true});
const b=await chromium.launch({args:['--use-gl=angle','--use-angle=swiftshader','--enable-unsafe-swiftshader','--ignore-gpu-blocklist']});const p=await b.newPage();
p.on('console',m=>console.log(m.text()));p.on('pageerror',e=>console.log('ERR',e.message));
await p.goto(`http://localhost:${srv.address().port}/index.html?levels=${process.env.LEVELS||2}&w=${process.env.PX||1920}`);await p.waitForFunction('window.ready',null,{timeout:120000});console.log('ready');const t0=Date.now();
const w=(n,d)=>d&&fs.writeFileSync(path.join(out,n),Buffer.from(d.split(',')[1],'base64'));
for(const f of list){const n=String(f).padStart(5,'0')+'.jpg';if(fs.existsSync(path.join(out,n))&&!a[3])continue;const[d,c]=await p.evaluate(([f,o])=>window.frame(f,o),[f,over]);w(over.png?(process.env.NAME||n)+'.png':'c'+n,c);w(n,d);}
console.log('done',list.length,(Date.now()-t0)/list.length,'ms/frame');await b.close();srv.close();})();
