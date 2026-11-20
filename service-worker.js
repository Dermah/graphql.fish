// Kill switch, served at /service-worker.js: replaces the service worker the old
// create-react-app sites may have installed, clears its caches and unregisters itself.
self.addEventListener('install', () => self.skipWaiting());
self.addEventListener('activate', event => {
  event.waitUntil((async () => {
    await Promise.all((await caches.keys()).map(key => caches.delete(key)));
    await self.registration.unregister();
    // Reload open tabs so they are no longer served from the old cache.
    for (const client of await self.clients.matchAll({ type: 'window' })) client.navigate(client.url);
  })());
});
