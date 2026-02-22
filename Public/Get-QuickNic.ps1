<#
    .SYNOPSIS
        QUICK-NIC v. 1.0.0
        Quick CLI for changing IPv4-settings on a Network Interface Card.

    .DESCRIPTION
        Listing available adapters and lets the user chose one of these.
        The user can configure IPv4-settings for selected adapter with a few options 
        via a simple cmdlet. Useful if you need to change a lot to skip the normal
        interface way of changing.

    .EXAMPLE
        Get-QuickNic

    .NOTES
        Require administrator rights.

#>
function Get-QuickNic {
    [CmdletBinding()]
    param()

    $line = "-" * 120
    Write-Host $line
    Write-Host "QuickNIC-IP-change v. 1.0.0" -ForegroundColor Cyan
    Write-Host $line

    # Get all adapters
    $adapters = @(Get-NetAdapter)

    Write-Host "Available adapters:" -ForegroundColor Cyan
    for ($i = 0; $i -lt $adapters.Count; $i++) {
        Write-Host "  [$i] $($adapters[$i].Name) - $($adapters[$i].InterfaceDescription)" -ForegroundColor White
    }

    $adapter = $null

    # Adapter choice
    do {
        $choice = Read-Host "Choose adapter number: "

        if ($choice -match '^\d+$' -and [int]$choice -lt $adapters.Count) {
            $selectedAdapter = $adapters[[int]$choice].Name

            if ($null -eq $adapter) {
                $adapter = New-NicAdapter -InterfaceAlias $selectedAdapter
            }
            $validChoice = $true
        }
        else {
            Write-Host "Choise not valid, try again: " -ForegroundColor Red
            $validChoice = $false
        }
    } while (-not $validChoice)

    Write-Host $line
    Write-Host "Your current settings"
    Write-Host $line
    $adapter.PrintSettings()

    # Choose in the menu
    Get-MenuChoice -Adapter $adapter

}