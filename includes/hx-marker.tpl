{* :has() fallback - CSS uses body.hx-NAME / #hx-NAME ~ body instead of body:has(X); this script sets those markers. Keep MARKERS in sync with the CSS. *}
<script>{literal}
(function () {
    var MARKERS = [[".home","c","hx-home"],[".pc-globe-panel","c","hx-pc-globe-panel"],[".ac-console","c","hx-ac-console"],[".login-form","c","hx-login-form"],[".view-ticket","c","hx-view-ticket"],[".announcements","c","hx-announcements"],[".card-title","c","hx-card-title"],[".product-details","c","hx-product-details"],[".aether-explore-shell","c","hx-aether-explore-shell"],[".lyer-explore-shell","c","hx-lyer-explore-shell"],["[id^=\"port80_\"]","c","hx-id-port80_"],["#order-standard_cart","i","hx-order-standard_cart"],["#tableTicketsList","i","hx-tableTicketsList"],["#inputSubject","i","hx-inputSubject"],["#inputMessage","i","hx-inputMessage"],["#tableInvoicesList","i","hx-tableInvoicesList"],["#inputFirstName","i","hx-inputFirstName"],["#tabOverview","i","hx-tabOverview"]];
    var d = document;
    function apply() {
        var b = d.body;
        if (!b) { return; }
        for (var i = 0; i < MARKERS.length; i++) {
            var sel = MARKERS[i][0], type = MARKERS[i][1], name = MARKERS[i][2];
            var on = !!b.querySelector(sel);
            if (type === 'c') {
                if (on !== b.classList.contains(name)) { b.classList[on ? 'add' : 'remove'](name); }
            } else {
                var el = d.getElementById(name);
                if (on && !el) { el = d.createElement('i'); el.id = name; el.style.display = 'none'; d.documentElement.insertBefore(el, b); }
                else if (!on && el) { el.parentNode.removeChild(el); }
            }
        }
    }
    if (window.MutationObserver) { new MutationObserver(apply).observe(d.documentElement, { childList: true, subtree: true }); }
    d.addEventListener('DOMContentLoaded', apply);
    apply();
})();
{/literal}</script>
