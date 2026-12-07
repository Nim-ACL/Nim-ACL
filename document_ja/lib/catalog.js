/* Progressive enhancement: every library link remains available without JS. */
(() => {
  'use strict';
  const ja = document.documentElement.lang === 'ja';
  const root = document.documentElement;
  const themeButton = document.getElementById('theme-toggle');
  function setTheme(theme) {
    root.dataset.theme = theme;
    if (themeButton) {
      themeButton.setAttribute('aria-pressed', String(theme === 'dark'));
      themeButton.textContent = ja ? (theme === 'dark' ? 'ライト表示' : 'ダーク表示') : (theme === 'dark' ? 'Light mode' : 'Dark mode');
    }
  }
  let saved;
  try { saved = localStorage.getItem('nim-acl-theme'); } catch (_) { /* private storage */ }
  const media = matchMedia('(prefers-color-scheme: dark)');
  setTheme(saved === 'dark' || saved === 'light' ? saved : (media.matches ? 'dark' : 'light'));
  media.addEventListener('change', event => { if (!saved) setTheme(event.matches ? 'dark' : 'light'); });
  if (themeButton) themeButton.addEventListener('click', () => {
    saved = root.dataset.theme === 'dark' ? 'light' : 'dark'; setTheme(saved);
    try { localStorage.setItem('nim-acl-theme', saved); } catch (_) { /* no persistence */ }
  });
  const search = document.getElementById('catalog-search');
  if (!search) return;
  // Native details keeps all shortcut links available without JavaScript.
  // With enhancement, start compact; users can open it normally with keyboard
  // or pointer. Do not force its state again on resize or filter changes.
  const quickLinks = document.getElementById('catalog-quicklinks');
  if (quickLinks) quickLinks.open = false;
  const category = document.getElementById('catalog-category');
  const showUnavailable = document.getElementById('catalog-show-unavailable');
  if (showUnavailable) {
    document.getElementById('catalog-availability').hidden = false;
    showUnavailable.addEventListener('change', filter);
  }
  const rows = [...document.querySelectorAll('.catalog-table tbody tr')];
  const normalize = text => text.normalize('NFKC').toLowerCase().replace(/[_\-\u2010-\u2015\u2212]/g, '').replace(/\s+/g, ' ').trim();
  const compact = text => text.replace(/ /g, '');
  const haystacks = rows.map(row => row.dataset.search.split('\n').map(normalize).filter(Boolean));
  const compactNames = haystacks.map(fields => fields.map(compact));
  function filter() {
    const query = normalize(search.value);
    const terms = query.split(' ').filter(Boolean);
    const joined = compact(query);
    let visible = 0;
    rows.forEach((row, i) => {
      const matches = compactNames[i].some(field => field.includes(joined)) ||
        terms.every(term => haystacks[i].some(field => field.includes(term)));
      const unavailable = row.dataset.releaseUnavailable === 'true' && !query && !showUnavailable?.checked;
      row.hidden = unavailable || Boolean(category.value && row.dataset.category !== category.value) || !matches;
      if (!row.hidden) visible++;
    });
    document.getElementById('catalog-count').textContent = ja ? `${visible} / ${rows.length} 件` : `${visible} / ${rows.length} libraries`;
    document.getElementById('catalog-empty').hidden = visible !== 0;
  }
  search.addEventListener('input', filter);
  category.addEventListener('change', filter);
  document.getElementById('catalog-clear').addEventListener('click', () => { search.value = ''; category.value = ''; filter(); search.focus(); });
  document.addEventListener('keydown', event => {
    if (event.key === '/' && !event.ctrlKey && !event.metaKey && !event.altKey && !event.isComposing && !event.target.closest('input, textarea, select, [contenteditable="true"]')) { event.preventDefault(); search.focus(); }
  });
  for (const button of document.querySelectorAll('.copy-import')) button.addEventListener('click', async () => {
    const text = button.dataset.copy;
    const status = document.getElementById('catalog-copy-status');
    try {
      if (navigator.clipboard && window.isSecureContext) await navigator.clipboard.writeText(text);
      else {
        const textarea = document.createElement('textarea'); textarea.value = text;
        textarea.className = 'clipboard-fallback'; document.body.append(textarea); textarea.select();
        let copied;
        try { copied = document.execCommand('copy'); } finally { textarea.remove(); button.focus(); }
        if (!copied) throw new Error('copy unavailable');
      }
      status.textContent = (ja ? 'コピーしました: ' : 'Copied: ') + text;
    } catch (_) { status.textContent = ja ? 'コピーできませんでした。import文を選択してコピーしてください。' : 'Copy unavailable. Select and copy the import text.'; }
  });
  function legacyNavigation() {
    let id; try { id = decodeURIComponent(location.hash.slice(1)); } catch (_) { return; }
    const target = document.getElementById(id);
    const enclosingDetails = target && target.closest('details');
    if (enclosingDetails && !enclosingDetails.open) {
      enclosingDetails.open = true;
      target.scrollIntoView({block: 'start'});
    }
    if (target && target.dataset.categoryTarget) {
      category.value = target.dataset.categoryTarget === 'all' ? '' : target.dataset.categoryTarget;
      search.value = '';
      filter(); search.scrollIntoView({block: 'center'});
    }
  }
  window.addEventListener('hashchange', legacyNavigation);
  filter(); legacyNavigation();
})();
