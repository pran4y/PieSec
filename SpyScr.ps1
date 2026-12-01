
$ErrorActionPreference = "Stop"
$Marker = "Crowdstrike-TEST-The-Detection-" + [guid]::NewGuid().ToString()
$Timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
$Report = Join-Path ([Environment]::GetFolderPath("Desktop")) "Systeminfo_$Timestamp.txt"

"Detection Marker: $Marker" | Out-File $Report
"Execution Time: $(Get-Date -Format o)" | Out-File $Report -Append
"===== SYSTEM INFORMATION =====" | Out-File $Report -Append
Get-ComputerInfo |Select-Object CsName,CsDNSHostName,CsDomain,CsUserName,LogonServer,WindowsProductName,OsBuildNumber,OsHotFixes,BiosSerialNumber,CsModel,CsSystemSKUNumber | Out-String -Width 200 | Out-File $Report -Append
Get-CimInstance Win32_Processor | Select-Object Name, NumberOfCores | Format-Table -HideTableHeaders | Out-String -Width 200 | Out-File $Report -Append
Get-CimInstance Win32_OperatingSystem | ForEach-Object { "Free RAM: $([math]::Round($_.FreePhysicalMemory / 1MB, 2)) GB" } | Out-File $Report -Append
Get-NetIPConfiguration | ForEach-Object { "Interface: $($_.InterfaceAlias) | IPv4: $(($_.IPv4Address.IPAddress) -join ', ')" } | Out-File $Report -Append
Get-CimInstance Win32_LogicalDisk -Filter "DriveType=3" | ForEach-Object { "$($_.DeviceID) | Free: $([math]::Round($_.FreeSpace / 1GB, 2)) GB" } | Out-File $Report -Append

"`n===== Documents FOLDER =====" | Out-File $Report -Append
Get-ChildItem "$env:USERPROFILE\Documents" -File -ErrorAction SilentlyContinue |
ForEach-Object {
    "{0} | {1:N2} MB | Modified: {2}" -f $_.Name, ($_.Length / 1MB), $_.LastWriteTime
} | Out-File $Report -Append


 