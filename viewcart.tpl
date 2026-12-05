{include file="$template/includes/flashmessage.tpl"}

<div class="apple-page-head">
    <h1 class="h2 mb-1">{$LANG.cartreviewcheckout}</h1>
    <p class="text-muted mb-0">
        {if $cartitems > 0}
            {$LANG.ordertotalduetoday}: {$total}
        {else}
            {$LANG.cartempty}
        {/if}
    </p>
</div>

{if $promoerrormessage}
    {include file="$template/includes/alert.tpl" type="warning" msg=$promoerrormessage textcenter=true}
{elseif $errormessage}
    {include file="$template/includes/alert.tpl" type="error" errorshtml=$errormessage}
{elseif $promotioncode && $rawdiscount eq "0.00"}
    {include file="$template/includes/alert.tpl" type="info" msg=$LANG.promoappliedbutnodiscount textcenter=true}
{elseif $promoaddedsuccess}
    {include file="$template/includes/alert.tpl" type="success" msg=$LANG.orderForm.promotionAccepted textcenter=true}
{/if}

{if $bundlewarnings}
    {include file="$template/includes/alert.tpl" type="warning" msg=$LANG.bundlereqsnotmet textcenter=true}
{/if}

{if $cartitems > 0}
    <div class="row">
        <div class="col-lg-8">
            <form method="post" action="{$WEB_ROOT}/cart.php?a=view" id="frmCartView">
                <div class="card mb-4">
                    <div class="card-body">
                        <div class="d-flex align-items-center justify-content-between mb-4">
                            <div>
                                <h3 class="card-title mb-1">{$LANG.ordersummary}</h3>
                                <div class="text-muted">
                                {$cartitems} items in cart
                                </div>
                            </div>
                            <button type="button" class="btn btn-link text-danger p-0" id="btnEmptyCart">
                                <i class="fas fa-trash-alt"></i>
                                {$LANG.emptycart}
                            </button>
                        </div>

                        <div class="cart-list">
                            {foreach $products as $num => $product}
                                <div class="card mb-3">
                                    <div class="card-body">
                                        <div class="d-flex flex-column flex-md-row justify-content-between">
                                            <div class="pr-md-3 mb-3 mb-md-0">
                                                <div class="d-flex align-items-start">
                                                    <div class="mr-3 text-muted">
                                                        <i class="fas fa-cube fa-lg"></i>
                                                    </div>
                                                    <div>
                                                        <h4 class="h5 mb-1">
                                                            {$product.productinfo.name}
                                                        </h4>
                                                        <div class="text-muted mb-2">
                                                            {$product.productinfo.groupname}
                                                        </div>
                                                        {if $product.domain}
                                                            <div class="small text-muted mb-2">
                                                                {$product.domain}
                                                            </div>
                                                        {/if}
                                                        {if $product.configoptions}
                                                            <div class="small">
                                                                {foreach key=confnum item=configoption from=$product.configoptions}
                                                                    <div>&raquo; {$configoption.name}: {if $configoption.type eq 1 || $configoption.type eq 2}{$configoption.option}{elseif $configoption.type eq 3}{if $configoption.qty}{$configoption.option}{else}{$LANG.no}{/if}{elseif $configoption.type eq 4}{$configoption.qty} x {$configoption.option}{/if}</div>
                                                                {/foreach}
                                                            </div>
                                                        {/if}
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="text-md-right">
                                                <div class="mb-2">
                                                    <a href="{$WEB_ROOT}/cart.php?a=confproduct&i={$num}" class="btn btn-sm btn-outline-primary">
                                                        <i class="fas fa-pencil-alt"></i>
                                                        {$LANG.orderForm.edit}
                                                    </a>
                                                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeItem('p','{$num}')">
                                                        <i class="fas fa-times"></i>
                                                        {$LANG.orderForm.remove}
                                                    </button>
                                                </div>
                                                <div class="h5 mb-1">{$product.pricing.totalTodayExcludingTaxSetup}</div>
                                                <div class="small text-muted">{$product.billingcyclefriendly}</div>
                                                {if $product.pricing.productonlysetup}
                                                    <div class="small text-muted">{$product.pricing.productonlysetup->toPrefixed()} {$LANG.ordersetupfee}</div>
                                                {/if}
                                                {if $product.proratadate}
                                                    <div class="small text-muted">({$LANG.orderprorata} {$product.proratadate})</div>
                                                {/if}
                                            </div>
                                        </div>

                                        {if $showqtyoptions && $product.allowqty}
                                            <div class="row align-items-center mt-4">
                                                <div class="col-sm-4 col-lg-3">
                                                    <label class="small text-muted mb-1" for="inputQty{$num}">{$LANG.orderForm.qty}</label>
                                                    <input type="number" name="qty[{$num}]" id="inputQty{$num}" value="{$product.qty}" class="form-control text-center" min="0" />
                                                </div>
                                                <div class="col-sm-8 col-lg-9 mt-3 mt-sm-0">
                                                    <button type="submit" class="btn btn-primary">
                                                        {$LANG.orderForm.update}
                                                    </button>
                                                </div>
                                            </div>
                                        {/if}
                                    </div>
                                </div>

                                {foreach $product.addons as $addonnum => $addon}
                                    <div class="card mb-3 border-light">
                                        <div class="card-body py-3">
                                            <div class="d-flex flex-column flex-md-row justify-content-between">
                                                <div class="pr-md-3 mb-3 mb-md-0">
                                                    <div class="d-flex align-items-start">
                                                        <div class="mr-3 text-muted">
                                                            <i class="fas fa-plug fa-lg"></i>
                                                        </div>
                                                        <div>
                                                            <h5 class="mb-1">{$addon.name}</h5>
                                                            <div class="text-muted small">{$LANG.orderaddon}</div>
                                                            {if $addon.domainname}
                                                                <div class="small text-muted">{$addon.domainname}</div>
                                                            {/if}
                                                        </div>
                                                    </div>
                                                </div>
                                                <div class="text-md-right">
                                                    <div class="h6 mb-1">{$addon.totaltoday}</div>
                                                    <div class="small text-muted">{$addon.billingcyclefriendly}</div>
                                                    {if $addon.setup}
                                                        <div class="small text-muted">{$addon.setup->toPrefixed()} {$LANG.ordersetupfee}</div>
                                                    {/if}
                                                    {if $addon.isProrated}
                                                        <div class="small text-muted">({$LANG.orderprorata} {$addon.prorataDate})</div>
                                                    {/if}
                                                </div>
                                            </div>

                                            {if $showAddonQtyOptions && $addon.allowqty === 2}
                                                <div class="row align-items-center mt-3">
                                                    <div class="col-sm-4 col-lg-3">
                                                        <label class="small text-muted mb-1" for="inputAddonQty{$num}-{$addonnum}">{$LANG.orderForm.qty}</label>
                                                        <input type="number" name="addonqty[{$num}][{$addonnum}]" id="inputAddonQty{$num}-{$addonnum}" value="{$addon.qty}" class="form-control text-center" min="0" />
                                                    </div>
                                                    <div class="col-sm-8 col-lg-9 mt-3 mt-sm-0">
                                                        <button type="submit" class="btn btn-primary">
                                                            {$LANG.orderForm.update}
                                                        </button>
                                                    </div>
                                                </div>
                                            {/if}
                                        </div>
                                    </div>
                                {/foreach}
                            {/foreach}

                            {foreach $addons as $num => $addon}
                                <div class="card mb-3">
                                    <div class="card-body py-3">
                                        <div class="d-flex flex-column flex-md-row justify-content-between">
                                            <div class="pr-md-3 mb-3 mb-md-0">
                                                <div class="d-flex align-items-start">
                                                    <div class="mr-3 text-muted">
                                                        <i class="fas fa-puzzle-piece fa-lg"></i>
                                                    </div>
                                                    <div>
                                                        <h5 class="mb-1">{$addon.name}</h5>
                                                        <div class="text-muted small">{$addon.productname}</div>
                                                        {if $addon.domainname}
                                                            <div class="small text-muted">{$addon.domainname}</div>
                                                        {/if}
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="text-md-right">
                                                <div class="mb-2">
                                                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeItem('a','{$num}')">
                                                        <i class="fas fa-times"></i>
                                                        {$LANG.orderForm.remove}
                                                    </button>
                                                </div>
                                                <div class="h6 mb-1">{$addon.totaltoday}</div>
                                                <div class="small text-muted">{$addon.billingcyclefriendly}</div>
                                                {if $addon.setup}
                                                    <div class="small text-muted">{$addon.setup->toPrefixed()} {$LANG.ordersetupfee}</div>
                                                {/if}
                                                {if $addon.isProrated}
                                                    <div class="small text-muted">({$LANG.orderprorata} {$addon.prorataDate})</div>
                                                {/if}
                                            </div>
                                        </div>

                                        {if $showAddonQtyOptions && $addon.allowqty === 2}
                                            <div class="row align-items-center mt-3">
                                                <div class="col-sm-4 col-lg-3">
                                                    <label class="small text-muted mb-1" for="inputAddonQty{$num}">{$LANG.orderForm.qty}</label>
                                                    <input type="number" name="addonqty[{$num}]" id="inputAddonQty{$num}" value="{$addon.qty}" class="form-control text-center" min="0" />
                                                </div>
                                                <div class="col-sm-8 col-lg-9 mt-3 mt-sm-0">
                                                    <button type="submit" class="btn btn-primary">
                                                        {$LANG.orderForm.update}
                                                    </button>
                                                </div>
                                            </div>
                                        {/if}
                                    </div>
                                </div>
                            {/foreach}

                            {foreach $domains as $num => $domain}
                                <div class="card mb-3">
                                    <div class="card-body py-3">
                                        <div class="d-flex flex-column flex-md-row justify-content-between">
                                            <div class="pr-md-3 mb-3 mb-md-0">
                                                <div class="d-flex align-items-start">
                                                    <div class="mr-3 text-muted">
                                                        <i class="fas fa-globe fa-lg"></i>
                                                    </div>
                                                    <div>
                                                        <h5 class="mb-1">
                                                            {if $domain.type eq "register"}{$LANG.orderdomainregistration}{else}{$LANG.orderdomaintransfer}{/if}
                                                        </h5>
                                                        {if $domain.domain}
                                                            <div class="text-muted">{$domain.domain}</div>
                                                        {/if}
                                                        {if $domain.dnsmanagement}
                                                            <div class="small text-muted">&raquo; {$LANG.domaindnsmanagement}</div>
                                                        {/if}
                                                        {if $domain.emailforwarding}
                                                            <div class="small text-muted">&raquo; {$LANG.domainemailforwarding}</div>
                                                        {/if}
                                                        {if $domain.idprotection}
                                                            <div class="small text-muted">&raquo; {$LANG.domainidprotection}</div>
                                                        {/if}
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="text-md-right">
                                                <div class="mb-2">
                                                    <a href="{$WEB_ROOT}/cart.php?a=confdomains" class="btn btn-sm btn-outline-primary">
                                                        <i class="fas fa-pencil-alt"></i>
                                                        {$LANG.orderForm.edit}
                                                    </a>
                                                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeItem('d','{$num}')">
                                                        <i class="fas fa-times"></i>
                                                        {$LANG.orderForm.remove}
                                                    </button>
                                                </div>
                                                {if count($domain.pricing) == 1 || $domain.type == 'transfer'}
                                                    <div class="h6 mb-1" name="{$domain.domain}Price">{$domain.price}</div>
                                                    <div class="small text-muted">{$domain.regperiod} {$domain.yearsLanguage}</div>
                                                    <div class="small text-muted renewal">
                                                        {if isset($domain.renewprice)}{lang key='domainrenewalprice'} <span class="renewal-price">{$domain.renewprice->toPrefixed()}{$domain.shortRenewalYearsLanguage}</span>{/if}
                                                    </div>
                                                {else}
                                                    <div class="dropdown">
                                                        <button class="btn btn-outline-secondary btn-sm dropdown-toggle" type="button" id="{$domain.domain}Pricing" name="{$domain.domain}Pricing" data-toggle="dropdown" aria-haspopup="true" aria-expanded="false">
                                                            {$domain.regperiod} {$domain.yearsLanguage}
                                                            <span class="caret"></span>
                                                        </button>
                                                        <div class="dropdown-menu dropdown-menu-right" aria-labelledby="{$domain.domain}Pricing">
                                                            {foreach $domain.pricing as $period => $price}
                                                                <a class="dropdown-item" href="#" onclick="selectDomainPeriodInCart('{$domain.domain}', '{$price}', '{$period}', '{$domain.yearsLanguage}');return false;">
                                                                    {$period} {$domain.yearsLanguage} - {$price}
                                                                </a>
                                                            {/foreach}
                                                        </div>
                                                    </div>
                                                    <div class="small text-muted mt-2" name="{$domain.domain}Price">{$domain.price}</div>
                                                {/if}
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            {/foreach}

                            {foreach $upgrades as $num => $upgrade}
                                <div class="card mb-3">
                                    <div class="card-body py-3">
                                        <div class="d-flex flex-column flex-md-row justify-content-between">
                                            <div class="pr-md-3 mb-3 mb-md-0">
                                                <div class="d-flex align-items-start">
                                                    <div class="mr-3 text-muted">
                                                        <i class="fas fa-arrow-up fa-lg"></i>
                                                    </div>
                                                    <div>
                                                        <h5 class="mb-1">{$LANG.upgrade}</h5>
                                                        {if $upgrade->type == 'service'}
                                                            <div class="text-muted">{$upgrade->originalProduct->productGroup->name}<br>{$upgrade->originalProduct->name} =&gt; {$upgrade->newProduct->name}</div>
                                                        {elseif $upgrade->type == 'addon'}
                                                            <div class="text-muted">{$upgrade->originalAddon->name} =&gt; {$upgrade->newAddon->name}</div>
                                                        {/if}
                                                        {if $upgrade->type == 'service'}
                                                            <div class="small text-muted">{$upgrade->service->domain}</div>
                                                        {/if}
                                                    </div>
                                                </div>
                                            </div>
                                            <div class="text-md-right">
                                                <div class="mb-2">
                                                    <button type="button" class="btn btn-sm btn-outline-danger" onclick="removeItem('u','{$num}')">
                                                        <i class="fas fa-times"></i>
                                                        {$LANG.orderForm.remove}
                                                    </button>
                                                </div>
                                                {if $upgrade->allowMultipleQuantities}
                                                    <div class="mb-2">
                                                        <label class="small text-muted mb-1" for="inputUpgradeQty{$num}">{$LANG.orderForm.qty}</label>
                                                        <input type="number" name="upgradeqty[{$num}]" id="inputUpgradeQty{$num}" value="{$upgrade->qty}" class="form-control text-center" min="{$upgrade->minimumQuantity}" />
                                                    </div>
                                                {/if}
                                                <div class="h6 mb-1">{$upgrade->newRecurringAmount}</div>
                                                <div class="small text-muted">{$upgrade->localisedNewCycle}</div>
                                                {if $upgrade->totalDaysInCycle > 0}
                                                    <div class="small text-muted">{$LANG.upgradeCredit}: -{$upgrade->creditAmount}</div>
                                                {/if}
                                            </div>
                                        </div>
                                    </div>
                                </div>
                            {/foreach}
                        </div>
                    </div>
                </div>
            </form>

            {foreach $hookOutput as $output}
                <div class="mb-4">
                    {$output}
                </div>
            {/foreach}

            {foreach $gatewaysoutput as $gatewayoutput}
                <div class="mb-4">
                    {$gatewayoutput}
                </div>
            {/foreach}

            <div class="card mb-4">
                <div class="card-body">
                    <ul class="nav nav-tabs mb-3" role="tablist">
                        <li class="nav-item">
                            <a href="#applyPromo" class="nav-link active" data-toggle="tab" role="tab">{$LANG.orderForm.applyPromoCode}</a>
                        </li>
                        {if $taxenabled && !$loggedin}
                            <li class="nav-item">
                                <a href="#calcTaxes" class="nav-link" data-toggle="tab" role="tab">{$LANG.orderForm.estimateTaxes}</a>
                            </li>
                        {/if}
                    </ul>
                    <div class="tab-content">
                        <div class="tab-pane fade show active" id="applyPromo" role="tabpanel">
                            {if $promotioncode}
                                <div class="alert alert-info text-center">
                                    {$promotioncode} - {$promotiondescription}
                                </div>
                                <div class="text-center">
                                    <a href="{$WEB_ROOT}/cart.php?a=removepromo" class="btn btn-outline-secondary">
                                        {$LANG.orderForm.removePromotionCode}
                                    </a>
                                </div>
                            {else}
                                <form method="post" action="{$WEB_ROOT}/cart.php?a=view">
                                    <div class="form-group">
                                        <label for="inputPromotionCode">{$LANG.orderForm.applyPromoCode}</label>
                                        <input type="text" name="promocode" id="inputPromotionCode" class="form-control" placeholder="{lang key='orderPromoCodePlaceholder'}" required="required">
                                    </div>
                                    <button type="submit" name="validatepromo" class="btn btn-primary" value="{$LANG.orderpromovalidatebutton}">
                                        {$LANG.orderpromovalidatebutton}
                                    </button>
                                </form>
                            {/if}
                        </div>
                        {if $taxenabled && !$loggedin}
                            <div class="tab-pane fade" id="calcTaxes" role="tabpanel">
                                <form method="post" action="{$WEB_ROOT}/cart.php?a=setstateandcountry">
                                    <div class="form-group">
                                        <label for="inputState">{$LANG.orderForm.state}</label>
                                        <input type="text" name="state" id="inputState" value="{$clientsdetails.state}" class="form-control"{if $loggedin} disabled="disabled"{/if} />
                                    </div>
                                    <div class="form-group">
                                        <label for="inputCountry">{$LANG.orderForm.country}</label>
                                        <select name="country" id="inputCountry" class="form-control custom-select">
                                            {foreach $countries as $countrycode => $countrylabel}
                                                <option value="{$countrycode}"{if (!$country && $countrycode == $defaultcountry) || $countrycode eq $country} selected{/if}>
                                                    {$countrylabel}
                                                </option>
                                            {/foreach}
                                        </select>
                                    </div>
                                    <button type="submit" class="btn btn-primary">
                                        {$LANG.orderForm.updateTotals}
                                    </button>
                                </form>
                            </div>
                        {/if}
                    </div>
                </div>
            </div>
        </div>

        <div class="col-lg-4">
            <div class="card mb-4">
                <div class="card-body">
                    <h3 class="card-title">{$LANG.ordersummary}</h3>

                    <div class="d-flex justify-content-between">
                        <span>{$LANG.ordersubtotal}</span>
                        <strong id="subtotal">{$subtotal}</strong>
                    </div>

                    {if $promotioncode || $taxrate || $taxrate2}
                        <hr>
                        {if $promotioncode}
                            <div class="d-flex justify-content-between mb-2">
                                <span>{$promotiondescription}</span>
                                <strong id="discount">{$discount}</strong>
                            </div>
                        {/if}
                        {if $taxrate}
                            <div class="d-flex justify-content-between mb-2">
                                <span>{$taxname} @ {$taxrate}%</span>
                                <strong id="taxTotal1">{$taxtotal}</strong>
                            </div>
                        {/if}
                        {if $taxrate2}
                            <div class="d-flex justify-content-between mb-2">
                                <span>{$taxname2} @ {$taxrate2}%</span>
                                <strong id="taxTotal2">{$taxtotal2}</strong>
                            </div>
                        {/if}
                    {/if}

                    <hr>
                    <div class="d-flex justify-content-between align-items-start">
                        <span>{$LANG.orderForm.totals}</span>
                        <div id="recurring" class="text-right">
                            <div id="recurringMonthly"{if !$totalrecurringmonthly} style="display:none;"{/if}>
                                <strong class="cost">{$totalrecurringmonthly}</strong> {$LANG.orderpaymenttermmonthly}
                            </div>
                            <div id="recurringQuarterly"{if !$totalrecurringquarterly} style="display:none;"{/if}>
                                <strong class="cost">{$totalrecurringquarterly}</strong> {$LANG.orderpaymenttermquarterly}
                            </div>
                            <div id="recurringSemiAnnually"{if !$totalrecurringsemiannually} style="display:none;"{/if}>
                                <strong class="cost">{$totalrecurringsemiannually}</strong> {$LANG.orderpaymenttermsemiannually}
                            </div>
                            <div id="recurringAnnually"{if !$totalrecurringannually} style="display:none;"{/if}>
                                <strong class="cost">{$totalrecurringannually}</strong> {$LANG.orderpaymenttermannually}
                            </div>
                            <div id="recurringBiennially"{if !$totalrecurringbiennially} style="display:none;"{/if}>
                                <strong class="cost">{$totalrecurringbiennially}</strong> {$LANG.orderpaymenttermbiennially}
                            </div>
                            <div id="recurringTriennially"{if !$totalrecurringtriennially} style="display:none;"{/if}>
                                <strong class="cost">{$totalrecurringtriennially}</strong> {$LANG.orderpaymenttermtriennially}
                            </div>
                        </div>
                    </div>

                    <div class="alert alert-primary mt-3 mb-3">
                        <div class="h3 mb-0" id="totalDueToday">{$total}</div>
                        <div>{$LANG.ordertotalduetoday}</div>
                    </div>

                    <div class="express-checkout-buttons">
                        {foreach $expressCheckoutButtons as $checkoutButton}
                            <div class="mb-2">
                                {$checkoutButton}
                            </div>
                        {/foreach}
                    </div>

                    <a href="{$WEB_ROOT}/cart.php?a=checkout&e=false" class="btn btn-primary btn-block btn-lg{if $cartitems == 0} disabled{/if}" id="checkout">
                        {$LANG.orderForm.checkout}
                        <i class="fas fa-arrow-right"></i>
                    </a>
                    <a href="{$WEB_ROOT}/cart.php" class="btn btn-link btn-block">
                        {$LANG.orderForm.continueShopping}
                    </a>
                </div>
            </div>
        </div>
    </div>
{else}
    <div class="card">
        <div class="card-body text-center py-5">
            <div class="mb-3 text-muted">
                <i class="fas fa-shopping-cart fa-3x"></i>
            </div>
            <h3 class="h4 mb-3">{$LANG.cartempty}</h3>
            <p class="text-muted mb-4">{$LANG.cartemptyconfirm}</p>
            <a href="{$WEB_ROOT}/cart.php" class="btn btn-primary">
                {$LANG.orderForm.continueShopping}
            </a>
        </div>
    </div>
{/if}

<form method="post" action="{$WEB_ROOT}/cart.php" id="frmRemoveCartItem">
    <input type="hidden" name="a" value="remove" />
    <input type="hidden" name="r" value="" id="inputRemoveItemType" />
    <input type="hidden" name="i" value="" id="inputRemoveItemRef" />
    <input type="hidden" name="rt" value="" id="inputRemoveItemRenewalType">
    <div class="modal fade modal-remove-item" id="modalRemoveItem" tabindex="-1" role="dialog">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-body">
                    <div class="float-right">
                        <button type="button" class="close" data-dismiss="modal" aria-label="{lang key='orderForm.close'}">
                            <span aria-hidden="true">&times;</span>
                        </button>
                    </div>
                    <h4 class="modal-title mb-3">
                        <i class="fas fa-times fa-2x"></i>
                        <span>{lang key='orderForm.removeItem'}</span>
                    </h4>
                    {lang key='cartremoveitemconfirm'}
                </div>
                <div class="modal-footer justify-content-center">
                    <button type="button" class="btn btn-outline-secondary" data-dismiss="modal">{lang key='no'}</button>
                    <button type="submit" class="btn btn-primary">{lang key='yes'}</button>
                </div>
            </div>
        </div>
    </div>
</form>

<form method="post" action="{$WEB_ROOT}/cart.php" id="frmEmptyCart">
    <input type="hidden" name="a" value="empty" />
    <div class="modal fade modal-remove-item" id="modalEmptyCart" tabindex="-1" role="dialog">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-body">
                    <div class="float-right">
                        <button type="button" class="close" data-dismiss="modal" aria-label="{$LANG.orderForm.close}">
                            <span aria-hidden="true">&times;</span>
                        </button>
                    </div>
                    <h4 class="modal-title mb-3">
                        <i class="fas fa-trash-alt fa-2x"></i>
                        <span>{$LANG.emptycart}</span>
                    </h4>
                    {$LANG.cartemptyconfirm}
                </div>
                <div class="modal-footer justify-content-center">
                    <button type="button" class="btn btn-outline-secondary" data-dismiss="modal">{$LANG.no}</button>
                    <button type="submit" class="btn btn-primary">{$LANG.yes}</button>
                </div>
            </div>
        </div>
    </div>
</form>

<script>
    jQuery(function () {
        function cleanupCartModalBackdrop() {
            jQuery('body').removeClass('modal-open').css('padding-right', '');
            jQuery('.modal-backdrop').remove();
        }

        jQuery('#modalRemoveItem, #modalEmptyCart')
            .on('hidden.bs.modal', cleanupCartModalBackdrop)
            .each(function () {
                jQuery(this).closest('form').on('submit', cleanupCartModalBackdrop);
            });

        jQuery(window).on('pageshow', cleanupCartModalBackdrop);
    });
</script>
