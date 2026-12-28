// Puts the small photos in the table on a place's sources page. They are all in one file, which the map has loaded already if
// that is where someone came from. It is only asked for when the table is close, and each photo is only drawn when its row is.
const table = document.getElementById('photos'),
  CLOSE = { rootMargin: '600px' };
let small;
const watch = new IntersectionObserver(async (seen) => {
  const rows = seen.filter((s) => s.isIntersecting).map((s) => s.target);
  if (!rows.length) return;
  for (const row of rows) watch.unobserve(row);
  small ||= fetch(`${table.dataset.from}/thumbs.json`).then((answer) => (answer.ok ? answer.json() : {}));
  const photos = await small.catch(() => ({}));
  for (const row of rows) {
    const src = photos[row.dataset.photo];
    // The title beside it says what it shows, so it needs no description of its own.
    if (src) row.append(Object.assign(new Image(200, 150), { src, alt: '' }));
  }
}, CLOSE);
for (const row of table.querySelectorAll('[data-photo]')) watch.observe(row);
