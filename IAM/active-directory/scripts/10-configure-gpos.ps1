# Create and configure baseline GPOs
# Run on DC01 (or any DC with GroupPolicy management tools installed).

Import-Module GroupPolicy

$domainDN = "DC=ad,DC=company,DC=com"

# --- Baseline-Security-Policy (linked at domain root) ---
New-GPO -Name "Baseline-Security-Policy" | New-GPLink -Target $domainDN

Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKLM\System\CurrentControlSet\Control\Lsa" -ValueName "MinimumPasswordLength" -Type DWord -Value 12
Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKLM\System\CurrentControlSet\Control\Lsa" -ValueName "PasswordComplexity" -Type DWord -Value 1
Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" -ValueName "LockoutThreshold" -Type DWord -Value 5
Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKLM\SYSTEM\CurrentControlSet\Services\Netlogon\Parameters" -ValueName "LockoutDuration" -Type DWord -Value 15
Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKCU\Control Panel\Desktop" -ValueName "ScreenSaveTimeOut" -Type String -Value "600"
Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKLM\SOFTWARE\Policies\Microsoft\WindowsFirewall\StandardProfile" -ValueName "EnableFirewall" -Type DWord -Value 1
Set-GPRegistryValue -Name "Baseline-Security-Policy" -Key "HKLM\SOFTWARE\Policies\Microsoft\Windows Defender" -ValueName "DisableAntiSpyware" -Type DWord -Value 0

# --- IT-Admin-Restrictions (linked to IT OU) ---
New-GPO -Name "IT-Admin-Restrictions" | New-GPLink -Target "OU=IT,OU=Users,$domainDN"

Set-GPRegistryValue -Name "IT-Admin-Restrictions" -Key "HKLM\System\CurrentControlSet\Control\Lsa" -ValueName "MinimumPasswordLength" -Type DWord -Value 16
Set-GPRegistryValue -Name "IT-Admin-Restrictions" -Key "HKCU\Control Panel\Desktop" -ValueName "ScreenSaveTimeOut" -Type String -Value "300"
Set-GPRegistryValue -Name "IT-Admin-Restrictions" -Key "HKLM\SOFTWARE\Policies\Microsoft\Windows\RemovableStorageDevices" -ValueName "Deny_All" -Type DWord -Value 1

# --- Audit-Policy (linked at domain root) ---
New-GPO -Name "Audit-Policy" | New-GPLink -Target $domainDN

# Audit policy settings are typically configured via auditpol.exe rather
# than registry keys — applied here via a GPO startup script or
# advanced audit configuration, noted for manual configuration:
#   Logon Events: Success, Failure
#   Account Management: Success, Failure
#   Privilege Use: Failure