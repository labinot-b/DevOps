#Base server configuration for DC01
# Run locally on the server before installing any AD DS role.

# Rename the server
Rename-Computer -NewName "DC01" -Restart:$false

# Configure static IP
New-NetIPAddress -InterfaceAlias "Ethernet" `
    -IPAddress "10.10.10.10" `
    -PrefixLength 24 `
    -DefaultGateway "10.10.10.1"

# Set DNS temporarily to gateway/public resolver
# (will be reconfigured once DC01 becomes its own DNS server in Step 5-6)
Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "10.10.10.1"

# Configure NTP time sync against an external source
w32tm /config /manualpeerlist:"time.windows.com" /syncfromflags:manual /reliable:yes /update
Restart-Service w32time

# Install all available Windows Updates
Install-Module PSWindowsUpdate -Force -Scope AllUsers
Import-Module PSWindowsUpdate
Get-WindowsUpdate -Install -AcceptAll -AutoReboot