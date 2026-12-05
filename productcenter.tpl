<div class="pc-pagehead">
    <h1>Product Center</h1>
    <p>Select a country → product group → product, then view full details.</p>
</div>

{if $aetherError}
    <div class="pc-error">{$aetherError}</div>
{else}
<div class="pc-stage">
    <div class="pc-globe-col">
        <div class="pc-globe-panel">
            <div id="pc-globe" class="pc-globe" role="img" aria-label="Global node map"></div>
            <div id="pc-webgl-notice" class="pc-webgl-notice" role="status">
                WebGL is not supported in this browser. Switched to list mode.
            </div>
            <div class="pc-globe-legend"><span class="dot"></span>Available regions · click a marker to choose a country</div>
        </div>
    </div>

    <div class="pc-panel-col">
        <div class="pc-toolbar">
            <input id="pc-filter" type="search" placeholder="Search products /  product groups / country" aria-label="Search" />
        </div>
        <div id="pc-panel" class="pc-panel">
            {if $aetherUnclassified}
            <div class="pc-pending" role="alert">
                Unclassified country product groups ({count($aetherUnclassified)} items)：
                {foreach $aetherUnclassified as $ug}{$ug.name} (#{$ug.id}){if !$ug@last}、{/if}{/foreach}
                — Add a country code to the product group name (for example HK / JP / SG / US / FR / DE).
            </div>
            {/if}

            {foreach $aetherCountries as $country}
            <section class="pc-country" data-code="{$country.code}" data-name="{$country.name}">
                <button type="button" class="pc-country-toggle" aria-expanded="false">
                    <span class="pc-country-name">{$country.name}</span>
                    <span class="pc-country-count">{count($country.groups)}  product groups</span>
                    <span class="pc-chevron"></span>
                </button>
                <div class="pc-country-detail">
                    {foreach $country.groups as $group}
                    <div class="pc-group" data-name="{$group.name}">
                        <button type="button" class="pc-group-toggle" aria-expanded="false">
                            <span class="pc-group-name">{$group.name}</span>
                            <span class="pc-group-count">{count($group.products)}  products</span>
                            <span class="pc-chevron"></span>
                        </button>
                        <div class="pc-group-detail">
                            {foreach $group.products as $p}
                            <div class="pc-product" data-name="{$p.name}">
                                <button type="button" class="pc-product-toggle" aria-expanded="false">
                                    <span class="pc-product-name">{$p.name}</span>
                                    {if $p.price}
                                        <span class="pc-product-price">{$p.price}/{$p.priceUnit}</span>
                                    {/if}
                                    {if $p.outOfStock}
                                        <span class="pc-product-stock is-out">Out of stock</span>
                                    {else}
                                        <span class="pc-product-stock">{if $p.stockLeft !== null}{$p.stockLeft} left{else}In stock{/if}</span>
                                    {/if}
                                    <span class="pc-chevron"></span>
                                </button>
                                <div class="pc-product-detail">
                                    {if $p.specRows}
                                    <div class="pc-spec">
                                        {foreach $p.specRows as $sr}<span><b>{$sr.label}:</b> {$sr.value}</span>{/foreach}
                                    </div>
                                    {/if}
                                    {if $p.tagline}<p class="pc-tagline">{$p.tagline}</p>{/if}
                                    <div class="pc-desc">{$p.description}</div>
                                    {if $p.pid}
                                    <a class="pc-btn pc-btn-primary pc-product-cta" href="{$WEB_ROOT}/cart.php?a=add&pid={$p.pid}">Deploy</a>
                                    {else}
                                    <span class="pc-badge-out">Ordering unavailable</span>
                                    {/if}
                                </div>
                            </div>
                            {/foreach}
                            {if $group.notes}
                            <div class="pc-notes">
                                <button type="button" class="pc-notes-toggle" aria-expanded="false">
                                    <i class="fas fa-info-circle"></i> Region notes
                                    <span class="pc-chevron"></span>
                                </button>
                                <div class="pc-notes-body">{$group.notes nofilter}</div>
                            </div>
                            {/if}
                        </div>
                    </div>
                    {/foreach}
                </div>
            </section>
            {foreachelse}
            <div class="pc-empty">
                <i class="far fa-globe"></i>
                <h2>No  products</h2>
                <p>Create product groups in the WHMCS admin area with country codes in their names, such as HK, JP, or SG. Products will appear here automatically.</p>
            </div>
            {/foreach}
        </div>
    </div>
</div>

<script type="application/json" id="lyer-globe-data">{$aetherGlobeJson nofilter}</script>
<script src="{$WEB_ROOT}/templates/{$template}/js/three.min.js?v=20261019-1"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/globe-geo.js?v=20261019-1"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/globe-20261107c.js"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/productcenter.js?v=20261019-2"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/productcenter-init.js?v=20261019-1"></script>
{/if}

{literal}<script>(function(){var c=document.querySelectorAll('.pc-panel .pc-country:not(.is-hidden)');if(c.length!==1)return;var k=c[0];k.classList.add('is-open');var b=k.querySelector('.pc-country-toggle');if(b)b.setAttribute('aria-expanded','true');var g=k.querySelectorAll('.pc-group');if(g.length===1)g[0].classList.add('is-open');})();</script>{/literal}
