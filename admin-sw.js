// Shows booking and order notifications for the installed admin app.
// It saves no pages, so staff always get the latest version of admin.
self.addEventListener('install', function () { self.skipWaiting(); });
self.addEventListener('activate', function (e) { e.waitUntil(self.clients.claim()); });

self.addEventListener('push', function (e) {
  var n = {};
  try { n = e.data.json(); } catch (err) {}
  e.waitUntil(self.registration.showNotification(n.title || 'Köri Admin', {
    body: n.body || 'Open the app to see what is new.',
    tag: n.tag || 'kori',
    renotify: true,
    icon: '/admin-icon-192.png',
    badge: '/admin-badge-96.png',
    data: { url: n.url || '/admin.html' }
  }));
});

self.addEventListener('notificationclick', function (e) {
  e.notification.close();
  var url = new URL(e.notification.data.url, self.location.origin);
  if (url.origin !== self.location.origin) return;
  e.waitUntil(self.clients.matchAll({ type: 'window' }).then(function (list) {
    var open = list.find(function (c) { return new URL(c.url).pathname === '/admin.html'; });
    if (!open) return self.clients.openWindow(url.href);
    open.postMessage({ open: url.hash });
    return open.focus();
  }));
});
