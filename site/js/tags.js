// The address and the look of a tag, such as "abbey or priory". The Worker and the map both make links from them.
const PROPER =
  /\b(antonine wall|bronze age|edwardian|georgian|hadrian's wall|iron age|neolithic|norman|pictish|roman|saxon|stuart|tudor|victorian|viking)\b/g; // tags are in lower case in the data, names included

export const tagId = (tag) =>
  tag
    .toLowerCase()
    .replace(/['’]/g, '')
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-|-$/g, '');
export const tagName = (tag) => tag.replace(PROPER, (name) => name.replace(/(^| )[a-z]/g, (start) => start.toUpperCase()));
