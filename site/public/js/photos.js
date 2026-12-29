// Opens the photos on a place's page larger, over the page, with their title and credit. The map does the same in main.js.
const box = document.createElement('dialog');
box.id = 'large';
box.setAttribute('aria-label', 'Photo');
box.innerHTML = `<div><button type="button" class="close" aria-label="Close"><svg viewBox="0 0 20 20" fill="none" stroke="currentColor" stroke-width="2.5" aria-hidden="true"><path d="m4 4 12 12M16 4 4 16" /></svg></button><figure></figure></div>`;
document.body.append(box);

function enlarge(link, pointed) {
  const small = link.querySelector('img'),
    [who, terms] = [...link.nextElementSibling.children].map((n) => n.cloneNode(true)),
    [width, height] = ['width', 'height'].map((side) => +small.getAttribute(side)), // as it is, and not as it is drawn
    img = Object.assign(new Image(width, height), { src: link.href, alt: small.alt }),
    credit = document.createElement('figcaption');
  img.style.setProperty('--width', `${width}px`);
  img.style.setProperty('--shape', width / height);
  const { year } = link.dataset;
  credit.append(`${small.alt}${year && !small.alt.includes(year) ? `, ${year}` : ''}. By `, who, ', ', terms, '.');
  box.querySelector('figure').replaceChildren(img, credit);
  box.classList.toggle('pointed', pointed); // a click by keyboard has no detail
  box.showModal();
}
box.onkeydown = () => box.classList.remove('pointed');
box.onclick = (e) => {
  if (e.target === box || e.target.closest('.close')) box.close(); // the dialog itself is only hit outside the photo
};
for (const link of document.querySelectorAll('.gallery figure > a'))
  link.onclick = (e) => {
    if (e.metaKey || e.ctrlKey || e.shiftKey || e.altKey) return; // opens it in a new tab, as any link would
    e.preventDefault();
    enlarge(link, e.detail > 0);
  };
