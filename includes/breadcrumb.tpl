{capture assign=lyerCaLabel}{lang key='clientareatitle'}{/capture}
{function name=lyerCaGroups nav=null}
    {if $nav}
    {foreach $nav as $top}
        {if $top->hasChildren()}
            <div class="lyer-ca-col">
                <div class="lyer-ca-h">{if $top->hasIcon()}<i class="{$top->getIcon()}"></i> {/if}{$top->getLabel()}</div>
                {foreach $top->getChildren() as $c}
                    {if !($c->getClass() && in_array($c->getClass(), ['dropdown-divider', 'nav-divider']))}
                        <a href="{$c->getUri()}"{if $c->getAttribute('target')} target="{$c->getAttribute('target')}"{/if}>{$c->getLabel()}{if $c->hasBadge()} <span class="lyer-ca-badge">{$c->getBadge()}</span>{/if}</a>
                    {/if}
                {/foreach}
            </div>
        {/if}
    {/foreach}
    {/if}
{/function}
{function name=lyerCaSingles nav=null}
    {if $nav}
    {foreach $nav as $top}
        {if !$top->hasChildren() && $top->getUri() && $top->getUri() != '#'}
            <a href="{$top->getUri()}"{if $top->getAttribute('target')} target="{$top->getAttribute('target')}"{/if}>{$top->getLabel()}{if $top->hasBadge()} <span class="lyer-ca-badge">{$top->getBadge()}</span>{/if}</a>
        {/if}
    {/foreach}
    {/if}
{/function}
{function name=lyerCaClientPanel current=null}
    <div class="lyer-ca-panel">
        {if $current}
            <a class="lyer-ca-current" href="{$current.link}"><span><i class="fas fa-arrow-right"></i> {$current.label}</span></a>
        {/if}
        <div class="lyer-ca-grid">
            <div class="lyer-ca-col">
                <div class="lyer-ca-h"><i class="fas fa-th-large"></i> {$lyerCaLabel}</div>
                <a href="{$WEB_ROOT}/clientarea.php">{$lyerCaLabel}</a>
                {lyerCaSingles nav=$primaryNavbar}
                {lyerCaSingles nav=$secondaryNavbar}
            </div>
            {lyerCaGroups nav=$primaryNavbar}
            {lyerCaGroups nav=$secondaryNavbar}
        </div>
    </div>
{/function}
<ol class="breadcrumb apple-breadcrumb">
    {foreach $breadcrumb as $item}
        <li class="breadcrumb-item{if $item@last} active{/if}"{if $item@last} aria-current="page"{/if}>
            {if $item@first}
                <details class="lyer-ca-menu">
                    <summary>{$item.label}<span class="lyer-ca-caret" aria-hidden="true"></span></summary>
                    <div class="lyer-ca-panel lyer-ca-panel-sm">
                        <div class="lyer-ca-col">
                            <div class="lyer-ca-h"><i class="fas fa-compass"></i> {$companyname}</div>
                            <a href="{$WEB_ROOT}/index.php">{$item.label}</a>
                            <a href="{$WEB_ROOT}/productcenter.php">Product Center</a>
                            <a href="https://status.lyerhost.kaze.pp.ua/" target="_blank" rel="noopener">Server status</a>
                            <a href="{$WEB_ROOT}/announcements.php">Announcements</a>
                            <a href="{$WEB_ROOT}/contact.php">{lang key='contactus'}</a>
                            {if $loggedin}
                                <a href="{$WEB_ROOT}/clientarea.php">{$lyerCaLabel}</a>
                            {else}
                                <a href="{$WEB_ROOT}/clientarea.php">{lang key='loginbutton'}</a>
                                <a href="{$WEB_ROOT}/register.php">{lang key='register'}</a>
                            {/if}
                        </div>
                    </div>
                </details>
            {elseif $loggedin && ($primaryNavbar || $secondaryNavbar)}
                <details class="lyer-ca-menu">
                    <summary>{$item.label}<span class="lyer-ca-caret" aria-hidden="true"></span></summary>
                    {if !$item@last && $item.label != $lyerCaLabel}
                        {lyerCaClientPanel current=$item}
                    {else}
                        {lyerCaClientPanel}
                    {/if}
                </details>
            {else}
                {if !$item@last}<a href="{$item.link}">{/if}
                {$item.label}
                {if !$item@last}</a>{/if}
            {/if}
        </li>
    {/foreach}
</ol>
{literal}<script>(function(){if(window.__lyerCaMenu)return;window.__lyerCaMenu=1;var all=function(){return document.querySelectorAll('details.lyer-ca-menu');};document.addEventListener('toggle',function(e){var d=e.target;if(!d.matches||!d.matches('details.lyer-ca-menu')||!d.open)return;all().forEach(function(o){if(o!==d)o.removeAttribute('open');});},true);document.addEventListener('click',function(e){all().forEach(function(d){if(d.open&&!d.contains(e.target))d.removeAttribute('open');});});document.addEventListener('keydown',function(e){if(e.key==='Escape')all().forEach(function(d){d.removeAttribute('open');});});})();</script>{/literal}
