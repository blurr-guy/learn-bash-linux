/* common.js — small helpers shared by page modules. */

import { esc } from './ui.js';

export function getModule(manifest, id) {
  return manifest.modules.find((m) => m.id === id) || null;
}

export function getPart(manifest, id) {
  return manifest.parts.find((p) => p.id === id) || null;
}

export function moduleIndex(manifest, id) {
  return manifest.modules.findIndex((m) => m.id === id);
}

export function nextModule(manifest, id) {
  const i = moduleIndex(manifest, id);
  return i >= 0 && i < manifest.modules.length - 1 ? manifest.modules[i + 1] : null;
}

export function prevModule(manifest, id) {
  const i = moduleIndex(manifest, id);
  return i > 0 ? manifest.modules[i - 1] : null;
}

export function crumbs(items) {
  return (
    '<nav class="crumb" aria-label="Breadcrumb">' +
    items
      .map((it, i) => {
        const part = it.href ? `<a href="${esc(it.href)}">${esc(it.label)}</a>` : `<span aria-current="page">${esc(it.label)}</span>`;
        return (i > 0 ? '<span class="sep" aria-hidden="true">/</span>' : '') + part;
      })
      .join('') +
    '</nav>'
  );
}

export function notFoundHtml(what = 'page') {
  return (
    '<div class="page"><div class="wrap">' +
    '<div class="empty-state" style="margin-top:2rem">' +
    `<div class="mono" style="color:var(--red);font-size:.8rem;letter-spacing:.08em;margin-bottom:.5rem">bash: ${esc(what)}: No such file or directory</div>` +
    '<h2>404 — that route does not exist</h2>' +
    '<p>The page may have moved, or the link has a typo. Try the module list or search for what you need.</p>' +
    '<div class="btn-row" style="justify-content:center"><a class="btn btn-primary" href="#/modules">Browse modules</a><a class="btn" href="#/">Go home</a></div>' +
    '</div></div></div>'
  );
}

export function pad2(n) {
  return String(n).padStart(2, '0');
}
