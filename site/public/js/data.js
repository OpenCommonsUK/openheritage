// The pages about the data and about contributing: copies what is beside a Copy button, and lists another place's files as soon as it is chosen.
const form = document.querySelector('.choose');
form?.addEventListener('change', () => location.assign(`/data?${new URLSearchParams(new FormData(form))}#place`));

for (const button of document.querySelectorAll('.copy')) {
  button.hidden = !navigator.clipboard;
  button.addEventListener('click', async () => {
    try {
      await navigator.clipboard.writeText(button.nextElementSibling.textContent);
      button.textContent = 'Copied';
    } catch {
      button.textContent = "Couldn't copy";
    }
    setTimeout(() => (button.textContent = 'Copy'), 2000);
  });
}
