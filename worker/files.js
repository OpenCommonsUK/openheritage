// The site's own scripts and styles, at addresses that change whenever any of them does. A browser can then keep them for a
// year, and never runs some old ones with some new ones. site/ has them at /js/main.js, and pages ask for /v/<version>/js/main.js.
import { VERSION } from '../build/site-version.js';

export const versioned = (path) => `/v/${VERSION}${path}`;

// Just after a deploy, a page from before it can ask for a file that it hasn't got yet. That version has gone, so the page is
// loaded again, which gets the new one. Only once: if that didn't help, going round again wouldn't either.
export const RELOAD = `<script>addEventListener('error', ({ target: t }) => {
  if ((t.src || t.href || '').startsWith(location.origin + '/v/') && performance.getEntriesByType('navigation')[0]?.type !== 'reload')
    location.reload();
}, true);</script>`;

// Nothing if this isn't one of them, or it is from another version.
export async function siteFile(request, env, url) {
  const [, version, path] = url.pathname.match(/^\/v\/([0-9a-f]+)(\/(?:css|js|lib)\/[A-Za-z0-9.-]+)$/) || [];
  if (version !== VERSION) return null;
  const file = await env.ASSETS.fetch(new Request(new URL(path, url), request));
  if (!file.ok && file.status !== 304) return null;
  const headers = new Headers(file.headers);
  headers.set('cache-control', 'public, max-age=31536000, immutable');
  return new Response(file.body, { status: file.status, headers });
}
