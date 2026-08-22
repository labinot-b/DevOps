# Join DC02 to the existing domain, install AD DS, and promote it
# as a second Domain Controller (Global Catalog) at the Branch site.
# Run locally on DC02.

$domainCred = Get-Credential -Message "Enter domain admin credentials"

Install-WindowsFeature -Name AD-Domain-Services -IncludeManagementTools

Install-ADDSDomainController `
    -DomainName "ad.company.com" `
    -Credential $domainCred `
    -SiteName "Branch-Site" `
    -InstallDns:$true `
    -GlobalCatalog:$true `
    -SafeModeAdministratorPassword (Read-Host -AsSecureString "Enter DSRM password") `
    -NoRebootOnCompletion:$false `
    -Force:$true