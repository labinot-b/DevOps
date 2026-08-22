# Create the OU structure for ad.company.com
# Run on DC01 (or any DC with AD DS management tools installed).

Import-Module ActiveDirectory

$domainDN = "DC=ad,DC=company,DC=com"

# Top-level OUs
New-ADOrganizationalUnit -Name "Users" -Path $domainDN
New-ADOrganizationalUnit -Name "Workstations" -Path $domainDN
New-ADOrganizationalUnit -Name "Servers" -Path $domainDN
New-ADOrganizationalUnit -Name "Groups" -Path $domainDN

# Department OUs under Users
New-ADOrganizationalUnit -Name "IT" -Path "OU=Users,$domainDN"
New-ADOrganizationalUnit -Name "HR" -Path "OU=Users,$domainDN"
New-ADOrganizationalUnit -Name "Finance" -Path "OU=Users,$domainDN"
New-ADOrganizationalUnit -Name "Sales" -Path "OU=Users,$domainDN"

# Sub-OUs under Servers
New-ADOrganizationalUnit -Name "Windows" -Path "OU=Servers,$domainDN"
New-ADOrganizationalUnit -Name "Application" -Path "OU=Servers,$domainDN"