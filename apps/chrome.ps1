<#
.Synopsis
   Chrome (offline)
.EXAMPLE
   .\chrome.ps1 -Lang "en"
.EXAMPLE
   .\chrome.ps1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang = "en",

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   & "${Ext}\Install.ps1" -Name "Chrome" -Path "${PSScriptRoot}\Chrome\Chrome.exe" -Args "/silent /install" -Clean:$false
   #& "${Ext}\Install.ps1" -Name "Chrome" -Path "${Env:SystemRoot}\System32\msiexec.exe" -Args "/i ${PSScriptRoot}\Chrome\Chrome.msi /qn ALLUSERS=1 INSTALLLANGUAGE=ru" -Clean:$false
   #Copy-Item "${PSScriptRoot}\Chrome\master_preferences_${Lang}" "${Env:ProgramFiles}\Google\Chrome\Application\master_preferences" -Force


   @("gupdate", "gupdatem") | ForEach-Object {
      $service = Get-Service -Name "$_" -ErrorAction SilentlyContinue
         if ($service -ne $null) {
            $service | Stop-Service -Force | Out-Null
            $service | Set-Service -StartupType Disabled | Out-Null
         }
   }

   $schedtasks = Get-ScheduledTask -TaskPath "\" -TaskName "GoogleUpdateTaskMachine*" -ErrorAction SilentlyContinue
   if ($schedtasks -ne $null) {
      $schedtasks | Stop-ScheduledTask | Out-Null
      $schedtasks | Disable-ScheduledTask | Out-Null
   }

   @("Registry::HKEY_LOCAL_MACHINE\system\currentcontrolset\services\gupdate",
   "Registry::HKEY_LOCAL_MACHINE\system\currentcontrolset\services\gupdatem") | ForEach-Object { New-Item -Path "$_" -Force -ErrorAction SilentlyContinue | Out-Null }

   New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\system\currentcontrolset\services\gupdate" -Name "DelayedAutostart" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\system\currentcontrolset\services\gupdate" -Name "Start" -PropertyType DWord -Value 4 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\system\currentcontrolset\services\gupdatem" -Name "DelayedAutostart" -PropertyType DWord -Value 0 -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\system\currentcontrolset\services\gupdatem" -Name "Start" -PropertyType DWord -Value 4 -Force | Out-Null

   $config_dir = "${Env:LocalAppData}\Google\Chrome"
   Remove-Item -Path "${config_dir}\User Data" -Force -Recurse -ErrorAction SilentlyContinue
   Expand-Archive -Path "${PSScriptRoot}\Chrome\Profile.zip" -DestinationPath "${config_dir}" -Force -ErrorAction Stop

   # Start-Process -Filepath "${Env:ProgramFiles}\Google\Chrome\Application\chrome.exe" -WorkingDirectory "${Env:ProgramFiles}\Google\Chrome\Application" -ErrorAction Stop
   # Start-Sleep -Seconds 5
   # Stop-Process -Name "chrome" -Force -ErrorAction SilentlyContinue

   if ("${lang}" -eq "ru") {
      Set-Content -Path "${config_dir}\User Data\Local State" (Get-Content "${config_dir}\User Data\Local State" -Raw).Replace('{"app_locale":"en-US"}','{"app_locale":"ru"}') -Force | Out-Null
   }
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }