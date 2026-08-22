# Configure AD Sites and Subnets per docs/architecture.md
# Run on DC01 (or any DC with AD DS management tools installed).

Import-Module ActiveDirectory

# Rename the default site to HQ-Site
Rename-ADObject -Identity "CN=Default-First-Site-Name,CN=Sites,CN=Configuration,DC=ad,DC=company,DC=com" -NewName "HQ-Site"

# Create Branch-Site
New-ADReplicationSite -Name "Branch-Site"

# Create subnets and associate with sites
New-ADReplicationSubnet -Name "10.10.10.0/24" -Site "HQ-Site"
New-ADReplicationSubnet -Name "10.20.10.0/24" -Site "Branch-Site"

# Move DC02 into Branch-Site
Move-ADDirectoryServer -Identity "DC02" -Site "Branch-Site"