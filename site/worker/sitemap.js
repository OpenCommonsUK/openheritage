// The addresses of every page, for search engines. /sitemap.xml lists the other sitemaps: one of the pages made from the lists, and
// one for each place with a model. Each has the address that a page says is its own, so no searches and no later pages of a list.
import { hasMore, hasOwn, pathOf } from './list.js';
import { SITE } from './layout.js';

const START = '<?xml version="1.0" encoding="UTF-8"?>\n';
const XMLNS = 'xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"';
// Ids only have letters, digits and hyphens in them, so nothing here needs escaping.
const urls = (paths) =>
  `${START}<urlset ${XMLNS}>\n${paths.map((path) => `<url><loc>${SITE}${path}</loc></url>`).join('\n')}\n</urlset>\n`;

export function sitemapIndex({ places }) {
  const names = ['pages', ...places.filter(hasOwn).map((p) => `place-${p.id}`)];
  const lines = names.map((name) => `<sitemap><loc>${SITE}/sitemap-${name}.xml</loc></sitemap>`);
  return `${START}<sitemapindex ${XMLNS}>\n${lines.join('\n')}\n</sitemapindex>\n`;
}

export const pagesSitemap = ({ places, nations, counties, organisations, tags }) =>
  urls([
    '/',
    '/places',
    '/places/3d',
    '/contribute',
    '/contributors',
    '/contributors/agents',
    '/data',
    '/sources',
    '/tags',
    '/organisations',
    '/nations',
    ...nations.map((n) => `/nation/${n.id}`),
    ...counties.map((c) => pathOf('county', c)),
    ...organisations.map((o) => `/organisation/${o.id}`),
    ...tags.map((t) => `/tag/${t.id}`),
    ...places.filter((p) => !hasOwn(p)).map((p) => `/place/${p.id}`),
    ...places.filter(hasMore).map((p) => `/place/${p.id}/photos`),
  ]);

// A place, and everything in it that has a page. `pages` is its pages.json, or nothing if that hasn't been published. What is a place
// in the list itself is with the pages, so it is left out here.
export function placeSitemap({ elsewhere }, id, pages, history) {
  const { things = {}, walks = {}, sources } = pages || {};
  const inside = [...Object.keys(things), ...Object.keys(walks).map((walk) => `walk/${walk}`), ...(sources ? ['sources'] : []), ...(history ? ['history'] : [])];
  return urls([`/place/${id}`, ...inside.filter((name) => !elsewhere.has(`${id}/${name}`)).map((name) => `/place/${id}/${name}`)]);
}
