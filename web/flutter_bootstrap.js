{{flutter_js}}
{{flutter_build_config}}

// No Flutter service worker: index.html registers our own sw.js.
// One renderer for every browser, so the other variants need not be hosted.
_flutter.loader.load({ config: { canvasKitVariant: 'full' } });
