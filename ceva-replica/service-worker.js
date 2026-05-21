// =====================================================
// WASL LOGISTICS — SERVICE WORKER (PWA)
// =====================================================
const CACHE_NAME = 'wasl-v1';
const ASSETS = [
  '/',
  '/index.html',
  '/tracking.html',
  '/quote.html',
  '/services.html',
  '/about.html',
  '/contact.html',
  '/client-portal.html',
  '/admin-login.html',
  '/admin.html',
  '/style.css',
  '/supabase-demo.js',
  '/chatbot.js',
  '/effects.js',
  '/manifest.json',
  '/favicon.svg'
];

// Install Event — Cache Assets
self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE_NAME).then((cache) => {
      console.log('[Service Worker] Caching assets');
      return cache.addAll(ASSETS);
    }).catch((err) => {
      console.log('[Service Worker] Cache failed:', err);
    })
  );
  self.skipWaiting();
});

// Activate Event — Clean Old Caches
self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((cacheNames) => {
      return Promise.all(
        cacheNames.map((cacheName) => {
          if (cacheName !== CACHE_NAME) {
            console.log('[Service Worker] Deleting old cache:', cacheName);
            return caches.delete(cacheName);
          }
        })
      );
    })
  );
  self.clients.claim();
});

// Fetch Event — Serve from Cache, Fallback to Network
self.addEventListener('fetch', (event) => {
  // Skip non-GET requests
  if (event.request.method !== 'GET') return;
  
  // Skip external requests (Supabase, etc.)
  const url = new URL(event.request.url);
  if (url.origin !== location.origin) {
    return;
  }
  
  event.respondWith(
    caches.match(event.request).then((cachedResponse) => {
      const fetchPromise = fetch(event.request).then((networkResponse) => {
        // Update cache with fresh content
        if (networkResponse && networkResponse.status === 200) {
          const responseClone = networkResponse.clone();
          caches.open(CACHE_NAME).then((cache) => {
            cache.put(event.request, responseClone);
          });
        }
        return networkResponse;
      }).catch(() => {
        // Network failed, return cached or offline page
        return cachedResponse;
      });
      
      // Return cached first, then update from network
      return cachedResponse || fetchPromise;
    }).catch(() => {
      // All failed, return offline fallback
      return caches.match('/index.html');
    })
  );
});

// Push Notifications (Android only)
self.addEventListener('push', (event) => {
  const data = event.data ? event.data.json() : {};
  const title = data.title || 'Wasl Logistics';
  const options = {
    body: data.body || 'New shipment update',
    icon: '/icon-192.png',
    badge: '/icon-192.png',
    vibrate: [100, 50, 100],
    data: { url: data.url || '/tracking.html' },
    actions: [
      { action: 'open', title: 'View' },
      { action: 'dismiss', title: 'Dismiss' }
    ]
  };
  
  event.waitUntil(
    self.registration.showNotification(title, options)
  );
});

// Notification Click Handler
self.addEventListener('notificationclick', (event) => {
  event.notification.close();
  
  if (event.action === 'open' || !event.action) {
    const urlToOpen = event.notification.data.url || '/';
    event.waitUntil(
      clients.matchAll({ type: 'window' }).then((clientList) => {
        for (const client of clientList) {
          if (client.url === urlToOpen && 'focus' in client) {
            return client.focus();
          }
        }
        if (clients.openWindow) {
          return clients.openWindow(urlToOpen);
        }
      })
    );
  }
});

// Background Sync (for offline form submissions)
self.addEventListener('sync', (event) => {
  if (event.tag === 'sync-shipment') {
    event.waitUntil(syncShipmentData());
  }
});

async function syncShipmentData() {
  // Get pending shipments from IndexedDB
  // Sync when back online
  console.log('[Service Worker] Syncing shipment data...');
}
