<!doctype html>
<html lang="en">
<head>
    <meta charset="{$charset}" />
    <meta name="viewport" content="width=device-width, initial-scale=1, shrink-to-fit=no">
    <title>{if $kbarticle.title}{$kbarticle.title} - {/if}{$pagetitle} - {$companyname}</title>
    <link rel="icon" href="{$WEB_ROOT}/templates/{$template}/img/favicon.ico">
    {include file="$template/includes/head.tpl"}
    <link href="{$WEB_ROOT}/templates/{$template}/css/custom-20261107.css" rel="stylesheet">
    <link href="{$WEB_ROOT}/templates/{$template}/css/cart-config-glass.css?v=20261019-13" rel="stylesheet">
    <link href="{$WEB_ROOT}/templates/{$template}/css/lyer-tweaks-20261116a.css" rel="stylesheet">
    {$headoutput}
</head>
<body class="primary-bg-color{if $templatefile == 'submitticket' || $templatefile == 'submitticket-submit' || $templatefile == 'viewticket' || $templatefile == 'supporttickets'} lyer-ticket-flow{/if}" data-phone-cc-input="{$phoneNumberInputStyle}">
    <script>
    (function () {
        if (/\/(?:supporttickets|submitticket|viewticket)\.php$/i.test(window.location.pathname)) {
            document.body.classList.add('lyer-ticket-flow');
        }
    }());
    </script>
    {if $captcha}{$captcha->getMarkup()}{/if}
    {$headeroutput}

    <header id="header" class="pc-header{if $templatefile == 'homepage'} pc-header-home{/if}">
            <a class="pc-brand" href="{$WEB_ROOT}/index.php">
                {if $assetLogoPath}
                    <img src="{$assetLogoPath}" alt="{$companyname}" class="pc-brand-logo">
                {else}
                    <img src="{$WEB_ROOT}/templates/{$template}/img/lyerhost-icon.png" alt="" width="45" height="28" style="height:28px;width:auto;margin-right:9px;vertical-align:middle;display:inline-block">{$companyname}
                {/if}
            </a>

            <nav aria-label="Primary" class="pc-nav">
                <a href="{$WEB_ROOT}/productcenter.php">Product Center</a>
                <a href="https://status.lyerhost.kaze.pp.ua/" target="_blank" rel="noopener">Server status</a>
                <a href="{$WEB_ROOT}/announcements.php">Announcements</a>
                {if $loggedin}<a href="{$WEB_ROOT}/clientarea.php">Workspace</a>{/if}
            </nav>

            <div class="pc-header-tools">
                {if $loggedin}
                    <div class="pc-notify">
                        <button type="button" class="pc-icon-btn" data-toggle="popover" id="accountNotifications" data-placement="bottom" aria-label="{lang key='notifications'}">
                            <i class="far fa-bell"></i>
                            {if count($clientAlerts) > 0}<span class="pc-badge">{count($clientAlerts)}</span>{/if}
                        </button>
                        <div id="accountNotificationsContent" class="w-hidden">
                            <ul class="client-alerts">
                                {foreach $clientAlerts as $alert}
                                    <li>
                                        <a href="{$alert->getLink()}">
                                            <i class="fas fa-fw fa-{if $alert->getSeverity() == 'danger'}exclamation-circle{elseif $alert->getSeverity() == 'warning'}exclamation-triangle{elseif $alert->getSeverity() == 'info'}info-circle{else}check-circle{/if}"></i>
                                            <div class="message">{$alert->getMessage()}</div>
                                        </a>
                                    </li>
                                {foreachelse}
                                    <li class="none">{lang key='notificationsnone'}</li>
                                {/foreach}
                            </ul>
                        </div>
                    </div>
                    <div class="pc-account">
                        <a class="pc-account-name" href="{$WEB_ROOT}/clientarea.php?action=details">
                            <i class="far fa-user-circle"></i>
                            {if $client.companyname}{$client.companyname}{else}{$client.fullName}{/if}
                        </a>
                        <a class="pc-cart" href="{$WEB_ROOT}/cart.php?a=view" aria-label="{lang key='carttitle'}">
                            <i class="far fa-shopping-cart"></i>
                            <span id="cartItemCount">{$cartitemcount}</span>
                        </a>
                        <a class="pc-btn pc-btn-ghost" href="{$WEB_ROOT}/logout.php">{lang key='logout'}</a>
                    </div>
                {else}
                    <a class="pc-cart" href="{$WEB_ROOT}/cart.php?a=view" aria-label="{lang key='carttitle'}">
                        <i class="far fa-shopping-cart"></i>
                        <span id="cartItemCount">{$cartitemcount}</span>
                    </a>
                    <a class="pc-btn pc-btn-primary" href="{$WEB_ROOT}/clientarea.php">{lang key='loginbutton'}</a>
                {/if}
            </div>
    </header>

    {include file="$template/includes/network-issues-notifications.tpl"}

    {if $templatefile != 'homepage' && $templatefile != 'productcenter'}
    <nav class="master-breadcrumb" aria-label="breadcrumb">
        <div class="container">
            {include file="$template/includes/breadcrumb.tpl"}
        </div>
    </nav>
    {/if}

    {include file="$template/includes/validateuser.tpl"}
    {include file="$template/includes/verifyemail.tpl"}

    <section id="main-body">
        <div class="{if $templatefile != 'productcenter' && $templatefile != 'clientareahome' && $templatefile != 'clientareaproducts' && !$skipMainBodyContainer}container{/if}">
            <div class="row">

            {if $templatefile == 'clientareaproductdetails' && ($primarySidebar->hasChildren() || $secondarySidebar->hasChildren())}
                <div class="col-lg-4 col-xl-3">
                    <div class="sidebar">
                        {include file="$template/includes/sidebar.tpl" sidebar=$primarySidebar}
                    </div>
                    {if !$inShoppingCart && $secondarySidebar->hasChildren()}
                        <div class="d-none d-lg-block sidebar">
                            {include file="$template/includes/sidebar.tpl" sidebar=$secondarySidebar}
                        </div>
                    {/if}
                </div>
            {/if}
            <div class="{if $templatefile == 'clientareaproductdetails' && ($primarySidebar->hasChildren() || $secondarySidebar->hasChildren())}col-lg-8 col-xl-9{else}col-12{/if} primary-content">
<script src="/templates/aethertech-cloud/js/lyer-atmosphere.js?v=20261019-1" defer></script>
