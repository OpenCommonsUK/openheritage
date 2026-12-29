// Sorts a list as soon as a sort is chosen. Without this there is a button to press.
const form = document.querySelector('.sort');
form.addEventListener('change', () => {
  const query = new URLSearchParams([...new FormData(form)].filter(([, value]) => value));
  location.assign(location.pathname + (query.size ? `?${query}` : ''));
});
