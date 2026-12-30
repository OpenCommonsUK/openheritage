// The same lists as pages.js, for programs. The page at /data describes them.
import { PAGE, inNation, lookedAfterBy, tagged } from './list.js';
import { SITE, photoOf, schema } from './layout.js';
import { search } from './search.js';

const addresses = (path) => ({ url: SITE + path, json_url: `${SITE}${path}.json` });

// A place with the same fields as in a place's own file. One without a model has nothing in it that has a page.
const plain = ({ at: [longitude, latitude], modelled, photos, id, url, json_url, ...facts }) => ({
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

const inside = ({ id, name, kind, former, description, at, place }) => ({
  id,
  name,
  ...(kind && { kind }),
  ...(former && { former }),
  ...(description && { description }),
  ...(at && { latitude: at[1], longitude: at[0] }),
  ...addresses(`/place/${place.id}/${id}`),
  place: { id: place.id, name: place.name, ...addresses(`/place/${place.id}`) },
});
const away = (miles) => miles != null && { miles: Math.round(miles * 10) / 10 };

export async function results(all, url) {
  const query = (url.searchParams.get('q') || '').trim().slice(0, 200),
    page = Math.max(1, parseInt(url.searchParams.get('page'), 10) || 1);
  const { places, things, groups, corrected, near } = await search(all, query);
  const part = (some) => some.slice((page - 1) * PAGE, page * PAGE);
  const next = Math.max(places.length, things.length) > page * PAGE ? `${SITE}/search.json?${new URLSearchParams({ q: query, page: page + 1 })}` : null;
  return {
    $schema: schema('search'),
    query,
    corrected,
    near: near && { name: near.name, latitude: near.at[1], longitude: near.at[0] },
    count: places.length,
    things_count: things.length,
    count_capped: false,
    page,
    next,
    error: null,
    results: part(places).map(({ one, miles }) => ({ ...short(one), ...away(miles) })),
    things: part(things).map(({ one, miles }) => ({ ...inside(one), ...away(miles) })),
    groups: groups.map(([kind, { id, name, places }]) => ({ kind, id, name, count: places, ...addresses(`/${kind}/${id}`) })),
    ...all.terms,
  };
}
