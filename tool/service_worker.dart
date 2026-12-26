import 'dart:convert';

/// The source of the service worker that makes the web build work offline.
/// A new [version] is downloaded completely or not at all, and takes over the
/// next time the app is opened.
String buildServiceWorker(List<String> files, String version) {
  return '''
const CACHE = 'finance-$version';
const FILES = ${jsonEncode(['./', ...files])};

self.addEventListener('install', (event) => {
  event.waitUntil(
    caches.open(CACHE).then((cache) =>
      cache.addAll(FILES.map((file) => new Request(file, { cache: 'reload' })))
    )
  );
});

self.addEventListener('activate', (event) => {
  event.waitUntil(
    caches.keys().then((names) => Promise.all(
      names
        .filter((name) => name.startsWith('finance-') && name !== CACHE)
        .map((name) => caches.delete(name))
    ))
  );
});

self.addEventListener('fetch', (event) => {
  const request = event.request;
  if (request.method !== 'GET') return;
  if (new URL(request.url).origin !== self.location.origin) return;
  event.respondWith(
    caches.open(CACHE).then(async (cache) => {
      const stored = await cache.match(
        request.mode === 'navigate' ? './' : request,
        { ignoreSearch: true }
      );
      return stored || fetch(request);
    })
  );
});
''';
}
