<#
.Synopsis
   OnlyOffice
.EXAMPLE
   .\onlyoffice.ps1 -Lang "en"
.EXAMPLE
   .\onlyoffice.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   $filename = "${PSScriptRoot}\OnlyOffice\OnlyOffice.exe"
   if (-not (Test-Path "${filename}")) {
      Invoke-WebRequest -UserAgent "Wget" -Uri "https://github.com/ONLYOFFICE/DesktopEditors/releases/latest/download/DesktopEditors_x64.exe" -OutFile "${filename}"
   }
   & "${Ext}\Install.ps1" -Name "OnlyOffice" -Path "${filename}" -Args "/VERYSILENT /NORESTART" -Clean:$false

   New-Item -ItemType Directory -Path "${Env:LocalAppData}\ONLYOFFICE" -Force | Out-Null
   New-Item -ItemType Directory -Path "${Env:LocalAppData}\ONLYOFFICE\DesktopEditors" -Force | Out-Null
   New-Item -ItemType Directory -Path "${Env:LocalAppData}\ONLYOFFICE\DesktopEditors\data" -Force | Out-Null
   New-Item -ItemType File -Path "${Env:LocalAppData}\ONLYOFFICE\DesktopEditors\data\settings.xml" -Force | Out-Null
   Set-Content -Path "${Env:LocalAppData}\ONLYOFFICE\DesktopEditors\data\settings.xml" "<Settings><disable-gpu>1</disable-gpu><spell-check-input-mode>0</spell-check-input-mode><system-scale>1</system-scale></Settings>" -Force | Out-Null

   if ("${Lang}" -eq "en") { Set-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\ONLYOFFICE\DesktopEditors" -Name "locale" -Value "en-US" -Type String }
   if ("${Lang}" -eq "ru") { Set-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\ONLYOFFICE\DesktopEditors" -Name "locale" -Value "ru-RU" -Type String }

   $service = Get-Service -Name "ONLYOFFICE Update Service" -ErrorAction SilentlyContinue
   if ($service -ne $null) {
      $service | Stop-Service -Force | Out-Null
      $service | Set-Service -StartupType Disabled | Out-Null
   }
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }