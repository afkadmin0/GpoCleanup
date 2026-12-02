function Get-GpoOwners
{
    param (
        [Parameter(Mandatory = $false)]
        [string]$TargetOwners
    )
    if (-not $TargetOwners)
    {
        $AdDomain = Get-ADDomain
        $DomainAdminSid = "$($AdDomain.DomainSID.Value)-512"
        if (-not $DomainAdminSid)
        {
            throw
        }
        $DomainAdminGroup = Get-ADGroup -Identity $DomainAdminSid
        $TargetOwners = @("$($AdDomain.NetBIOSName)\$($DomainAdminGroup.Name)")
    }

    $GpoOwners = Get-GpoOwner -All
    $GpoOwners = $GpoOwners | Where-Object { $_.Owner -notin $TargetOwners }
    foreach ($GpoOwner in $GpoOwners)
    {
        [PSCustomObject]@{
            Owner   = $GpoOwner.Owner
            GPOName = $GpoOwner.Name
            GPOId   = $GpoOwner.Id
        }
    }
}
