{*
    AetherTech · 支付跳转页（forwardpage）
    原版来自 twenty-one，未套深色外壳导致白屏。保留：$message、$code（网关输出的表单）、#frmPayment 容器、
    回到账单的空表单、5 秒后 autoSubmitFormByContainer('frmPayment') 自动提交。
*}
{include file="orderforms/aethertech_cart/includes/assets.tpl"}

<div class="atx" data-atx-page="forward">
    <section class="atx-card atx-empty atx-forward">
        <div class="atx-forward-spinner" aria-hidden="true"></div>
        <h2>Redirecting to payment</h2>
        {if $message}<p class="atx-forward-msg">{$message}</p>{/if}

        <div class="atx-forward-bar" role="progressbar" aria-valuemin="0" aria-valuemax="100" aria-label="{lang key='loading'}"><i></i></div>

        <div id="frmPayment" class="atx-forward-code">

            {$code}

            <form method="post" action="{if $invoiceid}viewinvoice.php?id={$invoiceid}{else}clientarea.php{/if}">
            </form>

        </div>

        <p class="atx-help">You will be redirected in 5 seconds. If nothing happens, use the payment button above.</p>
    </section>
</div>

<script>
    setTimeout("autoSubmitFormByContainer('frmPayment')", 5000);
</script>
