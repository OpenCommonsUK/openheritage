// The same lists as pages.js, for programs. The page at /data describes them.
import { PAGE, inNation, lookedAfterBy, search, tagged } from './list.js';
import { SITE, photoOf, schema } from './layout.js';

const addresses = (path) => ({ url: SITE + path, json_url: `${SITE}${path}.json` });

// A place with the same fields as in a place's own file. One without a model has nothing in it that has a page.
const plain = ({ at: [longitude, latitude], modelled, words, photos, id, url, json_url, ...facts }) => ({
  id,
  ...facts,
  latitude,
  longitude,
  ...addresses(`/place/${id}`),
});
const short = (place) => ({ ...plain(place), has_model: place.modelled });

export const facts = ({ terms }, place) => ({
  $schema: schema('place'),
  ...plain(place),
  ...(place.photos.length && { photos: place.photos.map((p) => ({ ...p, image_url: `${SITE}${photoOf(place.id, p.id)}` })) }),
  things: [],
  walks: [],
  files: {},
  ...terms,
});

export function group({ places, nations, organisations, tags, terms }, kind, id) {
  const it = { nation: nations, organisation: organisations, tag: tags }[kind].find((g) => g.id === id);
  if (!it) return null;
  const inside = places.filter({ nation: inNation, organisation: lookedAfterBy, tag: tagged }[kind](id));
  return {
    $schema: schema(kind),
    ...it,
    count: inside.length,
    ...addresses(`/${kind}/${id}`),
    ...terms,
    places: inside.map(short),
  };
}

export const everyTag = ({ tags, terms }) => ({
  $schema: schema('tags'),
  count: tags.length,
  ...addresses('/tags'),
  ...terms,
  tags: tags.map(({ id, name, places }) => ({ id, name, count: places, ...addresses(`/tag/${id}`) })),
});

export function results(all, url) {
  const query = (url.searchParams.get('q') || '').trim().slice(0, 200),
    page = Math.max(1, parseInt(url.searchParams.get('page'), 10) || 1);
  const found = search(all, query);
  const next = found.length > page * PAGE ? `${SITE}/search.json?${new URLSearchParams({ q: query, page: page + 1 })}` : null;
  return {
    $schema: schema('search'),
    query,
    count: found.length,
    count_capped: false,
    page,
    next,
    error: null,
    results: found.slice((page - 1) * PAGE, page * PAGE).map(short),
    ...all.terms,
  };
}
