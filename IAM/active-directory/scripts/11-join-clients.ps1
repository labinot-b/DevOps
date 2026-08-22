# Join a Windows client to the domain, landing directly in the
# Workstations OU (not the default Computers container).
# Run locally on each client machine (PC-HQ-01, PC-BR-01).

$domainCred = Get-Credential -Message "Enter domain admin credentials"

Add-Computer -DomainName "ad.company.com" `
    -OUPath "OU=Workstations,DC=ad,DC=company,DC=com" `
    -Credential $domainCred `
    -Restart