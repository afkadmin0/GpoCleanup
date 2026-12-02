function Get-GpoTrusteeType
{
    [CmdletBinding()]
    [OutputType([string])]
    param(
        [Parameter(Mandatory)]
        [string]$Sid
    )

    $adObject = Get-ADObject -Filter "objectSid -eq '$Sid'"

    switch ($adObject.ObjectClass)
    {
        'user' { 'User' }
        'computer' { 'Computer' }
        'group' { 'Group' }
        # Managed service accounts are derived from the computer class
        'msDS-ManagedServiceAccount' { 'Computer' }
        'msDS-GroupManagedServiceAccount' { 'Computer' }
    }
}
