function Set-GpoOwner
{
    [CmdletBinding(SupportsShouldProcess, ConfirmImpact = 'High', DefaultParameterSetName = 'All')]
    param (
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
    Import-Module ActiveDirectory, GroupPolicy
    $Domain = Get-ADDomain
    $ExcludedGpos = @("Default Domain Policy", "Default Domain Controllers Policy")

    $Gpos = switch ($PSCmdlet.ParameterSetName)
    {
        'All'
        { 
            Get-GPO -All
        }
        'ById'
        { 
            Get-GPO -Guid $Id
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
                        Get-GPO -Name $n -ErrorAction Stop 
                    }
                    catch
                    { 
                        Write-Error $_.Exception.Message
                    }
                }
            }
        }
    } 

    foreach ($gpo in $Gpos)
    {
        if ($gpo.Displayname -in $ExcludedGpos)
        {
            Write-Verbose "Skipping Policy $($gpo.DisplayName)"
            continue
        }
        if ($TargetOwner)
        {
            $TargetOwnerSid = (Get-ADGroup -Identity $TargetOwner).SID
        }
        else
        {
            $TargetOwnerSid = [System.Security.Principal.SecurityIdentifier]::new("$($Domain.DomainSID.Value)-512")
        }

        $targets = @(
            @{ Type = 'AD'; Path = "AD:$($gpo.Path)" }
            @{ Type = 'SYSVOL'; Path = "Microsoft.PowerShell.Core\FileSystem::\\$($Domain.DNSRoot)\SYSVOL\$($Domain.DNSRoot)\Policies\{$($gpo.Id)}" }
        )

        foreach ($t in $targets)
        {
            $acl = Get-Acl -Path $t.Path
            $currentOwner = $acl.GetOwner([System.Security.Principal.SecurityIdentifier])

            if ($currentOwner -eq $TargetOwnerSid)
            {
                Write-Verbose "[$($gpo.DisplayName)] $($t.Type) owner already $TargetOwnerSid, skipping"
                continue
            }

            if ($PSCmdlet.ShouldProcess("$($gpo.DisplayName) ($($t.Type))", "Change owner from $currentOwner to $TargetOwnerSid"))
            {
                $acl.SetOwner($TargetOwnerSid)
                Set-Acl -Path $t.Path -AclObject $acl -Confirm:$false
                Write-Verbose "[$($gpo.DisplayName)] $($t.Type) owner set to $TargetOwnerSid"
            }
        }
    }
}

