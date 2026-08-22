# Schedule daily System State backup
# Run on DC01 and DC02 (each DC backs up its own System State).

Install-WindowsFeature Windows-Server-Backup -IncludeManagementTools

# Schedule a daily System State backup to a dedicated backup volume/drive
wbadmin enable backup `
    -addtarget:E: `
    -schedule:23:00 `
    -systemstate `
    -quiet