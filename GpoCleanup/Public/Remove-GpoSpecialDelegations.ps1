function Remove-GpoSpecialDelegations
{
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High', DefaultParameterSetName = 'All')]
    param (
        [Parameter(Mandatory = $false)]
        [array]$GroupsToIgnore,
        [Parameter(Mandatory = $false)]
        [array]$PoliciesToIgnore,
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
    $NetbiosDomainName = (Get-AdDomain).NetBIOSName

    switch ($PSCmdlet.ParameterSetName)
    {
        'All'
        { 
            $SpecialDelegations = Get-GpoWithSpecialDelegations -All -GroupsToIgnore $GroupsToIgnore
        }
        'ById'
        { 
            $SpecialDelegations = Get-GpoWithSpecialDelegations -Id $Id -GroupsToIgnore $GroupsToIgnore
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
                        $SpecialDelegations = Get-GpoWithSpecialDelegations -Name $Name -GroupsToIgnore $GroupsToIgnore
                    }
                    catch
                    { 
                        Write-Error $_.Exception.Message
                    }
                }
            }
        }
    } 

    
    foreach ($specialDelegation in $SpecialDelegations)
    {
        if (($specialDelegation.PolicyName -in $PoliciesToIgnore) -or ($specialDelegation.PolicyId -in $PoliciesToIgnore))
        {
            Write-Verbose "Policy $($specialDelegation.PolicyName) is in the skip list."
            continue
        }
        if ($PSCmdlet.ShouldProcess("$($specialDelegation.PolicyName)", "Remove Delegation from $($specialDelegation.Group)"))
        {
            $targetType = Get-GpoTrusteeType -Sid $specialDelegation.SID
            Set-GPPermission -PermissionLevel None -Guid $specialDelegation.PolicyId -TargetName "$($NetbiosDomainName)\$($specialDelegation.Group)" -TargetType $targetType | Out-Null
        }
    }
}