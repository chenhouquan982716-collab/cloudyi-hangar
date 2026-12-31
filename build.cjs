const fs=require('node:fs'),crypto=require('node:crypto'),path=require('node:path');
process.chdir(__dirname);
const mac=Buffer.concat([0,1].map(i=>fs.readFileSync('packages/macos.'+i)));
if(crypto.createHash('sha256').update(mac).digest('hex')!=='7cc1fbb5a164b8aebd28b51723d0a459a522a05fb4e3a9e8d625b3e46c2f00e8')throw Error('Mac ZIP mismatch');
fs.writeFileSync('public/CloudYi-Mac-3.3.zip',mac);
const models=require('./catalog.json'),paints=[];
const repo=(process.env.RENDER_GIT_REPO_SLUG|| (fs.existsSync('repository.txt')?fs.readFileSync('repository.txt','utf8').trim():''));
if(repo&&!/^[\w.-]+\/[\w.-]+$/.test(repo))throw Error('repository');
for(const [,code] of models){
 const dir='liveries/'+code;
 if(!fs.existsSync('public/'+dir))continue;
 for(const filename of fs.readdirSync('public/'+dir)){
 if(!filename.endsWith('.png'))continue;
 const url=dir+'/'+filename, b=fs.readFileSync('public/'+url);
 if(b.length>24*1024*1024||b.toString('hex',0,8)!=='89504e470d0a1a0a'||b.readUInt32BE(16)!==2048||b.readUInt32BE(20)!==3072)throw Error(url);
 const [title,author]=filename.slice(0,-4).split('__'),cz=code==='B738'&&title==='B-1918';
 const link=dir+'/'+encodeURIComponent(filename);
 paints.push([code,cz?'中国南方航空 · B-1918':title,author||'云端小一',link,cz?'side.png':link])
 }}
fs.writeFileSync('public/data.js','const models='+JSON.stringify(models)+',paints='+JSON.stringify(paints)+',repo='+JSON.stringify(repo)+';');
const sums=fs.readdirSync('public',{recursive:true}).filter(x=>/\.(png|zip|html|js)$/.test(x)).map(x=>crypto.createHash('sha256').update(fs.readFileSync('public/'+x)).digest('hex')+'  '+x.replaceAll('\\','/'));
fs.writeFileSync('public/checksums.txt',sums.join('\n'));console.log(models.length,paints.length,sums.length);
