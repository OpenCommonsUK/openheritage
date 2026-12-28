// The site's own scripts and styles, at addresses that change whenever any of them does. A browser can then keep them for a
// year, and never runs some old ones with some new ones. site/ has them at /js/main.js, and pages ask for /v/<version>/js/main.js.
//
// For a few seconds after a deploy, some of Cloudflare's locations have the new version and others the old one. A page can come
// from one and its scripts be asked for at the other, which hasn't got them. So a copy of every version is kept in R2, which they
// all share. It is there before any page asks for it.
import { FILES, VERSION } from '../build/site-version.js';

const ADDRESS = /^\/v\/([0-9a-f]+)(\/(?:css|js|lib)\/[A-Za-z0-9.-]+)$/;
const inBucket = (version, path) => `site/${version}${path}`;
let kept = false; // whether this version is known to be in R2

export const versioned = (path) => `/v/${VERSION}${path}`;

// If even that fails, the page is loaded again. Only once: if that didn't help, going round again wouldn't either.
export const RELOAD = `<script>addEventListener('error', ({ target: t }) => {
  if ((t.src || t.href || '').startsWith(location.origin + '/v/') && performance.getEntriesByType('navigation')[0]?.type !== 'reload')
    location.reload();
}, true);</script>`;

// Wait for this before sending a page. A page is still sent if R2 can't be written to, because it nearly always works without.
export async function keepFiles(env) {
  if (kept) return;
  try {
    const all = inBucket(VERSION, '/all'); // written last, so it says that the rest are there
    if (!(await env.BUILDS.head(all))) {
      await Promise.all(FILES.map((path) => copy(env, path)));
      await env.BUILDS.put(all, JSON.stringify(FILES));
    }
    kept = true;
  } catch (error) {
    console.error(`The files of version ${VERSION} couldn't be kept: ${error.message}`);
  }
}
async function copy(env, path) {
  const file = await env.ASSETS.fetch(new Request(new URL(path, 'https://openheritage.uk')));
  if (!file.ok) throw new Error(`${path} ${file.status}`);
  const httpMetadata = { contentType: file.headers.get('content-type') };
  await env.BUILDS.put(inBucket(VERSION, path), await file.arrayBuffer(), { httpMetadata });
}

// Nothing if this isn't one of them, or its version was never kept.
export async function siteFile(request, env, url) {
  const [, version, path] = url.pathname.match(ADDRESS) || [];
  if (!version) return null;
  const file = version === VERSION ? await env.ASSETS.fetch(new Request(new URL(path, url), request)) : await fromBucket();
  if (!file || (!file.ok && file.status !== 304)) return null;
  const headers = new Headers(file.headers);
  headers.set('cache-control', 'public, max-age=31536000, immutable');
  return new Response(file.body, { status: file.status, headers });

  async function fromBucket() {
    const object = await env.BUILDS.get(inBucket(version, path));
    if (!object) return null;
    const headers = new Headers({ etag: object.httpEtag });
    object.writeHttpMetadata(headers);
    return new Response(object.body, { headers });
  }
}
