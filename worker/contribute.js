// /contribute: how to add a place or correct one. What a contribution needs is only in the repository's guides, which this links to.
import { search } from './list.js';
import { versioned } from './files.js';
import { about, block, breadcrumb, escaped, layout, link } from './layout.js';

const GIT = 'https://github.com/OpenCommonsUK/openheritage';
const guide = (path) => `${GIT}/blob/main/${path}`;
export const GUIDE = guide('AGENTS.md'); // the one address that people give to their agents
const OFFERED = 10; // places to choose from, when several fit

// What to paste into an agent. Every agent gets the same.
export const prompt = (place) => {
  const task = !place
    ? 'Help me to choose a small place that has no 3D model yet, and add it to OpenHeritage.'
    : place.modelled
      ? `Improve the 3D model of ${place.name} (${place.id}) in OpenHeritage. Ask me what is wrong with it.`
      : `Add ${place.name} (${place.id}) to OpenHeritage.`;
  return `${task} Read ${GUIDE} and follow it from "Begin here".`;
};

// `?place=` is an id, from a link on that place's page, or whatever somebody typed in the box.
export function contribute(all, bar, url) {
  const asked = (url.searchParams.get('place') || '').trim().slice(0, 200);
  const found = !asked ? [] : all.byId.has(asked) ? [all.byId.get(asked)] : search(all, asked);
  const exact = found.filter((p) => p.name.toLowerCase() === asked.toLowerCase());
  const place = found.length === 1 ? found[0] : exact.length === 1 ? exact[0] : null;
  const choice = (p) =>
    `<li><a href="/contribute?place=${p.id}">${escaped(p.name)}</a> <span class="muted">${escaped(p.council || p.country)}</span></li>`;
  let said = '';
  if (place)
    said = `<p>${link(`/place/${place.id}`, place.name)} ${place.modelled ? 'has a 3D model already, so this asks your agent to improve it.' : 'has no 3D model yet.'} <a href="/contribute">Choose another</a></p>`;
  else if (found.length)
    said = `<p>${found.length > OFFERED ? `${found.length.toLocaleString('en-GB')} places match. These are the first ${OFFERED}` : 'Which one'}:</p>
<ul class="offered">${found.slice(0, OFFERED).map(choice).join('')}</ul>`;
  else if (asked) said = '<p>No places match. Try fewer words, or part of a name.</p>';

  const title = 'Contribute';
  const description = 'Add a heritage place to OpenHeritage in 3D with your own AI agent, or correct one that is here.';
  const main = `${breadcrumb([])}
<h1>${title}</h1>
<p class="lede">Most places here have no 3D model yet. You can make one, with an AI agent to do the drawing, or correct what is here.</p>
<div class="reference contribute">
<h2 id="agent">Add a place with an AI agent</h2>
<form action="/contribute" class="search" role="search">
  <input type="search" name="place" value="${escaped(place?.name || asked)}" placeholder="Which place?" aria-label="Which place?" autocomplete="off" />
  <button type="submit">Choose</button>
</form>
${said}
${place || !asked ? `<p>Copy this and paste it into your agent:</p>\n${block(prompt(place), 'wrap')}` : ''}
<p>It points your agent to <a href="${GUIDE}">our guide</a>, and works with any agent that can run programs on a computer. A chat that can't run programs isn't enough.</p>

<h3>What it takes</h3>
<ul>
<li><b>Time:</b> a very small place took an agent about an hour and a half in our test, much of it waiting for downloads. A castle or an estate takes far longer. Begin with something small.</li>
<li><b>A computer</b> with 8 GB of memory and about 5 GB of free space, more for a big place.</li>
<li><b>A GitHub account</b>, which is free, to send it.</li>
<li><b>You:</b> your agent will ask you to agree to the licences, and to look at its pictures beside photographs before anything is sent.</li>
</ul>

<h3>What we accept</h3>
<ul>
<li><b>Honest work.</b> Everything says how it is known, and a guess says that it is one.</li>
<li><b>Open sources only.</b> Nothing from Google Maps, Street View or any other closed map, not even to check. ${link(guide('docs/sources.md'), 'Sources you can use')}</li>
<li><b>One place at a time</b>, which passes ${link(guide('docs/recipe.md#8-see-whether-it-is-good-enough'), 'this list of checks')}.</li>
<li><b>Work that is yours to give</b>, under the ${link(guide('data/LICENSE.md'), 'Open Database License')}, so that anyone can use it.</li>
</ul>

<h3>What happens next</h3>
<ol>
<li>Your agent sends the place to GitHub as a pull request, in your name. That is public.</li>
<li>Checks run, and make pictures of each model beside its photographs.</li>
<li>Jason Cartwright, who runs this site, looks at it and may ask for changes. There is no set time for this, and not everything is accepted. ${link(guide('docs/reviewing.md'), 'What they look for')}</li>
<li>Once it is accepted, it is on the map in about 15 minutes, and your name on GitHub is on the <a href="/contributors">list of contributors</a>.</li>
</ol>

<h2 id="correct">Correct something</h2>
<ul>
<li><b>Tell us what is wrong</b> in ${link(`${GIT}/issues/new?template=fix.yml`, 'a short form on GitHub')}. Say how you know.</li>
<li><b>Change it yourself.</b> Every fact is in a file that you can edit on GitHub. ${link(guide('CONTRIBUTING.md#change-some-words-or-facts'), 'How to change a file')}</li>
<li><b>Ask your agent.</b> Give it the link to our guide and say what is wrong.</li>
</ul>

<h2 id="without">Without GitHub or an agent</h2>
<ul>
<li><b>Take photographs.</b> Put them on ${link('https://commons.wikimedia.org/wiki/Special:UploadWizard', 'Wikimedia Commons')}, which needs a free account there. Models are drawn from them. Every side of a building helps, and the plain back most of all.</li>
<li><b>Correct the map.</b> Outlines, paths and trees come from ${link('https://www.openstreetmap.org', 'OpenStreetMap')}. You can leave a note there without an account.</li>
</ul>
</div>
<script type="module" src="${versioned('/js/data.js')}"></script>
<script type="module" src="${versioned('/js/suggest.js')}"></script>`;
  return layout({ title: `${title} - OpenHeritage`, description, head: about('/contribute', title, description), bar, main });
}
