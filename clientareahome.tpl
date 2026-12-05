{include file="$template/includes/flashmessage.tpl"}
{foreach $addons_html as $addon_html}<div>{$addon_html}</div>{/foreach}

<div class="ac-console">

    <!-- ============ Account overview ============ -->
    <section class="ac-overview">
        <div class="ac-overview-head">
            <div class="ac-overview-greet">
                <h1 class="ac-title">Hello, {$client.firstname}</h1>
                <p class="ac-sub">Welcome back to the LyerHost dashboard{if $client.email} · {$client.email}{/if}</p>
            </div>
            <div class="ac-overview-actions">
                <a href="{$WEB_ROOT}/productcenter.php" class="ac-btn ac-btn-primary"><i class="fas fa-plus"></i> Deploy a new server</a>
                <a href="https://t.me/lyerhost2026" target="_blank" rel="noopener" class="ac-btn ac-btn-primary ac-btn-telegram"><i class="fab fa-telegram-plane"></i> Telegram Group</a>
                <a href="{$WEB_ROOT}/submitticket.php" class="ac-btn ac-btn-ghost"><i class="fas fa-life-ring"></i> Submit a ticket</a>
            </div>
        </div>
        <div class="ac-stats">
            <a href="clientarea.php?action=services" class="ac-stat">
                <i class="fas fa-server ac-stat-icon"></i>
                <span class="ac-stat-num">{$aetherRunningCount}</span>
                <span class="ac-stat-label">Running servers</span>
            </a>
            <a href="clientarea.php?action=invoices" class="ac-stat">
                <i class="fas fa-file-invoice-dollar ac-stat-icon"></i>
                <span class="ac-stat-num">{$aetherUnpaidCount}</span>
                <span class="ac-stat-label">Unpaid invoices</span>
                <span class="ac-stat-sub">{$aetherUnpaidTotalDisplay}</span>
            </a>
            <a href="supporttickets.php" class="ac-stat">
                <i class="fas fa-life-ring ac-stat-icon"></i>
                <span class="ac-stat-num">{$aetherOpenTickets}</span>
                <span class="ac-stat-label">Open tickets</span>
            </a>
        </div>
    </section>

    <!-- ============ Cloud workbench ============ -->
    <section class="ac-workbench">
        <div class="ac-globe-col">
            <div class="ac-panel ac-globe-panel" id="ac-globe-panel">
                <div class="ac-panel-head">
                    <h2 class="ac-panel-title"><i class="fas fa-map-marked-alt"></i> My server regions</h2>
                    <span class="ac-panel-hint">Click a marker to filter by region</span>
                </div>
                <div id="ac-globe" class="ac-globe" role="img" aria-label="My server locations"></div>
                <div id="ac-webgl-notice" class="ac-webgl-notice" role="status" style="display:none">
                    WebGL is not supported in this browser. Switched to the region list.
                </div>
            </div>
        </div>

        <div class="ac-region-col">
            <div class="ac-panel ac-region-panel">
                <div class="ac-panel-head">
                    <h2 class="ac-panel-title"><i class="fas fa-chart-pie"></i> Regions</h2>
                    <span class="ac-panel-hint">Click a region to filter servers below</span>
                </div>
                <div class="ac-region-list" id="ac-region-list">
                    <button type="button" class="ac-region is-active" data-country="all">
                        <span class="ac-region-name">All regions</span>
                        <span class="ac-region-count">{$aetherServices|count}  servers</span>
                    </button>
                    {foreach $aetherGlobeCountries as $gc}
                    <button type="button" class="ac-region" data-country="{$gc.id}">
                        <span class="ac-region-name">{$gc.name}</span>
                        <span class="ac-region-count">{$gc.nodeCount}  servers</span>
                        <span class="ac-region-bar"><i style="width:{$gc.percent}%"></i></span>
                    </button>
                    {/foreach}
                </div>
            </div>
        </div>
    </section>

    <!-- ============ Server list ============ -->
    <section class="ac-servers-section">
        <div class="ac-panel">
            <div class="ac-panel-head">
                <h2 class="ac-panel-title"><i class="fas fa-cubes"></i> My servers</h2>
                <a href="clientarea.php?action=services" class="ac-link">All services <i class="fas fa-arrow-right"></i></a>
            </div>

            <div class="ac-toolbar">
                <div class="ac-search">
                    <i class="fas fa-search"></i>
                    <input type="search" id="ac-search" placeholder="Search products / hostnames / regions" aria-label="Search servers">
                </div>
                <select id="ac-status-filter" class="ac-select" aria-label="Filter by status">
                    <option value="current" selected>Running + attention needed</option>
                    <option value="all">All statuses</option>
                    <option value="active">Running</option>
                    <option value="attention">Attention needed</option>
                    <option value="history">Cancelled / terminated</option>
                </select>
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
                        </div>
                        <a class="ac-btn ac-btn-primary ac-server-cta" href="clientarea.php?action=productdetails&amp;id={$srv.id}">Manage</a>
                    </div>
                    {foreachelse}
                    <div class="ac-empty">
                        <i class="fas fa-server"></i>
                        <p>No servers yet</p>
                        <a href="{$WEB_ROOT}/productcenter.php" class="ac-btn ac-btn-primary">Deploy your first server</a>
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
    </section>

    <!-- ============ Bills & tickets ============ -->
    <section class="ac-bottom">
        <div class="ac-panel ac-invoices-panel">
            <div class="ac-panel-head">
                <h2 class="ac-panel-title"><i class="fas fa-file-invoice"></i> Recent invoices</h2>
                <a href="clientarea.php?action=invoices" class="ac-link">All invoices <i class="fas fa-arrow-right"></i></a>
            </div>
            {if $aetherInvoices}
            <div class="ac-invoice-list">
                {foreach $aetherInvoices as $inv}
                <a href="{$inv.url}" class="ac-invoice">
                    <div class="ac-invoice-main">
                        <span class="ac-invoice-num">Invoice #{$inv.id}</span>
                        {if $inv.duedate}<span class="ac-invoice-due">Expires {$inv.duedate}</span>{/if}
                    </div>
                    <div class="ac-invoice-right">
                        <span class="ac-invoice-total">{$inv.total_display}</span>
                        <span class="ac-tag ac-tag-inv-{$inv.status_class}">{$inv.status_text}</span>
                    </div>
                </a>
                {/foreach}
            </div>
            {else}
            <div class="ac-panel-empty">No invoices yet</div>
            {/if}
        </div>

        <div class="ac-panel ac-tickets-panel">
            <div class="ac-panel-head">
                <h2 class="ac-panel-title"><i class="fas fa-life-ring"></i> Recent tickets</h2>
                <a href="supporttickets.php" class="ac-link">All tickets <i class="fas fa-arrow-right"></i></a>
            </div>
            {if $aetherTickets}
            <div class="ac-ticket-list">
                {foreach $aetherTickets as $tk}
                <a href="{$tk.url}" class="ac-ticket">
                    <div class="ac-ticket-main">
                        <span class="ac-ticket-title">#{$tk.tid} {$tk.title}</span>
                        {if $tk.lastreply}<span class="ac-ticket-time">{$tk.lastreply}</span>{/if}
                    </div>
                    <span class="ac-tag ac-tag-tk-{$tk.status_class}">{$tk.status_text}</span>
                </a>
                {/foreach}
            </div>
            {else}
            <div class="ac-panel-empty">No tickets yet</div>
            {/if}
        </div>
    </section>
</div>

<script type="application/json" id="lyer-client-globe-data">{$aetherGlobeJson nofilter}</script>
<script src="{$WEB_ROOT}/templates/{$template}/js/three.min.js?v=20261018"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/globe-geo.js?v=20261018"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/globe-20261107c.js"></script>
<script src="{$WEB_ROOT}/templates/{$template}/js/clientarea.js?v=20261018"></script>
