# Install AD DS role and promote DC01 to the first
# Domain Controller, creating the ad.company.com forest.
# Run locally on DC01.

# Install the AD DS role
Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

# Promote to a Domain Controller, creating a new forest
Install-ADDSForest `
    -DomainName "ad.company.com" `
    -DomainNetbiosName "AD" `
    -ForestMode "WinThreshold" `
    -DomainMode "WinThreshold" `
    -InstallDns:$true `
    -SafeModeAdministratorPassword (Read-Host -AsSecureString "Enter DSRM password") `
    -NoRebootOnCompletion:$false `
    -Force:$true

# Note: server reboots automatically to complete promotion.
# After reboot, update DNS client settings to point to itself:
#   Set-DnsClientServerAddress -InterfaceAlias "Ethernet" -ServerAddresses "10.10.10.10"