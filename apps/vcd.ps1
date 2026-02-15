<#
.Synopsis
   Virtual CloneDrive (NOTE: Russian language needs regional settings applied first!)
.EXAMPLE
   .\vcd.ps1 -Lang "en"
.EXAMPLE
   .\vcd.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try { #name?
   Invoke-WebRequest -UserAgent "Wget" -Uri "https://www.elby.ch/download/SetupVCD.exe" -OutFile "${PSScriptRoot}\VirtualCloneDrive\vcd.exe"
   & "${Ext}\Install.ps1" -Name "VirtualCloneDrive" -Path "${PSScriptRoot}\VirtualCloneDrive\vcd.exe" -Args "/S"
   if ((Get-Process -Name "VCDDaemon").Id -eq $null) { throw "ERROR: Cannot install Virtual CloneDrive" }

   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes" -Force | Out-Null
   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "VCDDriveMask" -PropertyType DWord -Value 8 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "NumberOfDrives" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "VirtualSheep" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "EjectUnmounts" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "KeepHistory" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "AutoMount" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "bufferedIO2" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "ShowTrayIcon" -PropertyType DWord -Value 1 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive" -Name "ShowTrayIcon" -PropertyType DWord -Value 1 -Force | Out-Null
   
   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive\Settings" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Elaborate Bytes\VirtualCloneDrive\Settings" -Name "LocaleName" -PropertyType String -Value "$($Lang.ToUpper())" -Force | Out-Null
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }