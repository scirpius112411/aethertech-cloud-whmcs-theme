{*
    AetherTech · 注册 (register.php)
    与结账页共用账户字段组件 orderforms/aethertech_cart/includes/account-fields.tpl：
    哪些字段显示、哪些折叠，由后台「可选客户资料字段」决定，两边保持一致。
    表单 name/id 与 WHMCS 原版一致（#frmCheckout、password、password2、accepttos、marketingoptin…）。
*}
{include file="orderforms/aethertech_cart/includes/assets.tpl"}
{if in_array('state', $optionalFields)}
    <script>
        var statesTab = 10,
            stateNotRequired = true;
    </script>
{/if}
<script src="{$BASE_PATH_JS}/StatesDropdown.js"></script>
<script src="{$BASE_PATH_JS}/PasswordStrength.js"></script>
<script>
    window.langPasswordStrength = "Password strength";
    window.langPasswordWeak = "Weak";
    window.langPasswordModerate = "Moderate";
    window.langPasswordStrong = "Strong";
    jQuery(document).ready(function () {
        jQuery("#inputNewPassword1").keyup(registerFormPasswordStrengthFeedback);
    });
</script>

<div class="atx atx-narrow" data-atx-page="register">

    <header class="atx-head">
        <h1 class="atx-title">Create account</h1>
        <p class="atx-sub">Already have an account? <a href="{$WEB_ROOT}/clientarea.php">Sign in</a></p>
    </header>

    {if $registrationDisabled}
        <div class="atx-alert is-warn" role="alert">
            Sign-up is only available during checkout. <a href="{$WEB_ROOT}/cart.php">Shop now</a>
        </div>
    {/if}

    {if $errormessage}
        <div class="atx-alert is-error" role="alert">
            <strong>Please fix the following</strong>
            <ul>{$errormessage}</ul>
        </div>
    {/if}

    {if !$registrationDisabled}
        <form method="post" class="using-password-strength atx-stack" action="{$smarty.server.PHP_SELF}" name="orderfrm" id="frmCheckout">
            <input type="hidden" name="register" value="true">

            <section class="atx-card atx-section" id="containerNewUserSignup">
                <header class="atx-section-head"><span class="atx-section-no">1</span><h2>Account details</h2></header>

                {include file="$template/includes/linkedaccounts.tpl" linkContext="registration"}

                {include file="orderforms/aethertech_cart/includes/account-fields.tpl"
                    d=['firstname' => $clientfirstname, 'lastname' => $clientlastname, 'email' => $clientemail,
                       'phonenumber' => $clientphonenumber, 'companyname' => $clientcompanyname,
                       'address1' => $clientaddress1, 'address2' => $clientaddress2, 'city' => $clientcity,
                       'state' => $clientstate, 'postcode' => $clientpostcode, 'tax_id' => $clientTaxId]
                    countries=$clientcountries country=$clientcountry defaultcountry=$defaultCountry
                    opt=$optionalFields stateId="state" showTax=$showTaxIdField taxLabel=$taxLabel}

                {if $customfields || $currencies}
                    <div class="atx-grid-2 atx-customfields atx-block">
                        {foreach $customfields as $customfield}
                            <div class="atx-field">
                                <label for="customfield{$customfield.id}">{$customfield.name} {$customfield.required}</label>
                                {$customfield.input}
                                {if $customfield.description}<small>{$customfield.description}</small>{/if}
                            </div>
                        {/foreach}
                        {if $currencies}
                            <label class="atx-field"><span>Currency</span>
                                <select id="inputCurrency" name="currency" class="pc-input">
                                    {foreach $currencies as $curr}
                                        <option value="{$curr.id}"{if !$smarty.post.currency && $curr.default || $smarty.post.currency eq $curr.id} selected{/if}>{$curr.code}</option>
                                    {/foreach}
                                </select></label>
                        {/if}
                    </div>
                {/if}
            </section>

            <section class="atx-card atx-section{if $remote_auth_prelinked && !$securityquestions} w-hidden{/if}" id="containerNewUserSecurity">
                <header class="atx-section-head"><span class="atx-section-no">2</span><h2>Set a password</h2></header>
                <div id="containerPassword" class="atx-grid-2{if $remote_auth_prelinked && $securityquestions} w-hidden{/if}">
                    <div id="passwdFeedback" class="atx-alert is-info atx-span-2 w-hidden"></div>
                    <label class="atx-field"><span>Password</span>
                        <input type="password" name="password" id="inputNewPassword1" class="pc-input" autocomplete="new-password"
                            data-error-threshold="{$pwStrengthErrorThreshold}" data-warning-threshold="{$pwStrengthWarningThreshold}"{if $remote_auth_prelinked} value="{$password}"{/if}></label>
                    <label class="atx-field"><span>Confirm password</span>
                        <input type="password" name="password2" id="inputNewPassword2" class="pc-input" autocomplete="new-password"{if $remote_auth_prelinked} value="{$password}"{/if}></label>
                    <div class="atx-pw atx-span-2">
                        <div class="atx-pw-meter"><div id="passwordStrengthMeterBar" role="progressbar" aria-valuenow="0" aria-valuemin="0" aria-valuemax="100"></div></div>
                        <span id="passwordStrengthTextLabel">Password strength: enter a password</span>
                        <button type="button" class="atx-link generate-password" data-targetfields="inputNewPassword1,inputNewPassword2">Generate strong password</button>
                    </div>
                </div>
                {if $securityquestions}
                    <div class="atx-grid-2 atx-block">
                        <label class="atx-field"><span>Security question</span>
                            <select name="securityqid" id="inputSecurityQId" class="pc-input">
                                <option value=""></option>
                                {foreach $securityquestions as $question}
                                    <option value="{$question.id}"{if $question.id eq $securityqid} selected{/if}>{$question.question}</option>
                                {/foreach}
                            </select></label>
                        <label class="atx-field"><span>Answer</span>
                            <input type="password" name="securityqans" id="inputSecurityQAns" class="pc-input" autocomplete="off"></label>
                    </div>
                {/if}
            </section>

            <section class="atx-card atx-section">
                {if $showMarketingEmailOptIn}
                    <label class="atx-switch">
                        <input type="checkbox" name="marketingoptin" value="1" class="no-icheck"{if $marketingEmailOptIn} checked{/if}>
                        <span class="atx-switch-ui" aria-hidden="true"></span>
                        <span>Send me product updates and offers<small>{$marketingEmailOptInMessage}</small></span>
                    </label>
                {/if}

                <div class="atx-captcha">{include file="$template/includes/captcha.tpl"}</div>

                {if $accepttos}
                    <label class="atx-check">
                        <input type="checkbox" name="accepttos" class="accepttos no-icheck">
                        <span>I have read and agree to the <a href="{$tosurl}" target="_blank" rel="noopener">Terms of Service</a></span>
                    </label>
                {/if}

                <button type="submit" class="pc-btn pc-btn-primary atx-cta{$captcha->getButtonClass($captchaForm)}">Create account</button>
            </section>
        </form>
    {/if}
</div>
