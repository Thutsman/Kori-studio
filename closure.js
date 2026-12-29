// Temporary closure notice. To reuse: change these dates (Bulawayo time, UTC+2).
// It switches itself off on the REOPENS date.
(function () {
  var CLOSED_FROM = '2026-12-29', REOPENS = '2026-12-31';

  function dateIn(days) { return new Date(Date.now() + 2 * 3600e3 + days * 864e5).toISOString().slice(0, 10); }
  // Used by the booking page so nobody can reserve a closed day
  window.KORI_CLOSED_ON = function (iso) { return iso >= CLOSED_FROM && iso < REOPENS; };

  var today = dateIn(0), tomorrow = dateIn(1);
  if (today < CLOSED_FROM || today >= REOPENS) return;

  var day = new Date(REOPENS + 'T12:00:00Z').toLocaleDateString('en-GB', { weekday: 'long', day: 'numeric', month: 'long', timeZone: 'UTC' });
  var text = tomorrow === REOPENS
    ? 'We\'re closed today. We reopen tomorrow, ' + day + '.'
    : 'We\'re closed today' + (dateIn(2) === REOPENS ? ' and tomorrow' : '') + '. We reopen on ' + day + '.';
  window.KORI_CLOSED = text;

  var bar = document.createElement('div');
  bar.setAttribute('role', 'status');
  bar.textContent = text;
  bar.style.cssText = 'background:#8F4A22;color:#FFF9F0;text-align:center;padding:11px 20px;font:500 15px/1.4 Inter,system-ui,sans-serif;';
  document.currentScript.parentNode.insertBefore(bar, document.currentScript);
})();
