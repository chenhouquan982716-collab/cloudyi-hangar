// Separate, bounded upload ingress for Cloud Yi. No arbitrary URLs or admin access.
const http=require('node:http'),fs=require('node:fs'),path=require('node:path');
const service='https://cloudyi-paints.siusiugggg.chatgpt.site';
const home='https://chenhouquan982716-collab.github.io';
const host=process.env.RENDER_EXTERNAL_URL||'http://127.0.0.1:3409';
const staticFiles=new Set(['community.html','submit.html','Hengping.ysk','lite/A320.png','lite/A380.png','liveries/B738/B-1918.png','index.html','airport35.html','flight35.html']);
let open=0;
const server=http.createServer(async(req,res)=>{
 const origin=req.headers.origin;
 res.setHeader('X-Content-Type-Options','nosniff');res.setHeader('Cache-Control','no-store');res.setHeader('Vary','Origin');
 function fail(status,message){res.writeHead(status,{'Content-Type':'application/json;charset=utf-8'});res.end(JSON.stringify({message}))}
 try{
 const url=new URL(req.url,host);const p=url.pathname;
 if(p==='/health'){res.end('OK');return}
 if(req.method==='GET'||req.method==='HEAD'){
 const f=p==='/'?'community.html':p.slice(1);
 if(staticFiles.has(f)||/^fast34\/[0-9]{1,2}(?:-[0-3]\.png|\.bin)$/.test(f)){
 const file=path.join(__dirname,'public',f);if(!fs.existsSync(file))return fail(404,'文件不存在');
 const type=f.endsWith('html')?'text/html; charset=utf-8':f.endsWith('png')?'image/png':'application/octet-stream';
 if(f.endsWith('html')){
 let html=fs.readFileSync(file,'utf8').replaceAll(service,'').replaceAll('./?upload=2#submit','./submit.html').replaceAll('./#submit','./submit.html').replaceAll('href="./#playerBox"','href="'+home+'/cloudyi-hangar/#playerBox"').replaceAll('href="./#files"','href="'+home+'/cloudyi-hangar/#files"').replaceAll('href="./#paint"','href="'+home+'/cloudyi-hangar/#paint"').replaceAll('href="./#library"','href="./community.html"');
 res.writeHead(200,{'Content-Type':type});return res.end(html)}
 res.writeHead(200,{'Content-Type':type});return fs.createReadStream(file).on('error',()=>res.destroy()).pipe(res)
 }}
 if(origin&&origin!==home&&origin!==host)return fail(403,'请从官网访问');
 if(origin)res.setHeader('Access-Control-Allow-Origin',origin);
 if(req.method==='OPTIONS'){res.writeHead(204,{'Access-Control-Allow-Methods':'GET, POST, OPTIONS','Access-Control-Allow-Headers':'Content-Type, X-Player'});return res.end()}
 const post=req.method==='POST',asset=/^\/live\/[a-f0-9-]{36}\.(png|ysk)$/.test(p);
 if(!(post&&origin&&['/submit','/airport'].includes(p)||req.method==='GET'&&(['/list','/receipt'].includes(p)||asset)))return fail(404,'页面不存在');
 if(url.search.length>2500||open>=6)return fail(503,'服务繁忙，请稍后再试');
 open++;
 try{
 const max=p==='/airport'?1024:24*1024*1024;
 const data=[];let size=0;
 if(post){for await(const buf of req){size+=buf.length;if(size>max)return fail(413,'文件过大');data.push(buf)}}
 const headers={Origin:host};
 if(post&&/^[a-f0-9]{64}$/.test(req.headers['x-player']||''))headers['X-Player']=req.headers['x-player'];
 const target=service+p+url.search;
 const response=await fetch(target,{method:req.method,body:post?Buffer.concat(data):undefined,headers,redirect:'error',signal:AbortSignal.timeout(50000)});
 const type=response.headers.get('content-type')||'';
 if(!type.startsWith('application/json')&&!(asset&&['image/png','application/octet-stream'].includes(type)))return fail(502,'审核服务暂时无响应，请保存投稿包。');
 const content=Buffer.from(await response.arrayBuffer());
 res.writeHead(response.status,{'Content-Type':type,...(asset?{'Content-Disposition':'attachment; filename="'+p.split('/').pop()+'"'}:{})});res.end(content)
 }finally{open--}
 }catch{if(!res.headersSent)fail(502,'审核服务暂时无法确认，请查询回执或保存投稿包。');else res.destroy()}
});
server.requestTimeout=120000;
if(require.main===module)server.listen(process.env.PORT||3409,process.env.RENDER_EXTERNAL_URL?'0.0.0.0':'127.0.0.1');
module.exports=server;
