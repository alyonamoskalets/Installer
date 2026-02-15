<#
.Synopsis
   Anydesk
.EXAMPLE
   .\anydesk.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang, #unused, just placeholder

  [Parameter(Mandatory=$false)]
  [string]$Path = "C:\temp",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"  
)

Write-Host "INFO: Downloading Anydesk..." -Foreground Magenta
try {
   New-Item -ItemType Directory -Path "${Path}" -Force | Out-Null
   Invoke-WebRequest -UserAgent "Wget" -Uri "https://download.anydesk.com/AnyDesk.exe" -OutFile "${Path}\AnyDesk.exe"
   & "${Ext}\Create_shortcut.ps1" -Path "${Env:PUBLIC}\Desktop\Anydesk.lnk" -TargetPath "${Path}\AnyDesk.exe"
}
catch { Write-Host "ERROR: Cannot download Anydesk." -Foreground Red }