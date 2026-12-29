// Suggests places under the box on the page about contributing, as somebody types. Without this, the button lists what matches.
const MOST = 8;
const box = document.querySelector('input[name="place"]');
const list = document.createElement('ul');
list.id = 'suggestions';
list.setAttribute('role', 'listbox');
list.setAttribute('aria-label', 'Places');
list.hidden = true;
box.after(list);
for (const [name, value] of Object.entries({
  role: 'combobox',
  'aria-autocomplete': 'list',
  'aria-controls': list.id,
  'aria-expanded': 'false',
}))
  box.setAttribute(name, value);

let at = -1, // which suggestion the arrow keys are on
  timer,
  asking;

function show(places) {
  at = -1;
  box.removeAttribute('aria-activedescendant');
  list.replaceChildren(
    ...places.map((place, i) => {
      const line = document.createElement('li');
      line.id = `suggestion-${i}`;
      line.setAttribute('role', 'option');
      line.setAttribute('aria-selected', 'false');
      line.dataset.place = place.id;
      const where = document.createElement('span');
      where.textContent = [place.council || place.country, place.has_model && 'has a 3D model'].filter(Boolean).join(', ');
      line.append(place.name, ' ', where);
      return line;
    }),
  );
  list.hidden = !places.length;
  box.setAttribute('aria-expanded', String(!list.hidden));
}

function move(to) {
  list.children[at]?.setAttribute('aria-selected', 'false');
  at = (to + list.children.length) % list.children.length;
  const line = list.children[at];
  line.setAttribute('aria-selected', 'true');
  line.scrollIntoView({ block: 'nearest' });
  box.setAttribute('aria-activedescendant', line.id);
}

const choose = (line) => location.assign(`/contribute?place=${line.dataset.place}`);

async function suggest() {
  const typed = box.value.trim();
  if (typed.length < 2) return show([]);
  asking = new AbortController();
  try {
    const answer = await fetch(`/search.json?${new URLSearchParams({ q: typed })}`, { signal: asking.signal });
    if (answer.ok) show((await answer.json()).results.slice(0, MOST));
  } catch {
    // Something else has been typed since, or there is no connection. The button still works.
  }
}

box.addEventListener('input', () => {
  clearTimeout(timer);
  asking?.abort(); // so that a slow answer never replaces a newer one
  timer = setTimeout(suggest, 120);
});
box.addEventListener('keydown', (e) => {
  if (list.hidden || e.isComposing) return;
  if (e.key === 'ArrowDown') move(at + 1);
  else if (e.key === 'ArrowUp') move(at < 0 ? -1 : at - 1);
  else if (e.key === 'Enter' && at >= 0) choose(list.children[at]);
  else if (e.key === 'Escape') show([]);
  else return;
  e.preventDefault();
});
box.addEventListener('blur', () => {
  clearTimeout(timer);
  asking?.abort();
  show([]);
});
list.addEventListener('pointerdown', (e) => e.preventDefault()); // or the box would lose its place, and the list would go before the click
list.addEventListener('click', (e) => {
  const line = e.target.closest('li');
  if (line) choose(line);
});
