# Create example users and assign them to OUs and groups
# Run on DC01 (or any DC with AD DS management tools installed).

Import-Module ActiveDirectory

$domainDN = "DC=ad,DC=company,DC=com"
$initialPassword = Read-Host -AsSecureString "Enter initial password for new user accounts"

$users = @(
    @{ Name = "john.smith";   OU = "IT";      Groups = @("IT-Users","VPN-Users") }
    @{ Name = "admin.jsmith"; OU = "IT";      Groups = @("IT-Admins") }
    @{ Name = "priya.patel";  OU = "IT";      Groups = @("IT-Users") }
    @{ Name = "sarah.jones";  OU = "HR";      Groups = @("HR-Users") }
    @{ Name = "james.wilson"; OU = "HR";      Groups = @("HR-Users") }
    @{ Name = "mike.brown";   OU = "Finance"; Groups = @("Finance-Users") }
    @{ Name = "emma.clark";   OU = "Finance"; Groups = @("Finance-Users","VPN-Users") }
    @{ Name = "david.lee";    OU = "Finance"; Groups = @("Finance-Users") }
    @{ Name = "lisa.davis";   OU = "Sales";   Groups = @("Sales-Users") }
    @{ Name = "ryan.taylor";  OU = "Sales";   Groups = @("Sales-Users") }
    @{ Name = "olivia.moore"; OU = "Sales";   Groups = @("Sales-Users","VPN-Users") }
    @{ Name = "daniel.white"; OU = "Sales";   Groups = @("Sales-Users") }
)

foreach ($u in $users) {
    $path = "OU=$($u.OU),OU=Users,$domainDN"

    New-ADUser -Name $u.Name `
        -SamAccountName $u.Name `
        -UserPrincipalName "$($u.Name)@ad.company.com" `
        -Path $path `
        -AccountPassword $initialPassword `
        -Enabled $true `
        -ChangePasswordAtLogon $true

    foreach ($group in $u.Groups) {
        Add-ADGroupMember -Identity $group -Members $u.Name
    }
}