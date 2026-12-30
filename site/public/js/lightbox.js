// Photos as large as they fit, over the page, with ways to the next and the one before: the arrow keys, two buttons and a swipe.
// A place's page and the map both use it, and each has its own styles for it. No file is named here, because pipeline/changed.py takes
// a name in the map's code to mean that the map uses that file.
const box = document.createElement('dialog');
box.id = 'large';
box.setAttribute('aria-label', 'Photo');
const button = (name, label, path) =>
  `<button type="button" class="${name}" aria-label="${label}"><svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true"><path d="${path}" /></svg></button>`;
box.innerHTML = `<div>${button('close', 'Close', 'm4 4 12 12M16 4 4 16')}<figure aria-live="polite"></figure></div>
${button('before', 'Previous photo', 'M13 3 6 10l7 7')}${button('next', 'Next photo', 'm7 3 7 7-7 7')}`;
document.body.append(box);

let photos = [],
  at = 0,
  closed;

function picture({ src, alt, width, height }) {
  const img = Object.assign(new Image(width, height), { src, alt });
  img.style.setProperty('--width', `${width}px`);
  img.style.setProperty('--shape', width / height);
  return img;
}
function show() {
  const credit = photos[at].credit(),
    many = photos.length > 1;
  if (many) credit.prepend(Object.assign(document.createElement('span'), { className: 'count', textContent: `${at + 1} of ${photos.length}` }));
  box.querySelector('figure').replaceChildren(picture(photos[at]), credit);
  for (const b of box.querySelectorAll('.before, .next')) b.hidden = !many;
  if (many) for (const by of [1, -1]) new Image().src = photos[beside(by)].src; // so that they are there when they are asked for
}
// The last photo is followed by the first.
const beside = (by) => (at + by + photos.length) % photos.length;
function step(by) {
  if (photos.length < 2) return;
  at = beside(by);
  show();
}

// `all` has the src, alt, width and height of each photo, and credit(), which makes its <figcaption>. `first` is the one to begin with.
// `pointed` is whether it was opened with a mouse or a finger. `after` is told which photo was showing when it closed.
export function enlarge(all, first, pointed, after) {
  [photos, at, closed] = [all, first, after];
  show();
  box.classList.toggle('pointed', pointed);
  box.showModal(); // the browser closes it with Escape and gives the focus back
}
box.onclose = () => closed?.(at);
box.onkeydown = (e) => {
  const by = { ArrowLeft: -1, ArrowRight: 1 }[e.key];
  if (!by) return box.classList.remove('pointed');
  if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return; // Alt and an arrow is the browser's own way back
  e.preventDefault();
  step(by);
};
box.onclick = (e) => {
  if (e.target.closest('.before')) step(-1);
  else if (e.target.closest('.next')) step(1);
  else if (e.target === box || e.target.closest('.close')) box.close(); // the dialog itself is only hit outside the photo
};

// A swipe. The styles leave up, down and pinching to the browser, which then cancels the pointer.
let from = null;
box.onpointerdown = (e) => {
  from = e.isPrimary && e.pointerType !== 'mouse' && !(visualViewport?.scale > 1.01) ? e : null;
};
box.onpointercancel = () => (from = null);
box.onpointerup = (e) => {
  if (!from || e.pointerId !== from.pointerId) return;
  const [x, y] = [e.clientX - from.clientX, e.clientY - from.clientY];
  from = null;
  if (Math.abs(x) > 40 && Math.abs(x) > 1.5 * Math.abs(y)) step(x < 0 ? 1 : -1);
};
