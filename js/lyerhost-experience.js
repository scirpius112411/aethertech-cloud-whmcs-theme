(function () {
  'use strict';
  var rootPath = '/templates/aethertech-cloud';
  var params = new URLSearchParams(location.search);

  function globeMarkup(mode) {
    return '<div class="lyer-globe-stage" data-lyer-globe data-mode="' + mode + '">' +
      '<canvas aria-label="可拖动、缩放并Selectnode的交互式全球网络地图"></canvas>' +
      '<div class="lyer-globe-loading"><i></i><span>Building the global network</span></div>' +
      '<div class="lyer-node-panel" data-globe-panel></div>' +
      '<div class="lyer-region-list" data-globe-fallback aria-label="node列表"></div>' +
      '<div class="lyer-globe-hint">Drag to rotate · scroll to zoom · click a node</div>' +
    '</div>';
  }

  function storeRoute() {
    var pathMatch = location.pathname.match(/\/store\/([^/?]+)/);
    var queryMatch = (params.get('rp') || '').match(/\/store\/([^/?]+)/);
    return decodeURIComponent((pathMatch || queryMatch || [])[1] || 'hongkong');
  }

  function categoryContent() {
    return document.querySelector('#order-standard_cart .row > .col-md-9, #order-standard_cart .col-md-9, #order-standard_cart .pull-md-right, #order-standard_cart .cart-body') || document.querySelector('#order-standard_cart');
  }

  function productNodes() {
    return Array.prototype.filter.call(document.querySelectorAll('#products .product, .products .product'), function (item) {
      return item.querySelector('a[id$="-order-button"], a[href*="/store/"]');
    });
  }

  function productData(node, index) {
    var order = node.querySelector('a[id$="-order-button"], a[href*="/store/"]');
    var priceNode = node.querySelector('[id$="-price"], .product-price, .price');
    var descriptionNode = node.querySelector('[id$="-description"] > p, .product-desc > p, .product-description > p, .product-desc p, .product-description p');
    var heading = node.querySelector('header, .product-title, h3, h4');
    var headingText = heading ? Array.prototype.map.call(heading.children, function (part) { return part.textContent.trim(); }).filter(Boolean) : [];
    if (!headingText.length && heading) headingText = [heading.textContent.trim()];
    var available = headingText.find(function (part) { return /available|stock|库存/i.test(part); }) || '库存由 WHMCS LiveBack';
    var name = headingText.find(function (part) { return !/available|stock|库存/i.test(part); });
    if (!name && heading) name = heading.textContent.replace(/\d*\s*available.*$/i, '').trim();
    name = name || ('Compute ' + (index + 1));
    return {
      id: node.id || ('plan-' + index),
      name: name,
      available: available,
      description: descriptionNode ? descriptionNode.textContent.replace(/\s+/g, ' ').trim() : '',
      price: priceNode ? priceNode.textContent.replace(/\s+/g, ' ').trim() : 'Price shown at checkout',
      features: Array.prototype.map.call(node.querySelectorAll('li'), function (item) { return item.textContent.replace(/\s+/g, ' ').trim(); }).filter(Boolean),
      orderUrl: order ? order.href : '#'
    };
  }

  function mountProductCockpit(content, route) {
    document.body.classList.add('lyer-product-mode');
    content.classList.add('lyer-route-content');
    var sourceProducts = productNodes().map(productData);
    var titleNode = content.querySelector('h1');
    var categoryLink = Array.prototype.find.call(document.querySelectorAll('#order-standard_cart a[href*="/store/"]'), function (link) { return link.href.indexOf('/store/' + route) !== -1; });
    var locationName = categoryLink ? categoryLink.textContent.trim() : (titleNode ? titleNode.textContent.trim() : route.toUpperCase());
    var backParams = new URLSearchParams(location.search);
    backParams.delete('aetherNode');
    backParams.delete('phase');
    var backUrl = location.pathname + '?' + backParams.toString();
    var cockpit = document.createElement('section');
    cockpit.className = 'lyer-product-cockpit';
    cockpit.innerHTML = '<header class="lyer-cockpit-header"><a class="lyer-back-atlas" href="' + backUrl + '">← Back to global nodes</a><div class="lyer-cockpit-heading"><div><span>NODE / ' + route.toUpperCase() + '</span><h1>' + locationName + '</h1></div><p>Select一个Resource specs，右侧将展开完整配置。All purchases continue through the secure WHMCS checkout.</p></div></header>' +
      '<div class="lyer-cockpit-status"><span><i></i> NODE REACHABLE <small>演示status</small></span><span>PRODUCT CATALOG / LIVE</span><span>LYERHOST COMPUTE FABRIC</span></div>' +
      '<div class="lyer-resource-console"><nav class="lyer-plan-index" aria-label="Resource specs"></nav><article class="lyer-plan-inspector" aria-live="polite"></article></div>' +
      '<footer class="lyer-cockpit-footer"><span>Prices, availability, and order status are provided by WHMCS</span><a href="/cart.php?a=view">View cart →</a></footer>';
    content.insertBefore(cockpit, content.firstChild);
    var nav = cockpit.querySelector('.lyer-plan-index');
    var inspector = cockpit.querySelector('.lyer-plan-inspector');

    function selectPlan(plan, button) {
      nav.querySelectorAll('button').forEach(function (item) { item.classList.toggle('is-active', item === button); });
      inspector.classList.remove('is-entering');
      void inspector.offsetWidth;
      inspector.classList.add('is-entering');
      inspector.innerHTML = '<div class="lyer-inspector-code">' + plan.id.toUpperCase() + '</div><div class="lyer-inspector-title"><div><small>SELECTED RESOURCE</small><h2>' + plan.name + '</h2><p>' + plan.description + '</p></div><div class="lyer-inspector-price">' + plan.price + '<small>' + plan.available + '</small></div></div>' +
        '<div class="lyer-spec-field">' + (plan.features.length ? plan.features.map(function (feature, featureIndex) { return '<div><span>' + String(featureIndex + 1).padStart(2, '0') + '</span><p>' + feature + '</p></div>'; }).join('') : '<div><span>--</span><p>No structured specifications are available. Continue to checkout for details.</p></div>') + '</div>' +
        '<div class="lyer-inspector-actions"><a href="' + plan.orderUrl + '" class="lyer-launch-order">Configure and deploy <b>→</b></a><span>The next step opens the official configuration and checkout page</span></div>';
    }

    if (!sourceProducts.length) {
      inspector.innerHTML = '<div class="lyer-empty-node"><span>NO DEPLOYABLE UNITS</span><h2>这个node暂时No deployable resources are available.</h2><p>Back to global nodesSelect其他区域，或稍后再来View库存。</p><a href="' + backUrl + '">Back to global nodes →</a></div>';
      return;
    }
    sourceProducts.forEach(function (plan, index) {
      var button = document.createElement('button');
      button.type = 'button';
      button.innerHTML = '<span>' + String(index + 1).padStart(2, '0') + '</span><div><b>' + plan.name + '</b><small>' + plan.price + '</small></div><i>↗</i>';
      button.addEventListener('click', function () { selectPlan(plan, button); });
      nav.appendChild(button);
      if (index === 0) selectPlan(plan, button);
    });
  }

  function mountGlobe(root, mode) {
    if (!root) return;
    import(rootPath + '/js/lyerhost-globe.js?v=20261017f')
      .then(function (module) { return module.mountGlobe(root, { mode: mode || root.dataset.mode || 'hero' }); })
      .catch(function () {
        root.classList.add('has-failed');
        var loading = root.querySelector('.lyer-globe-loading');
        if (loading) loading.innerHTML = '<span>The 3D map is unavailable. Use the node list to continue browsing.</span>';
      });
  }

  function mountExplorer(content) {
    document.body.classList.add('lyer-explorer-mode');
    content.classList.add('lyer-route-content');
    var section = document.createElement('section');
    section.className = 'lyer-explore-shell';
    section.innerHTML = '<div class="lyer-atlas-index"><span>01 / ORBIT</span><span>02 / SELECT</span><span>03 / DEPLOY</span></div><div class="lyer-explore-heading"><div><span>GLOBAL COMPUTE ATLAS</span><h1>先Choose a location,<br>then choose your compute.</h1></div><p>每个光点代表一组可Deployservers。旋转地球，Selectnode，并从坐标直接进入该区域的 products舱。</p></div>' + globeMarkup('store');
    content.insertBefore(section, content.firstChild);
    mountGlobe(section.querySelector('[data-lyer-globe]'), 'store');
  }

  function mountConfigurator() {
    var cart = document.querySelector('#order-standard_cart');
    var form = document.querySelector('#frmConfigureProduct');
    if (!cart || !form || form.dataset.aetherMounted) return;
    form.dataset.aetherMounted = 'true';
    document.body.classList.add('lyer-configurator-mode');

    var productInfo = form.querySelector('.product-info');
    var productNameNode = productInfo && productInfo.querySelector('.product-title');
    var productName = productNameNode ? productNameNode.textContent.trim() : 'Compute Resource';
    var groupNode = form.querySelector('#producttotal .product-group');
    var groupName = groupNode ? groupNode.textContent.trim() : 'LyerHost Cloud';
    var categoryLinks = Array.prototype.slice.call(document.querySelectorAll('#order-standard_cart a[href*="/store/"]'));
    var backLink = categoryLinks.find(function (link) {
      var label = link.textContent.replace(/\s+/g, ' ').trim().toLowerCase();
      return groupName && (label.indexOf(groupName.toLowerCase()) !== -1 || groupName.toLowerCase().indexOf(label) !== -1);
    }) || categoryLinks[0];

    var content = form.parentElement;
    var originalHeading = content && content.querySelector(':scope > h1');
    if (originalHeading) originalHeading.classList.add('lyer-legacy-heading');

    var header = document.createElement('section');
    header.className = 'lyer-composer-header';
    header.innerHTML = '<div class="lyer-composer-nav"><a href="' + (backLink ? backLink.href + (backLink.href.indexOf('?') === -1 ? '?' : '&') + 'aetherNode=return&phase=products' : '/cart.php') + '">← Back products舱</a><span>DEPLOYMENT COMPOSER / 01</span></div>' +
      '<div class="lyer-composer-title"><div><small>' + groupName + ' / SELECTED RESOURCE</small><h1>Deploy<br><em>' + productName + '</em></h1></div><p>把规格、镜像与凭据组合成一次Deploy。页面中的价格和库存仍由 WHMCS Live计算，提交方式保持不变。</p></div>' +
      '<div class="lyer-composer-steps" aria-label="Deploy步骤"><span class="is-active"><b>01</b>Resource specs</span><span><b>02</b>System image</span><span><b>03</b>Access credentials</span><span><b>04</b>Confirm deployment</span></div>';
    content.insertBefore(header, form);

    form.classList.add('lyer-composer-form');
    var body = form.querySelector('.secondary-cart-body');
    var sidebar = form.querySelector('.secondary-cart-sidebar');
    if (body) body.classList.add('lyer-composer-fields');
    if (sidebar) sidebar.classList.add('lyer-composer-manifest');
    if (productInfo) productInfo.setAttribute('data-label', 'RESOURCE BLUEPRINT');

    Array.prototype.forEach.call(form.querySelectorAll('.field-container .form-group'), function (group, index) {
      group.dataset.step = String(index + 1).padStart(2, '0');
      var label = group.querySelector('label');
      if (label) group.dataset.field = label.textContent.replace('*', '').trim();
    });

    var summary = form.querySelector('#orderSummary');
    if (summary) {
      var manifestLabel = document.createElement('div');
      manifestLabel.className = 'lyer-manifest-label';
      manifestLabel.innerHTML = '<span>DEPLOYMENT MANIFEST</span><i>Live</i>';
      summary.insertBefore(manifestLabel, summary.firstChild);
    }

    var submit = form.querySelector('#btnCompleteProductConfig');
    if (submit) {
      submit.innerHTML = '<span>Confirm configuration and continue</span><i aria-hidden="true">→</i>';
      submit.addEventListener('click', function () {
        submit.classList.add('is-processing');
        window.setTimeout(function () { submit.classList.remove('is-processing'); }, 1800);
      });
    }
  }

  var isConfigurator = /\/cart\.php$/.test(location.pathname) && params.get('a') === 'confproduct';
  if (isConfigurator) {
    mountConfigurator();
    return;
  }

  var route = storeRoute();
  var isStore = /\/store\//.test(location.pathname) || /\/store\//.test(params.get('rp') || '');
  if (isStore) {
    var content = categoryContent();
    if (content) {
      if (params.has('aetherNode') || params.get('phase') === 'products') mountProductCockpit(content, route);
      else mountExplorer(content);
    }
  } else {
    mountGlobe(document.querySelector('[data-lyer-globe]'), 'hero');
  }
})();
