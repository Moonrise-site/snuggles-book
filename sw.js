/* Keeps the app itself on the device, so it opens without a connection.
   Household data is never stored here: this file only keeps the public app files. */
const V='snuggles-app-2';
self.addEventListener('install',e=>{self.skipWaiting();e.waitUntil(caches.open(V).then(c=>c.addAll(['./','config.js','manifest.json','icon-192.png'])))});
self.addEventListener('activate',e=>e.waitUntil(caches.keys().then(k=>Promise.all(k.filter(x=>x!==V).map(x=>caches.delete(x)))).then(()=>self.clients.claim())));
const keep=(req,res)=>{if(res&&(res.ok||res.type==='opaque')){const c=res.clone();caches.open(V).then(x=>x.put(req,c))}return res};
self.addEventListener('fetch',e=>{
  const r=e.request,u=new URL(r.url);if(r.method!=='GET')return;
  const mine=u.origin===location.origin&&u.href.startsWith(self.registration.scope);
  if(mine&&!/\/photos\/|\.png$/.test(u.pathname)){
    const key=r.mode==='navigate'?new Request(self.registration.scope):r;
    /* newest version first; the saved copy if there's no answer within 4 seconds */
    const net=fetch(r.url,{cache:'no-cache',credentials:'same-origin'}).then(x=>keep(key,x));
    e.respondWith(Promise.race([net,new Promise((_,no)=>setTimeout(no,4000))]).catch(()=>caches.match(key).then(x=>x||net)));
  }else if(mine||/^(cdn\.jsdelivr\.net|fonts\.googleapis\.com|fonts\.gstatic\.com)$/.test(u.host)){
    e.respondWith(caches.match(r).then(x=>{const net=fetch(r).then(y=>keep(r,y));if(x){net.catch(()=>{});return x}return net}));
  }
});
