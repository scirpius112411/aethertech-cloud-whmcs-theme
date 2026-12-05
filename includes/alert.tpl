<div class="alert apple-alert alert-{if $type eq "error"}danger{elseif $type}{$type}{else}info{/if}{if $textcenter} text-center{/if}{if $additionalClasses} {$additionalClasses}{/if}{if $hide} w-hidden{/if}"{if $idname} id="{$idname}"{/if}>
{if $errorshtml}
    <div class="apple-alert-title">{lang key='clientareaerrors'}</div>
    <ul class="apple-alert-errors">
        {$errorshtml}
    </ul>
{else}
    {if $title}
        <div class="apple-alert-title">{$title}</div>
    {/if}
    {$msg}
{/if}
</div>
