function Get-GpoDelegations
{
    [CmdletBinding(DefaultParameterSetName = 'ByName')]
    [OutputType([pscustomobject])]
    param(
        [Parameter(Mandatory, Position = 0, ParameterSetName = 'ByName', ValueFromPipeline)]
        [string[]]$Name,

        [Parameter(Mandatory, ParameterSetName = 'ById', ValueFromPipelineByPropertyName)]
        [Alias('Guid')]
        [guid]$Id,

        [Parameter(Mandatory, ParameterSetName = 'All')]
        [switch]$All
    )

    $gpos = switch ($PSCmdlet.ParameterSetName)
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

    foreach ($gpo in $gpos)
    {
        foreach ($perm in Get-GPPermission -Guid $gpo.Id -All)
        {
            [pscustomobject]@{
                PSTypeName  = 'GpoPermission'
                PolicyName  = $gpo.DisplayName
                PolicyId    = $gpo.Id
                Trustee     = $perm.Trustee.Name
                Domain      = $perm.Trustee.Domain
                TrusteeType = $perm.Trustee.SidType
                Sid         = $perm.Trustee.Sid
                Permission  = $perm.Permission
                Inherited   = $perm.Inherited
                Denied      = $perm.Denied
            }
        }
    }
}