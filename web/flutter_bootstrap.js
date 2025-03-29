// see https://github.com/flutter/devtools/issues/7444
{{flutter_js}}
{{flutter_build_config}}


_flutter.loader.load({
  serviceWorkerSettings: {
    serviceWorkerVersion: {{flutter_service_worker_version}},
  },
  config: {
    canvasKitBaseUrl: 'canvaskit/',
    wasmUrl: 'canvaskit/canvaskit.wasm',
  }
});