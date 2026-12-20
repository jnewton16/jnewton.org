(() => {
  const page = document.querySelector('.pet-page');
  const dialog = page?.querySelector('.pet-dialog');
  if (!dialog || typeof dialog.showModal !== 'function') return;
  const photo = dialog.querySelector('img');
  const caption = dialog.querySelector('[data-pet-caption]');
  const count = dialog.querySelector('[data-pet-count]');
  let photos = [], index = 0, trigger = null;
  function show(i) {
    index = (i + photos.length) % photos.length;
    const a = photos[index];
    photo.src = a.href; photo.alt = a.querySelector('img').alt;
    caption.textContent = a.dataset.caption || "";
    caption.hidden = !caption.textContent;
    count.textContent = `${index + 1} / ${photos.length}`;
  }
  page.addEventListener('click', e => {
    const a = e.target.closest('a[data-pet-photo]');
    if (!a || e.metaKey || e.ctrlKey || e.shiftKey || e.altKey || e.button !== 0) return;
    e.preventDefault(); trigger = a;
    photos = Array.from(a.closest('.pet-card').querySelectorAll('a[data-pet-photo]'));
    show(photos.indexOf(a)); dialog.showModal();
    dialog.querySelector('[data-pet-close]').focus();
  });
  dialog.querySelector('[data-pet-prev]').onclick = () => show(index - 1);
  dialog.querySelector('[data-pet-next]').onclick = () => show(index + 1);
  dialog.querySelector('[data-pet-close]').onclick = () => dialog.close();
  dialog.addEventListener('keydown', e => {
    if (e.key === 'ArrowLeft' || e.key === 'ArrowRight') { e.preventDefault(); show(index + (e.key === 'ArrowLeft' ? -1 : 1)); }
  });
  dialog.addEventListener('click', e => { if (e.target === dialog) dialog.close(); });
  dialog.addEventListener('close', () => { photo.removeAttribute('src'); trigger?.focus(); });
})();
