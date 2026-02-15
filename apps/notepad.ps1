<#
.Synopsis
   Notepad
.EXAMPLE
   .\notepad.ps1 -Lang "en"
.EXAMPLE
   .\notepad.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "Notepad++" -Path "${PSScriptRoot}\Notepad++\npp.exe" -Args "/S"

   if ("${Lang}" -eq "ru") {
      Copy-Item -Path "${PSScriptRoot}\Notepad++\ru\russian.xml" -Destination "${Env:ProgramFiles}\Notepad++\localization\russian.xml" -Force | Out-Null
      Copy-Item -Path "${PSScriptRoot}\Notepad++\ru\russian.xml" -Destination "${Env:AppData}\Notepad++\nativeLang.xml" -Force | Out-Null
   }
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }