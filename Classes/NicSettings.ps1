class NicSettings {
    [string]$InterfaceAlias
    [string]$IPAddress
    [string]$SubnetMask
    [string]$Gateway
    [string[]]$DNS

    NetworkAdapter([string]$interfaceAlias) {
        $this.InterfaceAlias = $interfaceAlias
    
        $interface = Get-NetIPInterface -InterfaceAlias $this.InterfaceAlias -AddressFamily IPv4
    
        if ($interface.Dhcp -eq "Enabled") {
            Write-Host "DHCP is activated on $($this.InterfaceAlias)"
        }
        else {
            $this.LoadCurrentSettings()
        }
    }

    hidden [void] LoadCurrentSettings() {
        $ip = Get-NetIPAddress -InterfaceAlias $this.InterfaceAlias -AddressFamily IPv4 -ErrorAction SilentlyContinue
        $route = Get-NetRoute -InterfaceAlias $this.InterfaceAlias -DestinationPrefix "0.0.0.0/0" -ErrorAction SilentlyContinue
        $dnsValue = Get-DnsClientServerAddress -InterfaceAlias $this.InterfaceAlias -AddressFamily IPv4 -ErrorAction SilentlyContinue

        $this.IPAddress = $ip.IPAddress
        $this.SubnetMask = $this.ConvertPrefixToMask($ip.PrefixLength)
        $this.Gateway = $route.NextHop
        $this.DNS = $dnsValue.ServerAddresses
    }

    hidden [string] ConvertPrefixToMask([int]$prefix) {
        $bits = ("1" * $prefix).PadRight(32, "0")
        $bytes = for ($i = 0; $i -lt 32; $i += 8) {
            [Convert]::ToInt32($bits.Substring($i, 8), 2)
        }
        return $bytes -join "."
    }

    hidden [int] ConvertMaskToPrefix([string]$mask) {
        return ([Convert]::ToString(([IPAddress]$mask).Address, 2) -replace "0").Length
    }

    [void] SetIPSettings([string]$ipAddress, [string]$subnetMask, [string]$gateway) {
        $prefix = $this.ConvertMaskToPrefix($subnetMask)

        Remove-NetIPAddress -InterfaceAlias $this.InterfaceAlias -Confirm:$false -ErrorAction SilentlyContinue
        Remove-NetRoute -InterfaceAlias $this.InterfaceAlias -Confirm:$false -ErrorAction SilentlyContinue
        New-NetIPAddress -InterfaceAlias $this.InterfaceAlias -IPAddress $ipAddress -PrefixLength $prefix -DefaultGateway $gateway
        
        $this.IPAddress = $ipAddress
        $this.SubnetMask = $subnetMask
        $this.Gateway = $gateway
    }

    [void] SetDns([string]$primaryDns, [string]$secondaryDns) {
        Set-DnsClientServerAddress -InterfaceAlias $this.InterfaceAlias -ServerAddresses ($primaryDns, $secondaryDns)
    
        $this.DNS = @($primaryDns, $secondaryDns)
    
        Write-Host "Updated DNS... Primary: $primaryDns, Secondary: $secondaryDns"
    }

    [void] SetDhcp() {
        Set-NetIPInterface -InterfaceAlias $this.InterfaceAlias -Dhcp Enabled
        Set-DnsClientServerAddress -InterfaceAlias $this.InterfaceAlias -ResetServerAddresses

        $this.IPAddress = $null
        $this.SubnetMask = $null
        $this.Gateway = $null
        $this.DNS = $null
        $this.IsDhcp = $true

        Write-Host "DHCP activated on $($this.InterfaceAlias), all static IP-settings removed"
    }

    hidden [void] PrintWithColor([string]$label, [string]$value) {
        Write-Host $label -ForegroundColor DarkGreen -NoNewline
        Write-Host $value -ForegroundColor White
    }

    [void] PrintSettings() {
        $line = "=" * 120 
        Write-Host $line -ForegroundColor DarkGray
        $this.PrintWithColor("IPv4-Settings", "")
        Write-Host $line -ForegroundColor DarkGray
        $this.printWithColor("Network adapter:    $($this.InterfaceAlias)")
        $this.printWithColor("IP:                 $($this.IPAddress)")
        $this.printWithColor("Subnet mask:        $($this.SubnetMask)")
        $this.printWithColor("Gateway:            $($this.Gateway)")
        $this.printWithColor("Primary DNS:        $($this.DNS[0])")
        $this.printWithColor("Secondary DNS:      $($this.DNS[1])")
        Write-Host $line -ForegroundColor DarkGray
    }
}