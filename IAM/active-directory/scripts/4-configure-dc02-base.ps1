# Base server configuration for DC02
# Run locally on the server before joining the domain.

# Rename the server
Rename-Computer -NewName "DC02" -Restart:$false

# Configure static IP
New-NetIPAddress -InterfaceAlias "Ethernet" `
    -IPAddress "10.20.10.10" `
    -PrefixLength 24 `
    -DefaultGateway "10.20.10.1"

# Point DNS at DC01 so DC02 can locate the existing domain
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "10.10.10.10"

# No manual NTP config for dc02, it will get its time from the domain after joining

# Install all available Windows Updates
Install-Module PSWindowsUpdate -Force -Scope AllUsers
Import-Module PSWindowsUpdate
Get-WindowsUpdate -Install -AcceptAll -AutoReboot