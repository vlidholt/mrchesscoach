// Keeps the whole game in the browser: it starts at once, and without a network
// too. tool/pack_web.dart fills in what belongs to this version of the game.
//
// A new version is stored completely before it takes over, so a page never gets
// parts of two versions. It shows from the next start on.
const game = null;

const home = new URL('./', location).href;
const config = home + 'assets/assets/config.json';
const cacheName = (version) => 'game ' + version;

addEventListener('install', (event) => event.waitUntil((async () => {
  // After the first visit it is known which programs this browser runs.
  const known = await (await caches.open('programs')).match(home);
  if (known) await store(await known.json());
  await skipWaiting();
})()));

addEventListener('activate', (event) => event.waitUntil(clients.claim()));

// The page asks for everything to be stored, and gets null or the problem.
addEventListener('message', (event) => event.waitUntil((async () => {
  const { version, programs } = event.data, [port] = event.ports;
  try {
    if (version !== game.version) {
      await registration.update();
      throw Error('another version is on its way');
    }
    await (await caches.open('programs')).put(home, Response.json(programs));
    await store(programs);
    // Pages of an older version may have needed theirs until now.
    for (const name of await caches.keys()) {
      if (name.startsWith('game ') && name !== cacheName(version)) await caches.delete(name);
    }
    port.postMessage(null);
  } catch (error) {
    port.postMessage(String(error));
  }
})()));

let storing;
const store = (programs) => storing ??= storeAll(programs).finally(() => storing = null);

async function storeAll(programs) {
  const cache = await caches.open(cacheName(game.version));
  const wanted = [...game.files, ...programs.flatMap((name) => game.programs[name] ?? [])];
  const have = new Set((await cache.keys()).map((request) => request.url));
  const missing = wanted.filter(([path]) => !have.has(home + path));
  // A few at a time, behind whatever the player is doing.
  await Promise.all(Array.from({ length: 4 }, async () => {
    for (let next; (next = missing.shift());) {
      const [path, packed] = next, url = home + path;
      // Most files are the same as in the version before.
      const before = /[?.](v=)?[0-9a-f]{16}(\.|$)/.test(path) && await caches.match(url);
      await cache.put(url, before || (packed ? await unpack(home + packed, path) : await load(url)));
    }
  }));
  await cache.put(config, await load(config));
  // The page comes last: once it is there, everything is.
  if (!await cache.match(home)) {
    const page = await load(home, true);
    if (!(await page.clone().text()).includes(game.version)) throw Error('the page is of another version');
    await cache.put(home, page);
  }
}

async function load(url, isPage = false) {
  const fixed = /[?.](v=)?[0-9a-f]{16}(\.|$)/.test(url);
  const response = await fetch(url, { cache: fixed ? 'default' : 'no-cache', priority: 'low' });
  // The server answers with the page for what it does not have.
  if (!response.ok || !isPage && response.headers.get('content-type')?.includes('html')) throw Error('no ' + url);
  return response;
}

async function unpack(url, path) {
  const response = await load(url);
  const headers = new Headers(response.headers);
  headers.delete('content-length');
  headers.delete('content-encoding');
  headers.set('content-type', path.endsWith('.wasm') ? 'application/wasm' : 'text/javascript');
  return new Response(response.body.pipeThrough(new DecompressionStream('gzip')), { headers });
}

addEventListener('fetch', (event) => {
  const { request } = event, url = new URL(request.url);
  if (request.method !== 'GET' || !url.href.startsWith(home)) return;
  if (request.mode === 'navigate') {
    // Every address without a file name is the game, as on the server. With
    // `again`, the page wants a new one.
    if (url.pathname.split('/').pop().includes('.') || url.searchParams.has('again')) return;
    event.respondWith(page(event));
  } else if (url.href === config) {
    event.respondWith(freshOrStored(request));
  } else {
    event.respondWith(stored(request));
  }
});

async function page(event) {
  const cache = await caches.open(cacheName(game.version));
  const page = await cache.match(home);
  if (!page) return fetch(event.request);
  event.waitUntil(registration.update().catch(() => {}));
  return page;
}

async function stored(request) {
  const cache = await caches.open(cacheName(game.version));
  return await cache.match(request) ?? await caches.match(request) ?? fetch(request);
}

async function freshOrStored(request) {
  const old = stored(request);
  const late = new Promise((_, no) => setTimeout(no, 3000, Error('The server is slow')));
  try {
    const response = await Promise.race([fetch(request), late]);
    if (response.ok) return response;
  } catch {}
  return old;
}
