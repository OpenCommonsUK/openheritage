// /place/<slug>/history: every change to the model of a place, newest first. pipeline/history.py makes the data.
import { about, breadcrumb, escaped, jsonLink, layout, link } from './layout.js';

const long = (date) =>
  new Date(date).toLocaleDateString('en-GB', { day: 'numeric', month: 'long', year: 'numeric', timeZone: 'UTC' });

const picture = ({ title, url, width, height }) =>
  `<figure><a href="${escaped(url)}"><img src="${escaped(url)}" width="${width}" height="${height}" alt="3D model: ${escaped(title)}" loading="lazy" decoding="async" /></a><figcaption>${escaped(title)}</figcaption></figure>`;

const and = (names) => names.join(', ').replace(/, ([^,]*)$/, ' and $1');

const count = (tokens) =>
  tokens < 1e6 ? tokens.toLocaleString('en-GB') : `${(tokens / 1e6).toLocaleString('en-GB', { maximumFractionDigits: 1 })} million`;

// "Built using Claude Opus 5.6 in Claude Code, with 1.6 million tokens"
const built = ({ agent, models = [], tokens, by_hand }) => {
  if (by_hand) return 'Built by hand';
  const names = and(models.map(({ model, version }) => [model, version].filter(Boolean).join(' ')));
  return `Built using ${escaped([names, agent].filter(Boolean).join(' in '))}${tokens ? `, with ${count(tokens)} tokens` : ''}`;
};

const entry = ({ id, date, title, by, built_using, url, pictures = [], because = [] }) => {
  const [first, ...rest] = pictures;
  const facts = [
    `<time datetime="${date}">${long(date)}</time>`,
    by && `By ${link(`https://github.com/${by}`, by)}`,
    built_using && built(built_using),
    url && link(url, 'See the change on GitHub'),
  ];
  return `<li id="${escaped(id)}">
<h2>${escaped(title)}</h2>
<p class="muted small">${facts.filter(Boolean).join(' · ')}</p>
${because.length ? `<details><summary>${because.length === 1 ? 'What changed' : `The ${because.length} changes`}</summary><ul>${because.map((b) => `<li>${link(b.url, b.title)}</li>`).join('')}</ul></details>` : ''}
${first ? `<div class="shots">${picture(first)}</div>` : ''}
${rest.length ? `<details><summary>${rest.length === 1 ? 'One more picture' : `${rest.length} more pictures`}</summary><div class="shots many">${rest.map(picture).join('\n')}</div></details>` : ''}
</li>`;
};

export function history({ place, entries }, bar, shown) {
  const path = `/place/${place.id}/history`;
  const title = 'How this model has changed';
  const description = `Every change to the 3D model of ${place.name}, with when it was made and what it looked like.`;
  const head = about(path, `${title}, ${place.name}`, description, `${path}.json`, shown);
  const main = `${breadcrumb([[`/place/${place.id}`, place.name]])}
<h1>${title}</h1>
<p class="lede">Every change to the 3D model of ${escaped(place.name)}, newest first.</p>
<ol class="history">
${entries.map(entry).join('\n')}
</ol>
${jsonLink(`${path}.json`)}`;
  return layout({ title: `${title}, ${place.name} - OpenHeritage`, description, head, bar, main });
}
