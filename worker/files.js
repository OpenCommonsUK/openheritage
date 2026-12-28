// The site's own scripts and styles, at addresses that change whenever any of them does. A browser can then keep them for a
// year, and never runs some old ones with some new ones. site/ has them at /js/main.js, and pages ask for /v/<version>/js/main.js.
import { VERSION } from '../build/site-version.js';

export const versioned = (path) => `/v/${VERSION}${path}`;

// For a few seconds after a deploy, some of Cloudflare's locations have the new version and others the old one. A page can come
// from one and ask for its scripts at the other, which hasn't got them. The page is then loaded again every two seconds until they
// match, for up to 20 seconds. When that began is kept in the page's own history entry, which lasts through a reload.
export const RELOAD = `<script>{
  const { missing, ...rest } = history.state || {}, state = Object.keys(rest).length ? rest : null;
  if (missing) history.replaceState(state, ''); // the map has its own use for this
  let waiting;
  addEventListener('error', ({ target: t }) => {
    if (waiting || !(t.src || t.href || '').startsWith(location.origin + '/v/')) return;
    const now = Date.now(), began = now - missing < 60000 ? missing : now;
    if (now - began > 20000) return;
    waiting = true;
    history.replaceState({ ...state, missing: began }, '');
    setTimeout(() => location.reload(), 2000);
  }, true);
}</script>`;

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
