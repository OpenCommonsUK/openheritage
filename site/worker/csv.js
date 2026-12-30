// /places.csv: the list of places for a spreadsheet, with a row for each place. The columns are the fields of places.geojson,
// but each kind of id has a column of its own, because that is easier to use there.
import { SITE } from './layout.js';
import { idFrom, listed, written } from './list.js';

const facts = (...names) => Object.fromEntries(names.map((name) => [name, (p) => p[name]]));
const COLUMNS = {
  id: (p) => p.id,
  name: (p) => p.name,
  other_names: (p) => Object.values(p.other_names || {}).flat(),
  operator: (p) => p.operator,
  country: (p) => p.country,
  latitude: (p) => p.at[1],
  longitude: (p) => p.at[0],
  ...facts('council', 'period', 'tags', 'description', 'websites'),
  listing: (p) => listed(p).map(written),
  wikidata: (p) => idFrom(p, 'wikidata')?.id,
  osm: (p) => idFrom(p, 'osm')?.id.replace(/^(.).*\//, '$1'), // w135475998, as buildings have it
  ...facts('wikipedia', 'part_of'),
  location_source: (p) => p.location_source,
  location_accuracy: (p) => p.location_accuracy,
  has_model: (p) => (p.modelled ? 'yes' : 'no'),
  model_in: (p) => p.model_in?.place,
  area_model: (p) => p.area?.model,
  area_site: (p) => p.area?.site,
  area_building: (p) => p.area?.building,
  area_source: (p) => Object.entries(p.area_source || {}).map(([kind, source]) => `${kind}: ${source}`),
  url: (p) => `${SITE}/place/${p.id}`,
};

const cell = (value) => {
  const text = [value ?? ''].flat().join('; ');
  return /[",\r\n]/.test(text) ? `"${text.replaceAll('"', '""')}"` : text;
};

// It starts with a mark that Excel needs to read the letters of names such as Tŷ Aberconwy.
export const csv = ({ places }) =>
  '\ufeff' +
  [Object.keys(COLUMNS), ...places.map((place) => Object.values(COLUMNS).map((of) => of(place)))]
    .map((row) => `${row.map(cell).join(',')}\r\n`)
    .join('');
