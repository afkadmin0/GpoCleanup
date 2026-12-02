function Get-GpoWithSpecialDelegations
{
    param(
        [Parameter(Mandatory = $false)]
        [string]$GroupsToIgnore
    )

    $GpoPermissions = Get-GpoDelegations -All
    $DistinctPolicies = $GpoPermissions | Select-Object -Unique PolicyName
    $DefaultDelegations = @("Authenticated Users", "Domain Admins", "Enterprise Admins", "ENTERPRISE DOMAIN CONTROLLERS", "SYSTEM" )
    $DefaultDelegations += $GroupsToIgnore
    foreach ($DistinctPolicy in $DistinctPolicies)
    {
        $SpecialPermissions = $GpoPermissions | Where-Object { $_.PolicyName -eq $DistinctPolicy.PolicyName } | Where-Object { $_.Trustee -notin $DefaultDelegations } | Where-Object { $_.Permission -ne "GpoApply" }
        if ($SpecialPermissions)
        {
            [PSCustomObject]@{
                Group      = $SpecialPermissions.Trustee
                SID        = $SpecialPermissions.Sid
                PolicyName = $SpecialPermissions.PolicyName
                PolicyId   = $SpecialPermissions.PolicyId
                Permission = $SpecialPermissions.Permission
            }
        }
    }
}
