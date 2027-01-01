// Licences and list entries in words and links, and the software the map uses.
const LICENCES = {
  'ODbL-1.0': ['Open Database Licence (ODbL)', 'https://opendatacommons.org/licenses/odbl/1-0/'],
  'OGL-UK-3.0': ['Open Government Licence v3.0', 'https://www.nationalarchives.gov.uk/doc/open-government-licence/version/3/'],
  'CC0-1.0': ['CC0', 'https://creativecommons.org/publicdomain/zero/1.0/'],
  'facts-only': ['Facts only, nothing copied'],
  'LicenseRef-public-domain': ['Public domain'],
  'LicenseRef-Copernicus': ['Copernicus licence, free and open'],
  'LicenseRef-per-photo': ['Each photo has its own licence'],
};
// An SPDX licence id as a name, linked to its text if it has one.
export function licence(id, link) {
  const cc = /^CC-(BY(?:-SA)?)-(\d\.\d)$/.exec(id),
    [name, url] = cc
      ? [`CC ${cc[1]} ${cc[2]}`, `https://creativecommons.org/licenses/${cc[1].toLowerCase()}/${cc[2]}/`]
      : LICENCES[id] || [id];
  return [url ? link(url, name) : name];
}
// Where to read an official list entry such as NHLE 1045032. Not every list has a page for each entry.
export function listing(entry) {
  const [list, number] = entry.split(' ');
  return { NHLE: 'https://historicengland.org.uk/listing/the-list/list-entry/' + number }[list];
}
// The address of an official website as we link to it, which tells whoever runs it that the visitor came from us. The data has it without this.
// Some websites say a page isn't there if its address has anything added, so links to those stay as they are.
const AS_THEY_ARE = new Set(['www.theforthbridges.org']);
export function referred(url) {
  const to = new URL(url);
  if (AS_THEY_ARE.has(to.hostname)) return url;
  to.searchParams.set('ref', 'openheritage.uk');
  return to.href;
}
export const SOFTWARE = [
  ['MapLibre GL JS 6.21.0', 'https://maplibre.org/', 'The map', 'BSD 3-Clause'],
  ['three.js r187', 'https://threejs.org/', 'Buildings, trees and plants in 3D', 'MIT'],
  ['Maki 8.2.0', 'https://github.com/mapbox/maki', 'Some of the icons on the map', 'CC0 1.0'],
  ['Temaki 5.13.0', 'https://github.com/rapideditor/temaki', 'Some of the icons on the map', 'CC0 1.0'],
  ['Inter typeface', 'https://rsms.me/inter/', 'Text', 'SIL Open Font License 1.1'],
];
