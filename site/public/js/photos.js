// Opens the photos on a place's page larger, over the page, with their title and credit. The map does the same in main.js.
import { enlarge } from './lightbox.js';

const links = [...document.querySelectorAll('.gallery figure > a')];
const photos = links.map((link) => {
  const small = link.querySelector('img'),
    { alt } = small,
    { year } = link.dataset;
  return {
    src: link.href,
    alt,
    width: +small.getAttribute('width'), // as it is, and not as it is drawn
    height: +small.getAttribute('height'),
    credit() {
      const credit = document.createElement('figcaption'),
        [who, terms] = [...link.nextElementSibling.children].map((n) => n.cloneNode(true));
      credit.append(`${alt}${year && !alt.includes(year) ? `, ${year}` : ''}. By `, who, ', ', terms, '.');
      return credit;
    },
  };
});
links.forEach((link, i) => {
  link.onclick = (e) => {
    if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return; // opens it in a new tab, as any link would
    e.preventDefault();
    enlarge(photos, i, e.detail > 0); // a click by keyboard has no detail
  };
});
