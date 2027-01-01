const id='yi-phone-1',base=new URL('./',self.location.href);
self.addEventListener('install',e=>e.waitUntil(caches.open(id).then(c=>c.addAll(['./','icon.png','app.webmanifest','../fast34/15.bin'])).then(()=>self.skipWaiting())));
self.addEventListener('activate',e=>e.waitUntil(self.clients.claim()));
self.addEventListener('fetch',e=>{const r=e.request,u=new URL(r.url);if(r.method!=='GET'||u.origin!==base.origin||!(u.href.startsWith(base.href)||u.href.startsWith(new URL('../fast34/',base).href)))return;
e.respondWith((async()=>{const cache=await caches.open(id),hit=await cache.match(r);if(hit&&r.mode!=='navigate')return hit;
try{const res=await fetch(r);if(res.ok)await cache.put(r,res.clone()).catch(()=>{});return res}catch{return hit||await cache.match('./')&&r.mode==='navigate'&&await cache.match('./')||Response.error()}})())});