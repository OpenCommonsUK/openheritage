// The address and the look of a tag, such as "abbey or priory". The Worker and the map both make links from them.
const PROPER = new RegExp(
  `\\b(${[
    'antonine wall',
    'augustinian',
    'augustus pugin',
    'beatrix potter',
    'benedictine',
    'bronze age',
    'capability brown',
    'charles rennie mackintosh',
    'cistercian',
    'civil war',
    'cluniac',
    'duke of wellington',
    'edward i',
    'edwardian',
    'edwin lutyens',
    'french',
    'george gilbert scott',
    'georgian',
    "hadrian's wall",
    'harry potter',
    'henry viii',
    'humphry repton',
    'iron age',
    'italian',
    'jacobite',
    'james gibbs',
    'james wyatt',
    'john nash',
    'knights hospitaller',
    'knights templar',
    'lady anne clifford',
    'mary queen of scots',
    'national trust',
    'neolithic',
    'norman',
    'palladian',
    'pictish',
    'premonstratensian',
    'robert adam',
    'robert burns',
    'robert the bruce',
    'roman',
    'saxon',
    'st ninian',
    'st patrick',
    'stuart',
    'tudor',
    'victorian',
    'viking',
    'walter scott',
    'welsh',
    'william adam',
    'william burges',
    'william morris',
  ].join('|')})\\b`,
  'g',
); // tags are in lower case in the data, names included

export const tagId = (tag) =>
  tag
    .toLowerCase()
    .replace(/['’]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
export const tagName = (tag) =>
  tag.replace(PROPER, (name) => name.replace(/\b(?!(of|the|s)\b)(viii\b|[a-z])/g, (start) => start.toUpperCase()));
