{include file="$template/includes/flashmessage.tpl"}

<div class="ac-console">
    <div class="ac-overview">
        <div class="ac-overview-head">
            <div class="ac-overview-greet">
                <h1 class="ac-title">My services</h1>
                <p class="ac-sub">Manageall your servers and products.</p>
            </div>
            <div class="ac-overview-actions">
                <a href="{$WEB_ROOT}/productcenter.php" class="ac-btn ac-btn-primary"><i class="fas fa-plus"></i> Deploy a new server</a>
            </div>
        </div>
    </div>

    <section class="ac-workbench ac-workbench-full">
        <div class="ac-list-col ac-list-col-full">
            <div class="ac-panel ac-list-panel">
                <div class="ac-toolbar">
                    <div class="ac-search">
                        <i class="fas fa-search"></i>
                        <input type="search" id="ac-search" placeholder="Search products / hostnames / regions" aria-label="Search servers">
                    </div>
                    <select id="ac-status-filter" class="ac-select" aria-label="Filter by status">
                        <option value="all" selected>All statuses</option>
                        <option value="current">Running + attention needed</option>
                        <option value="active">Running</option>
                        <option value="attention">Attention needed</option>
                        <option value="history">Cancelled / terminated</option>
                    </select>
                </div>

                <div class="ac-chips" id="ac-chips">
                    <button type="button" class="ac-chip is-active" data-country="all">All <span class="ac-chip-count">{$aetherServices|count}</span></button>
                    {foreach $aetherGlobeCountries as $gc}
                    <button type="button" class="ac-chip" data-country="{$gc.id}">{$gc.name} <span class="ac-chip-count">{$gc.nodeCount}</span></button>
                    {/foreach}
                </div>

                <div class="ac-servers" id="ac-servers">
                    {foreach $aetherServices as $srv}
                    <div class="ac-server" data-country="{$srv.country_code}" data-status="{$srv.status_group}" data-search="{$srv.product_name|lower|escape:'html'} {$srv.domain|lower|escape:'html'} {$srv.country_name|lower|escape:'html'}">
                        <span class="ac-server-dot ac-server-dot-{$srv.status_group}"></span>
                        <div class="ac-server-main">
                            <span class="ac-server-name">{$srv.product_name}</span>
                            {if $srv.domain}<span class="ac-server-host">{$srv.domain}</span>{/if}
                            <span class="ac-server-tags">
                                {if $srv.country_name}<span class="ac-tag ac-tag-country">{$srv.country_name}</span>{/if}
                                <span class="ac-tag ac-tag-{$srv.status_group}">{$srv.status_text}</span>
                            </span>
                        </div>
                        <div class="ac-server-meta">
                            {if $srv.nextduedate}<span class="ac-server-due">Expires {$srv.nextduedate}</span>{/if}
                            {if $srv.amount && $srv.amount != '0.00'}<span class="ac-server-amount">{$srv.amount}</span>{/if}
                        </div>
                        <a class="ac-btn ac-btn-primary ac-server-cta" href="clientarea.php?action=productdetails&amp;id={$srv.id}">Manage</a>
                    </div>
                    {foreachelse}
                    <div class="ac-empty">
                        <i class="fas fa-server"></i>
                        <p>No services yet</p>
                        <a href="{$WEB_ROOT}/productcenter.php" class="ac-btn ac-btn-primary">Browse products</a>
                    </div>
                    {/foreach}
                </div>

                <div class="ac-servers-empty" id="ac-servers-empty" style="display:none">
                    <i class="fas fa-filter"></i>
                    <p>No servers match your filters</p>
                </div>

                <div class="ac-loadmore" id="ac-loadmore" style="display:none">
                    <button type="button" class="ac-btn ac-btn-ghost" id="ac-loadmore-btn">Load more</button>
                </div>
            </div>
        </div>
    </section>
</div>

<script src="{$WEB_ROOT}/templates/{$template}/js/clientarea.js?v=20261018"></script>
