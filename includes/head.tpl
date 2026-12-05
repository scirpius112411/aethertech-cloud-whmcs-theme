<!-- LyerHost Apple: Head includes
     CSS/JS are referenced by absolute path with a cache-busting version so
     every deploy forces browsers to download the latest stylesheet. -->
{include file="$template/includes/hx-marker.tpl"}
{assetExists file="custom.css"}
<link href="{$WEB_ROOT}/templates/aethertech-cloud/css/custom-20261028.css" rel="stylesheet">
{/assetExists}
<link href="{$WEB_ROOT}/templates/aethertech-cloud/css/all.min.css?v={$versionHash}" rel="stylesheet">
<link href="{$WEB_ROOT}/templates/aethertech-cloud/css/theme.min.css?v={$versionHash}" rel="stylesheet">
<link href="{$WEB_ROOT}/assets/css/fontawesome-all.min.css" rel="stylesheet">
<link href="{$WEB_ROOT}/templates/aethertech-cloud/css/apple.css?v=20261017" rel="stylesheet">
<link href="{$WEB_ROOT}/templates/aethertech-cloud/css/lyerhost-cloud-20261028.css" rel="stylesheet">

<script>
    var csrfToken = '{$token}',
        markdownGuide = '{lang|addslashes key="markdown.title"}',
        locale = '{if !empty($mdeLocale)}{$mdeLocale}{else}en{/if}',
        saved = '{lang|addslashes key="markdown.saved"}',
        saving = '{lang|addslashes key="markdown.saving"}',
        whmcsBaseUrl = "{\WHMCS\Utility\Environment\WebHelper::getBaseUrl()}";
    {if $captcha}{$captcha->getPageJs()}{/if}
</script>
<script src="{$WEB_ROOT}/templates/aethertech-cloud/js/scripts.min.js?v={$versionHash}"></script>
<script src="{$WEB_ROOT}/templates/aethertech-cloud/js/apple.js?v=20261017"></script>

{if $templatefile == "viewticket" && !$loggedin}
  <meta name="robots" content="noindex" />
{/if}
