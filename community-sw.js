const cacheId='yi-community-1',url=new URL('community.html',self.location.href).href;
self.addEventListener('install',e=>e.waitUntil(caches.open(cacheId).then(c=>c.add(url)).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('fetch',e=>{
 if(e.request.method!=='GET'||e.request.mode!=='navigate'||e.request.url.split('?')[0]!==url)return;
 const network=fetch(e.request).then(async res=>{
 if(res.ok&&res.headers.get('content-type')?.includes('text/html')){const cache=await caches.open(cacheId);await cache.put(url,res.clone()).catch(()=>{})}
 return res});
 e.waitUntil(network.then(()=>{},()=>{}));
 e.respondWith((async()=>{const hit=await caches.match(url,{cacheName:cacheId});if(!hit)return network;
 return Promise.race([network.then(r=>r.ok?r:hit,()=>hit),new Promise(resolve=>setTimeout(()=>resolve(hit),850))])})());
});