// /contributors: who has added places or changed the site, most places first. pipeline/contributors.py makes the data.
import { about, breadcrumb, escaped, jsonLink, layout, link } from './layout.js';

const NAMED = 4; // the most places to name for each person. Their number is beside it
const count = (n) => n.toLocaleString('en-GB');

function row({ rank, name, url, picture, places_added: places, changes }) {
  const named = places.slice(0, NAMED).map((p) => `<a href="/place/${p.id}" data-no-prefetch>${escaped(p.name)}</a>`);
  const more = places.length - named.length;
  return `<tr>
<td class="num">${rank}</td>
<td><div class="who">${picture ? `<img src="${escaped(picture)}" alt="" width="48" height="48" loading="lazy" />` : '<span></span>'}<div><b>${link(url, name)}</b>${named.length ? `<p class="muted">${named.join(', ')}${more ? ` and ${count(more)} more` : ''}</p>` : ''}</div></div></td>
<td class="num">${count(places.length)}</td>
<td class="num">${count(changes)}</td>
</tr>`;
}

export function contributors({ contributors: people }, bar) {
  const path = '/contributors';
  const title = 'Contributors';
  const description = 'The people who have added places to OpenHeritage or changed the site, with how much each has done.';
  const main = `${breadcrumb([])}
<div class="index-layout">
<div>
<h1>${title}</h1>
<p class="lede">The people who have added places to OpenHeritage or changed the site.</p>
<table class="contributors">
<thead><tr><th class="num" scope="col"><abbr title="Rank">#</abbr></th><th scope="col">Name on GitHub</th><th class="num" scope="col">Places added</th><th class="num" scope="col">Changes</th></tr></thead>
<tbody>
${people.map(row).join('\n')}
</tbody>
</table>
${jsonLink(`${path}.json`)}
</div>
<aside class="stats-column">
<div class="stats-panel invite">
<h2>Add your name</h2>
<p>Most places have no 3D model yet. You can make one with an AI agent, or correct what is here.</p>
<p>${link('/contribute', 'How to contribute')}</p>
</div>
</aside>
</div>`;
  const head = about(path, title, description, `${path}.json`);
  return layout({ title: `${title} - OpenHeritage`, description, head, bar, main });
}
