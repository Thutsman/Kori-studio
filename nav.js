// The hamburger menu shared by every public page. Change the links here and all pages follow.
// Usage: <span data-nav></span> where the button goes, then this script right after </header>.
(function () {
  var LINKS = [
    ['Home', 'index.html'],
    ['About', 'index.html#about'],
    ['Menu', 'menu.html'],
    ['Gallery', 'index.html#gallery'],
    ['Art & Creativity', 'index.html#art'],
    ['Visit Us', 'index.html#visit'],
    ['Reserve a Table', 'book.html'],
    ['Checkout', 'checkout.html'],
    ['Instagram', 'https://instagram.com'],
    ['Facebook', 'https://www.facebook.com/share/1FoUR5HFUZ/?mibextid=wwXIfr']
  ];
  var onHome = document.currentScript.hasAttribute('data-home');
  var slot = document.querySelector('[data-nav]');
  var header = slot && slot.closest('header');
  if (!header) return;

  var css = document.createElement('style');
  // :where() keeps these as defaults, so a page's own icon-button colours still win
  css.textContent =
    ':where(.kn-btn){display:inline-flex;align-items:center;justify-content:center;width:44px;height:44px;padding:0;flex:none;background:none;border:1px solid rgba(74,95,42,.3);border-radius:3px;color:#2F3D1C;cursor:pointer}' +
    '.kn-btn svg{width:22px;height:22px}' +
    '.kn-panel{background:#FAF6F0;border-top:1px solid rgba(74,95,42,.18);max-height:calc(100vh - 150px);overflow-y:auto}' +
    '.kn-panel[hidden]{display:none}' +
    '.kn-panel ul{list-style:none;margin:0 auto;padding:12px 20px 20px;max-width:1100px}' +
    '.kn-panel a{display:block;padding:12px 0;font:500 14px/1.4 Inter,system-ui,sans-serif;letter-spacing:.2em;text-transform:uppercase;text-decoration:none;color:#2F3D1C}' +
    '.kn-panel a[aria-current="page"]{color:#A85F32}' +
    'html.dark .kn-panel{background:#1E2418;border-top-color:rgba(245,240,230,.12)}' +
    'html.dark .kn-panel a{color:#F5F0E6}html.dark .kn-panel a[aria-current="page"]{color:#D9B98F}' +
    'html.dark :where(.kn-btn){color:#F5F0E6;border-color:rgba(245,240,230,.25)}' +
    // Phones: the text link beside the button moves into the menu
    '@media (max-width:639px){.kn-wide{display:none!important}}' +
    // The home page already shows its links across the top on large screens
    (onHome ? '@media (min-width:1024px){.kn-btn,.kn-panel{display:none!important}}' : '');
  document.head.appendChild(css);

  var OPEN = 'M4 6h16M4 12h16M4 18h16', CLOSE = 'M6 6l12 12M18 6L6 18';
  var btn = document.createElement('button');
  btn.type = 'button';
  btn.className = 'kn-btn nav-icon-btn';
  btn.setAttribute('aria-controls', 'kn-panel');
  btn.innerHTML = '<svg fill="none" stroke="currentColor" viewBox="0 0 24 24" aria-hidden="true"><path stroke-linecap="round" stroke-width="1.5"/></svg>';

  var panel = document.createElement('nav');
  panel.id = 'kn-panel';
  panel.className = 'kn-panel';
  panel.setAttribute('aria-label', 'Site menu');
  var list = panel.appendChild(document.createElement('ul'));
  var here = location.pathname.split('/').pop().replace('.html', '') || 'index';
  LINKS.forEach(function (link) {
    var a = list.appendChild(document.createElement('li')).appendChild(document.createElement('a'));
    a.textContent = link[0];
    if (link[0] === 'Facebook') a.insertAdjacentHTML('afterbegin', '<svg width="18" height="18" fill="currentColor" viewBox="0 0 24 24" aria-hidden="true" style="display:inline;vertical-align:-3px;margin-right:10px"><path d="M24 12.073C24 5.405 18.627 0 12 0S0 5.405 0 12.073C0 18.1 4.388 23.094 10.125 24v-8.437H7.078v-3.49h3.047V9.413c0-3.026 1.792-4.697 4.533-4.697 1.312 0 2.686.236 2.686.236v2.971h-1.513c-1.491 0-1.956.93-1.956 1.886v2.264h3.328l-.532 3.49h-2.796V24C19.612 23.094 24 18.1 24 12.073z"/></svg>');
    a.href = onHome && link[1].indexOf('index.html#') === 0 ? link[1].slice(10) : link[1];
    if (link[1].replace('.html', '') === here) a.setAttribute('aria-current', 'page');
    if (link[1].indexOf('http') === 0) { a.target = '_blank'; a.rel = 'noopener noreferrer'; }
  });

  function set(open) {
    panel.hidden = !open;
    btn.setAttribute('aria-expanded', String(open));
    btn.setAttribute('aria-label', open ? 'Close menu' : 'Open menu');
    btn.querySelector('path').setAttribute('d', open ? CLOSE : OPEN);
  }
  set(false);
  btn.addEventListener('click', function () { set(panel.hidden); });
  // On each link, so the menu is closed before the home page measures the header to scroll
  list.querySelectorAll('a').forEach(function (a) { a.addEventListener('click', function () { set(false); }); });
  document.addEventListener('keydown', function (e) { if (e.key === 'Escape' && !panel.hidden) { set(false); btn.focus(); } });
  document.addEventListener('click', function (e) { if (!panel.hidden && !header.contains(e.target)) set(false); });

  slot.replaceWith(btn);
  header.appendChild(panel);
})();
