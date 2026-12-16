/* Pasan Hardware — shared effects: count-up numbers + mutation watcher.
   Included on every page after the page's own scripts. */
(function () {
  if (window.__pasanFx) return;
  window.__pasanFx = true;

  // Matches plain numbers / money like "1,234", "₱ 1299.00", "45%", "8.00 h"
  var NUM = /^\s*(₱|PHP|Php)?\s*(-?[\d,]+(?:\.\d+)?)\s*(%|h|hr|hrs|min|mins|pcs|kg|x)?\s*$/i;
  var DUR = 800; // ms
  var SEL = ".num, .stat .num, .money, .cart-total b, #cartTotal, .cart-line .sub, tfoot td";

  function animate(el) {
    if (!el || el.dataset.fxBusy) return;
    var txt = el.textContent;
    // Skip if this element already animated to this exact text —
    // otherwise our own text updates re-trigger the observer in a loop.
    if (el.dataset.fxLast === txt) return;
    var m = NUM.exec(txt);
    if (!m) return;
    var target = parseFloat(m[2].replace(/,/g, ""));
    if (!isFinite(target) || Math.abs(target) < 0.5) return;
    var decimals = (m[2].split(".")[1] || "").length;
    var useComma = /,/.test(m[2]) || Math.abs(target) >= 1000;
    var pre = m[1] ? m[1] + " " : "";
    var suf = m[3] ? " " + m[3] : "";
    var start = performance.now();
    el.dataset.fxBusy = "1";
    el.dataset.fxLast = txt;

    function frame(t) {
      var p = Math.min(1, (t - start) / DUR);
      var e = 1 - Math.pow(1 - p, 3); // ease-out cubic
      var s = (target * e).toFixed(decimals);
      if (useComma) s = Number(s).toLocaleString("en-US", { minimumFractionDigits: decimals, maximumFractionDigits: decimals });
      el.textContent = pre + s + suf;
      if (p < 1) requestAnimationFrame(frame);
      else { delete el.dataset.fxBusy; el.textContent = txt; }
    }
    requestAnimationFrame(frame);
  }

  function scan() {
    var els = document.querySelectorAll(SEL);
    for (var i = 0; i < els.length; i++) animate(els[i]);
  }

  // Re-run whenever the page re-renders numbers (search, filters, checkout…)
  var timer;
  var mo = new MutationObserver(function () {
    clearTimeout(timer);
    timer = setTimeout(scan, 120);
  });
  mo.observe(document.documentElement, { childList: true, characterData: true, subtree: true });

  if (document.readyState === "loading") document.addEventListener("DOMContentLoaded", scan);
  else scan();

  // Little pop animation on anything clickable when pressed
  document.addEventListener("click", function (e) {
    var t = e.target.closest(".btn, nav a, .user-chip, .rowbtn, .rm, .user-menu-item, .stat");
    if (!t) return;
    t.classList.remove("fx-pop");
    void t.offsetWidth; // restart animation
    t.classList.add("fx-pop");
    setTimeout(function () { t.classList.remove("fx-pop"); }, 300);
  });
})();
