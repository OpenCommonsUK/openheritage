// /places.csv: the list of places for a spreadsheet, with a row for each place. The columns are the fields of places.geojson.
import { SITE } from './layout.js';

const FACTS = ['council', 'period', 'tags', 'description', 'websites', 'listing', 'wikidata', 'osm', 'wikipedia', 'part_of'];
const COLUMNS = {
  id: (p) => p.id,
  name: (p) => p.name,
  other_names: (p) => Object.values(p.other_names || {}).flat(),
  operator: (p) => p.operator,
  country: (p) => p.country,
  latitude: (p) => p.at[1],
  longitude: (p) => p.at[0],
  ...Object.fromEntries(FACTS.map((name) => [name, (p) => p[name]])),
  location_source: (p) => p.location_source,
  location_accuracy: (p) => p.location_accuracy,
  has_model: (p) => (p.modelled ? 'yes' : 'no'),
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
