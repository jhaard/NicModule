# Utils

#Create new instance of NicSettings.
function New-NicAdapter {
    param([string]$InterfaceAlias)
    return [NicSettings]::new($InterfaceAlias)
}

# Menu choice
function Get-MenuChoice {
    param(
        [NicSettings]$Adapter
    )
    do {
        Write-Host "`n1 - Change IP-settings" -ForegroundColor DarkGreen
        Write-Host "2 - Reset to DHCP" -ForegroundColor DarkGreen
        Write-Host "3 - Set DNS" -ForegroundColor DarkGreen
        Write-Host "4 - Print current settings" -ForegroundColor DarkGreen
        $menuChoice = Read-Host "`nWhat do you want to do?"
        $validMenu = $true

        switch ($menuChoice) {
            "1" {
                $ip = Read-Host "IP-address"
                $mask = Read-Host "Subnet mask"
                $gateway = Read-Host "Gateway"
                $Adapter.SetIPSettings($ip, $mask, $gateway)
            }
            "2" {
                $Adapter.SetDhcp()
            }
            "3" {
                $dns1 = Read-Host "DNS 1:"
                $dns2 = Read-Host "DNS 2:"
                $Adapter.SetDns($dns1, $dns2)
            }
            "4" {
                $Adapter.PrintSettings()
            }
            default {
                Write-Host "Ogiltigt val, försök igen!" -ForegroundColor Red
                $validMenu = $false
            }
        }
    } while (-not $validMenu)

}