{if $inactive}

    {include file="$template/includes/alert.tpl" type="danger" msg="{lang key='affiliatesdisabled'}" textcenter=true}

{else}
<div class="lyer-aff">
    {include file="$template/includes/flashmessage.tpl"}
    {if $withdrawrequestsent}
        <div class="lyer-aff-alert">
            <i class="fas fa-check-circle"></i>
            {lang key='affiliateswithdrawalrequestsuccessful'}
        </div>
    {/if}

    <div class="lyer-aff-head">
        <h1>{lang key='affiliatestitle'}</h1>
        <p>Share your referral link and earn commission on every customer you bring to LyerHost.</p>
    </div>

    <div class="lyer-aff-stats">
        <div class="lyer-aff-stat">
            <i class="fas fa-mouse-pointer lyer-aff-stat-icon"></i>
            <span class="lyer-aff-stat-num">{$visitors}</span>
            <span class="lyer-aff-stat-label">{lang key='affiliatesclicks'}</span>
        </div>
        <div class="lyer-aff-stat">
            <i class="fas fa-user-plus lyer-aff-stat-icon"></i>
            <span class="lyer-aff-stat-num">{$signups}</span>
            <span class="lyer-aff-stat-label">{lang key='affiliatessignups'}</span>
        </div>
        <div class="lyer-aff-stat">
            <i class="fas fa-chart-line lyer-aff-stat-icon"></i>
            <span class="lyer-aff-stat-num">{$conversionrate}%</span>
            <span class="lyer-aff-stat-label">{lang key='affiliatesconversionrate'}</span>
        </div>
    </div>

    <div class="lyer-aff-grid">
        <div class="lyer-aff-panel">
            <h2 class="lyer-aff-title"><i class="fas fa-link"></i> {lang key='affiliatesreferallink'}</h2>
            <div class="lyer-aff-link">
                <input type="text" readonly="readonly" value="{$referrallink}" id="lyerAffLink" onclick="this.select()">
                <button type="button" class="lyer-aff-copy" id="lyerAffCopy"><i class="far fa-copy"></i> <span>Copy</span></button>
            </div>
        </div>

        <div class="lyer-aff-panel">
            <h2 class="lyer-aff-title"><i class="fas fa-wallet"></i> Commissions</h2>
            <div class="lyer-aff-money">
                <div><span>{lang key='affiliatescommissionspending'}</span><strong>{$pendingcommissions}</strong></div>
                <div class="is-main"><span>{lang key='affiliatescommissionsavailable'}</span><strong>{$balance}</strong></div>
                <div><span>{lang key='affiliateswithdrawn'}</span><strong>{$withdrawn}</strong></div>
            </div>
            {if !$withdrawrequestsent}
                <form method="POST" action="{$smarty.server.PHP_SELF}" class="lyer-aff-withdraw">
                    <input type="hidden" name="action" value="withdrawrequest" />
                    <button type="submit" class="lyer-aff-btn"{if !$withdrawlevel} disabled="disabled"{/if}>
                        <i class="fas fa-university"></i> {lang key='affiliatesrequestwithdrawal'}
                    </button>
                </form>
                {if !$withdrawlevel}
                    <p class="lyer-aff-note">{lang key="affiliateWithdrawalSummary" amountForWithdrawal=$affiliatePayoutMinimum}</p>
                {/if}
            {/if}
        </div>
    </div>

    <div class="lyer-aff-panel lyer-aff-referrals">
        <h2 class="lyer-aff-title"><i class="fas fa-users"></i> {lang key='affiliatesreferals'}</h2>
    {include file="$template/includes/tablelist.tpl" tableName="AffiliatesList"}
    <script>
        jQuery(document).ready(function() {
            var table = jQuery('#tableAffiliatesList').show().DataTable();

            {if $orderby == 'regdate'}
                table.order(0, '{$sort}');
            {elseif $orderby == 'product'}
                table.order(1, '{$sort}');
            {elseif $orderby == 'amount'}
                table.order(2, '{$sort}');
            {elseif $orderby == 'status'}
                table.order(4, '{$sort}');
            {/if}
            table.draw();
            jQuery('#tableLoading').hide();
        });
    </script>
    <div class="table-container clearfix">
        <table id="tableAffiliatesList" class="table table-list w-hidden">
            <thead>
                <tr>
                    <th>{lang key='affiliatessignupdate'}</th>
                    <th>{lang key='orderproduct'}</th>
                    <th>{lang key='affiliatesamount'}</th>
                    <th>{lang key='affiliatescommission'}</th>
                    <th>{lang key='affiliatesstatus'}</th>
                </tr>
            </thead>
            <tbody>
            {foreach $referrals as $referral}
                <tr class="text-center">
                    <td><span class="w-hidden">{$referral.datets}</span>{$referral.date}</td>
                    <td>{$referral.service}</td>
                    <td data-order="{$referral.amountnum}">{$referral.amountdesc}</td>
                    <td data-order="{$referral.commissionnum}">{$referral.commission}</td>
                    <td><span class='label status status-{$referral.rawstatus|strtolower}'>{$referral.status}</span></td>
                </tr>
            {/foreach}
            </tbody>
        </table>
        <div class="text-center" id="tableLoading">
            <p><i class="fas fa-spinner fa-spin"></i> {lang key='loading'}</p>
        </div>
    </div>

    </div>

    {if $affiliatelinkscode}
        <div class="lyer-aff-panel">
            <h2 class="lyer-aff-title"><i class="fas fa-code"></i> {lang key='affiliateslinktous'}</h2>
            <div class="lyer-aff-linkcode">
                {$affiliatelinkscode}
            </div>
        </div>
    {/if}
</div>
{literal}<script>(function(){var b=document.getElementById('lyerAffCopy'),i=document.getElementById('lyerAffLink');if(!b||!i)return;b.addEventListener('click',function(){var done=function(){var s=b.querySelector('span');s.textContent='Copied';b.classList.add('is-done');setTimeout(function(){s.textContent='Copy';b.classList.remove('is-done');},1600);};if(navigator.clipboard&&window.isSecureContext){navigator.clipboard.writeText(i.value).then(done,function(){i.select();document.execCommand('copy');done();});}else{i.select();document.execCommand('copy');done();}});})();</script>{/literal}
{/if}
