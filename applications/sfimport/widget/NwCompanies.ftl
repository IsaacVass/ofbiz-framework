<#ftl output_format="HTML" auto_esc=true>
<div style="overflow-x:auto">
<table class="basic-table">
    <thead><tr>
    <#list companyFields as field><th scope="col">${field}</th></#list>
    </tr></thead>
    <tbody>
    <#list companies as company>
        <tr><#list company as value><td>${value}</td></#list></tr>
    </#list>
    </tbody>
</table>
</div>
