function Get-GpoOwner
{
    param (
        [Parameter(Mandatory = $false, ParameterSetName = "ByName")]
        [string]$GpoName,
        [Parameter(Mandatory = $false, ParameterSetName = "ById")]
        [string]$GpoId,
        [Parameter(Mandatory = $false, ParameterSetName = "All")]
        [switch]$All
    )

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

    foreach ($Gpo in $Gpos)
    {
        [PSCustomObject]@{
            Name  = $Gpo.DisplayName
            Id    = $Gpo.Id
            Owner = $Gpo.Owner
        }
    }
}