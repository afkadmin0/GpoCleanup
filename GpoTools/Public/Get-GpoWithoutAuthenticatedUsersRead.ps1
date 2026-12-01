function Get-GpoWithoutAuthenticatedUsersRead
{
    $GpoPermissions = Get-GpoDelegations -All
    $DistinctPolicies = $GpoPermissions | Select-Object -Unique PolicyName
    foreach ($DistinctPolicy in $DistinctPolicies)
    {
        $AuthenticatedUserPolicies = $GpoPermissions | Where-Object { $_.PolicyName -eq $DistinctPolicy.PolicyName } | Where-Object { $_.Trustee -eq "Authenticated Users" }
        if (-not $AuthenticatedUserPolicies)
        {
            Write-Output "$($AuthenticatedUserPolicies.PolicyName) does not contain Authenticated Users in delegation"
        }
        elseif ($AuthenticatedUserPolicies.Permission -eq "GpoApply")
        {
            Write-Verbose "Policy $($AuthenticatedUserPolicies.PolicyName) can apply to authenticated Users"
        }
        else
        {
            Write-Verbose "Policy $($AuthenticatedUserPolicies.PolicyName) cannot be applied but can be read."
        }
    }
}
