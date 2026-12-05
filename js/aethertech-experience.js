(function () {
  'use strict';
  var rootPath = '/templates/aethertech-cloud';
  var params = new URLSearchParams(location.search);

  function globeMarkup(mode) {
    return '<div class="aether-globe-stage" data-aether-globe data-mode="' + mode + '">' +
      '<canvas aria-label="可拖动、缩放并选择节点的交互式全球网络地图"></canvas>' +
      '<div class="aether-globe-loading"><i></i><span>正在构建全球网络</span></div>' +
      '<div class="aether-node-panel" data-globe-panel></div>' +
      '<div class="aether-region-list" data-globe-fallback aria-label="节点列表"></div>' +
      '<div class="aether-globe-hint">拖动旋转 · 滚轮缩放 · 点击节点</div>' +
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
    var available = headingText.find(function (part) { return /available|stock|库存/i.test(part); }) || '库存由 WHMCS 实时返回';
    var name = headingText.find(function (part) { return !/available|stock|库存/i.test(part); });
    if (!name && heading) name = heading.textContent.replace(/\d*\s*available.*$/i, '').trim();
    name = name || ('Compute ' + (index + 1));
    return {
      id: node.id || ('plan-' + index),
      name: name,
      available: available,
      description: descriptionNode ? descriptionNode.textContent.replace(/\s+/g, ' ').trim() : '',
      price: priceNode ? priceNode.textContent.replace(/\s+/g, ' ').trim() : '价格以结算页为准',
      features: Array.prototype.map.call(node.querySelectorAll('li'), function (item) { return item.textContent.replace(/\s+/g, ' ').trim(); }).filter(Boolean),
      orderUrl: order ? order.href : '#'
    };
  }

  function mountProductCockpit(content, route) {
    document.body.classList.add('aether-product-mode');
    content.classList.add('aether-route-content');
    var sourceProducts = productNodes().map(productData);
    var titleNode = content.querySelector('h1');
    var categoryLink = Array.prototype.find.call(document.querySelectorAll('#order-standard_cart a[href*="/store/"]'), function (link) { return link.href.indexOf('/store/' + route) !== -1; });
    var locationName = categoryLink ? categoryLink.textContent.trim() : (titleNode ? titleNode.textContent.trim() : route.toUpperCase());
    var backParams = new URLSearchParams(location.search);
    backParams.delete('aetherNode');
    backParams.delete('phase');
    var backUrl = location.pathname + '?' + backParams.toString();
    var cockpit = document.createElement('section');
    cockpit.className = 'aether-product-cockpit';
    cockpit.innerHTML = '<header class="aether-cockpit-header"><a class="aether-back-atlas" href="' + backUrl + '">← 返回全球节点</a><div class="aether-cockpit-heading"><div><span>NODE / ' + route.toUpperCase() + '</span><h1>' + locationName + '</h1></div><p>选择一个资源规格，右侧将展开完整配置。所有购买操作继续进入 WHMCS 安全结算流程。</p></div></header>' +
      '<div class="aether-cockpit-status"><span><i></i> NODE REACHABLE <small>演示状态</small></span><span>PRODUCT CATALOG / LIVE</span><span>AETHERTECH COMPUTE FABRIC</span></div>' +
      '<div class="aether-resource-console"><nav class="aether-plan-index" aria-label="资源规格"></nav><article class="aether-plan-inspector" aria-live="polite"></article></div>' +
      '<footer class="aether-cockpit-footer"><span>价格、库存与订单状态以 WHMCS 返回结果为准</span><a href="/cart.php?a=view">查看购物车 →</a></footer>';
    content.insertBefore(cockpit, content.firstChild);
    var nav = cockpit.querySelector('.aether-plan-index');
    var inspector = cockpit.querySelector('.aether-plan-inspector');

    function selectPlan(plan, button) {
      nav.querySelectorAll('button').forEach(function (item) { item.classList.toggle('is-active', item === button); });
      inspector.classList.remove('is-entering');
      void inspector.offsetWidth;
      inspector.classList.add('is-entering');
      inspector.innerHTML = '<div class="aether-inspector-code">' + plan.id.toUpperCase() + '</div><div class="aether-inspector-title"><div><small>SELECTED RESOURCE</small><h2>' + plan.name + '</h2><p>' + plan.description + '</p></div><div class="aether-inspector-price">' + plan.price + '<small>' + plan.available + '</small></div></div>' +
        '<div class="aether-spec-field">' + (plan.features.length ? plan.features.map(function (feature, featureIndex) { return '<div><span>' + String(featureIndex + 1).padStart(2, '0') + '</span><p>' + feature + '</p></div>'; }).join('') : '<div><span>--</span><p>该产品暂无结构化规格，请进入结算页查看。</p></div>') + '</div>' +
        '<div class="aether-inspector-actions"><a href="' + plan.orderUrl + '" class="aether-launch-order">配置并部署 <b>→</b></a><span>下一步将进入正式配置与结算页面</span></div>';
    }

    if (!sourceProducts.length) {
      inspector.innerHTML = '<div class="aether-empty-node"><span>NO DEPLOYABLE UNITS</span><h2>这个节点暂时没有可部署资源。</h2><p>返回全球节点选择其他区域，或稍后再来查看库存。</p><a href="' + backUrl + '">返回全球节点 →</a></div>';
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
    import(rootPath + '/js/aethertech-globe.js?v=20261017f')
      .then(function (module) { return module.mountGlobe(root, { mode: mode || root.dataset.mode || 'hero' }); })
      .catch(function () {
        root.classList.add('has-failed');
        var loading = root.querySelector('.aether-globe-loading');
        if (loading) loading.innerHTML = '<span>三维地图暂不可用，请使用节点列表继续浏览。</span>';
      });
  }

  function mountExplorer(content) {
    document.body.classList.add('aether-explorer-mode');
    content.classList.add('aether-route-content');
    var section = document.createElement('section');
    section.className = 'aether-explore-shell';
    section.innerHTML = '<div class="aether-atlas-index"><span>01 / ORBIT</span><span>02 / SELECT</span><span>03 / DEPLOY</span></div><div class="aether-explore-heading"><div><span>GLOBAL COMPUTE ATLAS</span><h1>先选择坐标，<br>再选择算力。</h1></div><p>每个光点代表一组可部署资源。旋转地球，选择节点，并从坐标直接进入该区域的产品舱。</p></div>' + globeMarkup('store');
    content.insertBefore(section, content.firstChild);
    mountGlobe(section.querySelector('[data-aether-globe]'), 'store');
  }

  function mountConfigurator() {
    var cart = document.querySelector('#order-standard_cart');
    var form = document.querySelector('#frmConfigureProduct');
    if (!cart || !form || form.dataset.aetherMounted) return;
    form.dataset.aetherMounted = 'true';
    document.body.classList.add('aether-configurator-mode');

    var productInfo = form.querySelector('.product-info');
    var productNameNode = productInfo && productInfo.querySelector('.product-title');
    var productName = productNameNode ? productNameNode.textContent.trim() : 'Compute Resource';
    var groupNode = form.querySelector('#producttotal .product-group');
    var groupName = groupNode ? groupNode.textContent.trim() : 'AetherTech Cloud';
    var categoryLinks = Array.prototype.slice.call(document.querySelectorAll('#order-standard_cart a[href*="/store/"]'));
    var backLink = categoryLinks.find(function (link) {
      var label = link.textContent.replace(/\s+/g, ' ').trim().toLowerCase();
      return groupName && (label.indexOf(groupName.toLowerCase()) !== -1 || groupName.toLowerCase().indexOf(label) !== -1);
    }) || categoryLinks[0];

    var content = form.parentElement;
    var originalHeading = content && content.querySelector(':scope > h1');
    if (originalHeading) originalHeading.classList.add('aether-legacy-heading');

    var header = document.createElement('section');
    header.className = 'aether-composer-header';
    header.innerHTML = '<div class="aether-composer-nav"><a href="' + (backLink ? backLink.href + (backLink.href.indexOf('?') === -1 ? '?' : '&') + 'aetherNode=return&phase=products' : '/cart.php') + '">← 返回产品舱</a><span>DEPLOYMENT COMPOSER / 01</span></div>' +
      '<div class="aether-composer-title"><div><small>' + groupName + ' / SELECTED RESOURCE</small><h1>部署<br><em>' + productName + '</em></h1></div><p>把规格、镜像与凭据组合成一次部署。页面中的价格和库存仍由 WHMCS 实时计算，提交方式保持不变。</p></div>' +
      '<div class="aether-composer-steps" aria-label="部署步骤"><span class="is-active"><b>01</b>资源规格</span><span><b>02</b>系统镜像</span><span><b>03</b>访问凭据</span><span><b>04</b>确认部署</span></div>';
    content.insertBefore(header, form);

    form.classList.add('aether-composer-form');
    var body = form.querySelector('.secondary-cart-body');
    var sidebar = form.querySelector('.secondary-cart-sidebar');
    if (body) body.classList.add('aether-composer-fields');
    if (sidebar) sidebar.classList.add('aether-composer-manifest');
    if (productInfo) productInfo.setAttribute('data-label', 'RESOURCE BLUEPRINT');

    Array.prototype.forEach.call(form.querySelectorAll('.field-container .form-group'), function (group, index) {
      group.dataset.step = String(index + 1).padStart(2, '0');
      var label = group.querySelector('label');
      if (label) group.dataset.field = label.textContent.replace('*', '').trim();
    });

    var summary = form.querySelector('#orderSummary');
    if (summary) {
      var manifestLabel = document.createElement('div');
      manifestLabel.className = 'aether-manifest-label';
      manifestLabel.innerHTML = '<span>DEPLOYMENT MANIFEST</span><i>实时</i>';
      summary.insertBefore(manifestLabel, summary.firstChild);
    }

    var submit = form.querySelector('#btnCompleteProductConfig');
    if (submit) {
      submit.innerHTML = '<span>确认配置并继续</span><i aria-hidden="true">→</i>';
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
    mountGlobe(document.querySelector('[data-aether-globe]'), 'hero');
  }
})();
