// Starts the offline coach, see lib/offline/web_worker.dart.
try {
  const { compileStreaming } = await import('./device.mjs');
  const program = await compileStreaming(fetch(new URL('device.wasm', import.meta.url)));
  (await program.instantiate({})).invokeMain();
} catch (error) {
  postMessage('failed: ' + error);
}
