function Get-GpoWithSpecialDelegations
{
    [CmdletBinding(DefaultParameterSetName = 'All')]
    param(
        [Parameter(Mandatory = $false)]
        [string]$GroupsToIgnore,
        [Parameter(Mandatory = $false, ParameterSetName = "ByName")]
        [string]$Name,
        [Parameter(Mandatory = $false, ParameterSetName = "ById")]
        [string]$Id,
        [Parameter(Mandatory = $false, ParameterSetName = "All")]
        [switch]$All,
        [Parameter(Mandatory = $false)]
        [string]$TargetOwner
    )

    $ErrorActionPreference = 'Stop'

    switch ($PSCmdlet.ParameterSetName)
    {
        'All'
        { 
            $GpoPermissions = Get-GpoDelegations -All
        }
        'ById'
        { 
            $GpoPermissions = Get-GpoDelegations -Id $Id
        }
        'ByName'
        {
            foreach ($n in $Name)
            {
                if ([WildcardPattern]::ContainsWildcardCharacters($n))
                {
                    if ($null -eq $allGpos)
                    { 
                        $allGpos = Get-GPO -All
                    }
                    $allGpos | Where-Object DisplayName -like $n
                }
                else
                {
                    try
                    { 
                        $GpoPermissions = Get-GpoDelegations -Name $Name
                    }
                    catch
                    { 
                        Write-Error $_.Exception.Message
                    }
                }
            }
        }
    } 

    $DistinctPolicies = $GpoPermissions | Select-Object -Unique PolicyName
    $DefaultDelegations = @("Authenticated Users", "Domain Admins", "Enterprise Admins", "ENTERPRISE DOMAIN CONTROLLERS", "SYSTEM" )
    $DefaultDelegations += $GroupsToIgnore
    foreach ($DistinctPolicy in $DistinctPolicies)
    {
        $SpecialPermissions = $GpoPermissions | Where-Object { $_.PolicyName -eq $DistinctPolicy.PolicyName } | Where-Object { $_.Trustee -notin $DefaultDelegations } | Where-Object { $_.Permission -notin @("GpoApply", "GpoCustom") }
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
