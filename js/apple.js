/**
 * LyerHost Apple theme - restrained JS enhancements.
 * Does not interfere with WHMCS core scripts.
 */
(function () {
    'use strict';

    // Add a subtle shadow to the header once the page scrolls.
    var header = document.querySelector('.apple-header');
    if (header) {
        var onScroll = function () {
            if (window.pageYOffset > 4) {
                header.classList.add('is-scrolled');
            } else {
                header.classList.remove('is-scrolled');
            }
        };
        window.addEventListener('scroll', onScroll, { passive: true });
        onScroll();
    }

    // Close the collapsed mobile navigation when a nav link is tapped.
    document.querySelectorAll('#appleMainNav a').forEach(function (link) {
        link.addEventListener('click', function () {
            var collapse = document.getElementById('appleMainNav');
            if (collapse && collapse.classList.contains('show')) {
                jQuery(collapse).collapse('hide');
            }
        });
    });
})();
