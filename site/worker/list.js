// Every place and organisation, from the lists that the pipeline publishes, and how they are searched.
import { tagId } from '../public/js/tags.js';

export const PAGE = 100; // places in one page of a list
const MINUTE = 60_000;
const FILES = ['places.geojson', 'organisations.json'];
const PHOTOS = 'photos.json'; // of places with no model yet, by place. The rest works without it
export const byName = new Intl.Collator('en', { numeric: true }).compare;
let kept; // reading the lists takes a while, so they are kept between requests, and once a minute we ask if they have changed

export const forget = () => (kept = null); // for the tests
export const slugOf = (name) => name.toLowerCase().replaceAll(' ', '-');

// Nothing if the lists haven't been published.
export async function lists(env) {
  if (kept?.until > Date.now()) return kept;
  const objects = await Promise.all([...FILES, PHOTOS].map((key) => env.BUILDS.get(key)));
  if (FILES.some((_, i) => !objects[i])) return null;
  const etags = objects.map((object) => object?.httpEtag).join();
  const published = objects[0].uploaded; // when the list was last sent, whether or not it had changed
  if (kept?.etags === etags) {
    kept.published = published;
    kept.until = Date.now() + MINUTE;
    await Promise.all(objects.map((object) => object?.body?.cancel?.()));
    return kept;
  }
  const [found, bodies, photos] = await Promise.all(objects.map((object) => object && contents(object)));
  const places = found.features
    .map(({ id, geometry, properties }) => ({
      id,
      at: geometry.coordinates,
      modelled: 'json_url' in properties,
      photos: photos?.[id] || [],
      ...properties,
    }))
    .sort((a, b) => byName(a.name, b.name));
  const nations = new Map();
  for (const { country } of places) nations.set(country, (nations.get(country) || 0) + 1);
  const tags = new Map();
  for (const tag of places.flatMap((place) => place.tags || [])) tags.set(tag, (tags.get(tag) || 0) + 1);
  const { licence, licence_url, attribution } = found;
  return (kept = {
    etags,
    published,
    until: Date.now() + MINUTE,
    places,
    byId: new Map(places.map((p) => [p.id, p])),
    nations: [...nations].map(([name, count]) => ({ id: slugOf(name), name, places: count })).sort((a, b) => b.places - a.places),
    organisations: [...bodies.organisations].sort((a, b) => b.places - a.places),
    tags: [...tags].map(([name, count]) => ({ id: tagId(name), name, places: count })).sort((a, b) => byName(a.name, b.name)),
    terms: { licence, licence_url, attribution },
  });
}

async function contents(object) {
  if (object.httpMetadata?.contentEncoding !== 'gzip') return object.json();
  return new Response(object.body.pipeThrough(new DecompressionStream('gzip'))).json(); // R2 hands it over as it is stored
}

export const inNation = (id) => (place) => slugOf(place.country) === id;
export const lookedAfterBy = (id) => (place) => place.organisations.includes(id);
export const tagged = (id) => (place) => !!place.tags?.some((tag) => tagId(tag) === id);
export const otherNames = (place) =>
  Object.entries(place.other_names || {}).flatMap(([lang, names]) => names.map((n) => [lang, n]));

// A place's ids in other lists, which are kept as [{ scheme, id, type, url }].
const LISTS = { nhle: 'NHLE', hes: 'HES', cadw: 'Cadw', nismr: 'NISMR', dfc: 'DfC' }; // as in pipeline/identifiers.py
export const idFrom = (place, scheme) => place.identifiers?.find((entry) => entry.scheme === scheme);
export const listed = (place) => (place.identifiers || []).filter((entry) => LISTS[entry.scheme]);
export const written = ({ scheme, id }) => `${LISTS[scheme]} ${id}`; // such as NHLE 1201161

// Words as they are compared: no accents, apostrophes or capitals, and the ways people shorten names made the same.
const plain = (text) =>
  text
    .normalize('NFD')
    .replace(/\p{M}|['’‘]/gu, '')
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, ' ')
    .replace(/\bsaint\b/g, 'st')
    .replace(/\bha ha\b/g, 'haha') // or a ha-ha would be found wherever a word begins with ha
    .replace(/\band\b/g, ' ')
    .replace(/ +/g, ' ')
    .trim();

// Every place that has all of the words, or the beginnings of them, in any order. Those with them in the name come first, then
// those where they are in the facts, then those where they are only in the description.
export function search({ places }, query) {
  const wanted = plain(query);
  if (!wanted) return [];
  const words = wanted.split(' ').map((word) => ` ${word}`);
  const has = (text) => words.every((word) => text.includes(word));
  const found = [];
  for (const place of places) {
    const { names, facts, all } = (place.words ||= wordsOf(place));
    const rank = names.includes(` ${wanted}`)
      ? 0
      : names.some((n) => n.startsWith(` ${wanted}`))
        ? 1
        : names.some(has)
          ? 2
          : has(facts)
            ? 3
            : 4;
    if (rank < 4 || has(all)) found.push([rank, place]);
  }
  return found.sort((a, b) => a[0] - b[0]).map(([, place]) => place); // the places are in order of name already
}

const SIMILAR = 0.65; // how much of two names has to be the same, from 0 to 1, for one to be a misspelling of the other
const spelt = new WeakMap(); // the names of each thing, ready to be compared
const pairs = (text) => {
  const padded = ` ${text} `;
  return new Set(Array.from({ length: padded.length - 1 }, (_, i) => padded.slice(i, i + 2)));
};

// What somebody may have wanted from an address that has nothing at it: the nations, organisations, tags and places that are named in it
// or have almost the same name, best first. The words in the middle of our own addresses are left out.
export function near({ places, nations, organisations, tags }, path, most) {
  const parts = path
    .slice(0, 200)
    .split('/')
    .filter((part) => !/^(places?|nations?|organisations?|tags?|walk|3d|)$/.test(part))
    .map((part) => plain(part.replace(/%20|\.html?$/g, ' ')))
    .filter((part) => part.length > 2)
    .slice(-3);
  const scored = (one) => {
    if (!spelt.has(one)) {
      const names = [one.id, one.name, ...otherNames(one).map(([, name]) => name)].map(plain);
      spelt.set(one, [...new Set(names)].map((name) => [` ${name} `, pairs(name)]));
    }
    return Math.max(0, ...parts.flatMap((part) => spelt.get(one).map(([name, has]) => alike(part, name, has))));
  };
  return [...nations, ...organisations, ...tags, ...places]
    .map((one) => [scored(one), one])
    .filter(([score]) => score >= SIMILAR)
    .sort((a, b) => b[0] - a[0])
    .slice(0, most)
    .map(([, one]) => one);
}

function alike(part, name, has) {
  const wanted = pairs(part);
  let same = 0;
  for (const pair of wanted) if (has.has(pair)) same++;
  const score = (2 * same) / (wanted.size + has.size);
  return part.split(' ').every((word) => name.includes(` ${word} `)) ? Math.max(score, SIMILAR) : score;
}

function wordsOf(place) {
  const names = [place.name, ...otherNames(place).map(([, name]) => name)].map((name) => ` ${plain(name)}`);
  const said = [place.council, place.country, place.period, ...place.operator, ...(place.tags || []), ...listed(place).map(written)];
  const facts = `${names.join('')} ${plain(said.filter(Boolean).join(' '))}`;
  return { names, facts, all: `${facts} ${plain(place.description)}` };
}
