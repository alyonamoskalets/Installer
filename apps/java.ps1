<#
.Synopsis
   Java (offline)
.EXAMPLE
   .\java.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang, #unused, just placeholder

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try{
   & "${Ext}\Install.ps1" -Name "Java" -Path "${PSScriptRoot}\Java\Java.exe" -Args "/s"

   Stop-Process -Name "jucheck" -Force -ErrorAction SilentlyContinue
   Stop-Process -Name "jusched" -Force -ErrorAction SilentlyContinue

   New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\JavaSoft" -Force | Out-Null
   New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\JavaSoft\Java Update\Policy" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\JavaSoft\Java Update\Policy" -Name "EnableJavaUpdate" -PropertyType DWord -Value 0 -Force | Out-Null
   New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\JavaSoft" -Force | Out-Null
   New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\JavaSoft\Java Update" -Force | Out-Null
   New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\WOW6432Node\JavaSoft\Java Update\Policy" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\JavaSoft\Java Update\Policy" -Name "EnableJavaUpdate" -PropertyType DWord -Value 0 -Force | Out-Null
   Get-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\Software\Wow6432Node\Microsoft\Windows\CurrentVersion\Run" -Name "SunJavaUpdateSched" -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }