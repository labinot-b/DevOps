# Create baseline security groups in the Groups OU
# Run on DC01 (or any DC with AD DS management tools installed).

Import-Module ActiveDirectory

$groupsOU = "OU=Groups,DC=ad,DC=company,DC=com"

$groups = @(
    "IT-Users",
    "IT-Admins",
    "HR-Users",
    "Finance-Users",
    "Sales-Users",
    "VPN-Users"
)

foreach ($group in $groups) {
    New-ADGroup -Name $group `
        -GroupScope Global `
        -GroupCategory Security `
        -Path $groupsOU
}