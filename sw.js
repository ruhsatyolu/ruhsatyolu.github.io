// Uygulamayı telefona kaydeder: internet yokken de son sürüm açılır.
// Veritabanı ve belge istekleri (supabase.co) asla kaydedilmez, her zaman doğrudan sunucuya gider.
const CACHE = 'ruhsat-yolu-v6';
const SHELL = ['./', './index.html', './manifest.webmanifest', './icon-192.png', './icon-512.png', './apple-touch-icon.png'];

self.addEventListener('install', e => {
  e.waitUntil(caches.open(CACHE).then(c => c.addAll(SHELL)));
  self.skipWaiting();
});

self.addEventListener('activate', e => {
  e.waitUntil(caches.keys().then(keys => Promise.all(keys.filter(k => k !== CACHE).map(k => caches.delete(k)))));
  self.clients.claim();
});

// Önce internetten en yeni sürümü dener, olmazsa kayıtlı sürümü açar.
self.addEventListener('fetch', e => {
  if (e.request.method !== 'GET') return;
  const u = new URL(e.request.url);
  if (u.hostname.endsWith('supabase.co') || u.hostname.endsWith('supabase.in')) return;
  e.respondWith(
    fetch(e.request).then(r => {
      if (r.ok && (r.type === 'basic' || r.type === 'cors')) {
        const copy = r.clone();
        caches.open(CACHE).then(c => c.put(e.request, copy));
      }
      return r;
    }).catch(() => caches.match(e.request).then(r => r || (e.request.mode === 'navigate' ? caches.match('./index.html') : undefined)))
  );
});
