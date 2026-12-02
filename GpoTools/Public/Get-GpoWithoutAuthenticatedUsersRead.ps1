function Get-GpoWithoutAuthenticatedUsersRead
{
    [CmdletBinding()]
    [OutputType([pscustomobject])]
    param()

    Get-GpoDelegations -All | Group-Object -Property PolicyId | Where-Object { -not ($_.Group | Where-Object { $_.Sid.Value -eq 'S-1-5-11' -and -not $_.Denied }) } | ForEach-Object {
        [pscustomobject]@{
            PolicyName = $_.Group[0].PolicyName
            PolicyId   = $_.Group[0].PolicyId
        }
    }
}
