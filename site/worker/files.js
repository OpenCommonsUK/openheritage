// The site's own scripts and styles, at addresses that change whenever any of them does. A browser can then keep them for a
// year, and never runs some old ones with some new ones. site/ has them at /js/main.js, and pages ask for /v/<version>/js/main.js.
import { VERSION } from '../../build/site-version.js';

export const versioned = (path) => `/v/${VERSION}${path}`;

const FOREVER = 'public, max-age=31536000, immutable';
const parts = (url) => url.pathname.match(/^\/v\/([0-9a-f]+)(\/(?:css|js|lib)\/[A-Za-z0-9.-]+)$/) || [];

// Nothing if this isn't one of them, or it is from another version.
export async function siteFile(request, env, url) {
  const [, version, path] = parts(url);
  if (version !== VERSION) return null;
  const file = await env.ASSETS.fetch(new Request(new URL(path, url), request));
  if (!file.ok && file.status !== 304) return null;
  const headers = new Headers(file.headers);
  headers.set('cache-control', FOREVER);
  return new Response(file.body, { status: file.status, headers });
}

// Where one of another version is in the bucket. A page can be older than this Worker, and for a few seconds after a deploy it can be newer.
// keep.mjs puts each version there before it goes live.
export function keptFile(url) {
  const [, version, path] = parts(url);
  return version && version !== VERSION ? `site/${version}${path}` : null;
}
