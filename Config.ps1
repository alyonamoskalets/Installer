<#
.Synopsis
   Performs initial setup for a brand new OS Windows
.EXAMPLE
   .\Config.ps1
#>

#Variables
if ([int](Get-ItemProperty "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber -ge 22000) { $win_version = "11" } else { $win_version = "10" }
$settings = (Get-Content "settings.json" | ConvertFrom-Json)
$modules_dir = ($settings.Paths.WorkingDirectory.Modules).Replace("/","\")
$regional_dir = ($settings.Paths.WorkingDirectory.Regional).Replace("/","\")
$config = (Get-Content "config.win${win_version}.json" | ConvertFrom-Json)
$region = $config.region
$services_list = $config.services.disabled

#Check admin rights
& "${modules_dir}\Check_admin_rights.ps1"
if ($? -eq $false) { exit 1 }

##########
Write-Host "INFO: Disabling UAC (temporary)..." -Foreground Magenta #NOTE: will be enabled again after all apps installed
Set-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Value 0 -Type DWord | Out-Null

##########
Write-Host "INFO: Configuring system restore points..." -Foreground Magenta
Enable-ComputerRestore -Drive "${Env:SystemDrive}\"
Set-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion\SystemRestore" -Name "SystemRestorePointCreationFrequency" -Value 0 -Type DWord | Out-Null
vssadmin Resize ShadowStorage /For=${Env:SystemDrive} /On=${Env:SystemDrive} /MaxSize="10GB" | Out-Null

##########
Write-Host "INFO: Creating a system restore point..." -Foreground Magenta
vssadmin delete shadows /all /Quiet | Out-Null
Checkpoint-Computer -Description "Clean_system" -RestorePointType "MODIFY_SETTINGS"

##########
Write-Host "INFO: Configuring Windows Defender..." -Foreground Magenta
Set-MpPreference -DisableRealtimeMonitoring $True
Set-MpPreference -MAPSReporting Disabled
Set-MpPreference -DisableBehaviorMonitoring $True
Set-MpPreference -DisableRemovableDriveScanning $True
Add-MpPreference -ExclusionPath "${Env:ProgramFiles}"
Add-MpPreference -ExclusionPath "${Env:ProgramFiles(x86)}"

@("Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection",
"Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost",
"Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Siuf\Rules") | ForEach-Object { New-Item -Path "$_" -Force -ErrorAction SilentlyContinue | Out-Null }

New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Name "SmartScreenEnabled" -PropertyType String -Value "Off" -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Real-Time Protection" -Name "DisableRealtimeMonitoring" -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AppHost" -Name "EnableWebContentEvaluation" -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows Defender\Spynet" -Name "SubmitSamplesConsent" -PropertyType DWord -Value 2 -Force | Out-Null

$schedtasks = Get-ScheduledTask -TaskPath "\Microsoft\Windows\Windows Defender\" -TaskName "Windows Defender*" -ErrorAction SilentlyContinue
if ($schedtasks -ne $null) {
   $schedtasks | Stop-ScheduledTask | Out-Null
   $schedtasks | Disable-ScheduledTask | Out-Null
}

##########
Write-Host "INFO: Disabling telemetry..." -Foreground Magenta
@("Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Input\TIPC",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\InputPersonalization",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Personalization\Settings",
"Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Speech_OneCore",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Speech_OneCore\Settings",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Speech_OneCore\Settings\VoiceActivation",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps",
"Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings",
"Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\RemovalTools\MpGears",
"Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\MRT",
"Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Siuf\Rules") | ForEach-Object { New-Item -Path "$_" -Force | Out-Null }

New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\AdvertisingInfo" -Name "Enabled" -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\Control Panel\International\User Profile" -Name "HttpAcceptLanguageOptOut" -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Input\TIPC" -Name "Enabled" -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Start_TrackProgs" -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\CapabilityAccessManager\ConsentStore\appDiagnostics" -Name "Value" -Value "Deny" -PropertyType String -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\InputPersonalization" -Name "RestrictImplicitTextCollection" -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Personalization\Settings" -Name "AcceptedPrivacyPolicy" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" -Name "PublishUserActivities" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\System" -Name "EnableActivityFeed" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps" -Name "AgentActivationEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Speech_OneCore\Settings\VoiceActivation\UserPreferenceForAllApps" -Name "AgentActivationOnLockScreenEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "ConnectedSearchSafeSearch" -Value 3 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\Windows Search" -Name "AllowCloudSearch" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsDeviceSearchHistoryEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsMSACloudSearchEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "IsAADCloudSearchEnabled" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Windows\CurrentVersion\SearchSettings" -Name "SafeSearchMode" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\RemovalTools\MpGears" -Name "HeartbeatTrackingIndex" -Value 0 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\RemovalTools\MpGears" -Name "SpyNetReportingLocation" -Value "" -PropertyType String -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\MRT" -Name "DontOfferThroughWUAU" -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\MRT" -Name "DontReportInfectionInformation" -Value 1 -PropertyType DWord -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Microsoft\Siuf\Rules" -Name "NumberOfSIUFInPeriod" -Value 0 -PropertyType DWord -Force | Out-Null

##########
Write-Host "INFO: Configuring firewall..." -Foreground Magenta
Set-NetFirewallRule -DisplayGroup "Network Discovery" -Enabled True | Out-Null
Set-NetFirewallRule -DisplayGroup "File and Printer Sharing" -Enabled True | Out-Null

##########
Write-Host "INFO: Configuring Windows Explorer..." -Foreground Magenta
if ($win_version -eq "11") {
   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}" -Force | Out-Null
   New-Item -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Force | Out-Null
   New-ItemProperty -Path "Registry::HKEY_CURRENT_USER\SOFTWARE\Classes\CLSID\{86ca1aa0-34aa-4e8b-a509-50c905bae2a2}\InprocServer32" -Name "(Default)" -PropertyType String -Value "" -Force | Out-Null
}
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer\Advanced" -Name "Hidden" -PropertyType DWord -Value 1 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowFrequent" -PropertyType DWord -Value 0 -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows\CurrentVersion\Explorer" -Name "ShowRecent" -PropertyType DWord -Value 0 -Force | Out-Null

##########
Write-Host "INFO: Configuring power management..." -Foreground Magenta
#Disable USB selective suspend
powercfg /setacvalueindex scheme_current 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
powercfg /setdcvalueindex scheme_current 2a737441-1930-4402-8d77-b2bebba308a3 48e6b7a6-50f5-4782-a5d4-53bb8f07e226 0
#Set Wi-Fi adapter to maximum performance
if ((Get-CimInstance -Class Win32_ComputerSystem -Property PCSystemType).PCSystemType -eq 2) { #for laptops only
   powercfg /setdcvalueindex scheme_current 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0
   powercfg /setacvalueindex scheme_current 19cbb8fa-5279-450e-9fac-8a3d5fedd0c1 12bbebe6-58d6-4636-95bb-3217ef867c1a 0
}
#Disable HDD sleep...
powercfg -x -disk-timeout-dc 0
powercfg -x -disk-timeout-ac 0
#Disable PC sleep...
powercfg -x -standby-timeout-dc 0
powercfg -x -standby-timeout-ac 0
#Disable monitor sleep
powercfg -x -monitor-timeout-dc 0
powercfg -x -monitor-timeout-ac 0
#Enable hibernation
powercfg /hibernate on
#Disable wake timers
powercfg /setdcvalueindex scheme_current 238c9fa8-0aad-41ed-83f4-97be242c8f20 bd3b718a-0680-4d9d-8ab2-e1d2b4ac806d 0
powercfg /setacvalueindex scheme_current 238c9fa8-0aad-41ed-83f4-97be242c8f20 bd3b718a-0680-4d9d-8ab2-e1d2b4ac806d 0
#Turn off PCI link management...
powercfg /setacvalueindex 381b4222-f694-41f0-9685-ff5bb260df2e 501a4d13-42af-4429-9fd1-a8218c268e20 ee12f906-d277-404b-b6da-e5fa1a576df5 000
powercfg /setactive scheme_current

##########
Write-Host "INFO: Setting up regional standarts (${region})..." -Foreground Magenta
& "${regional_dir}\${region}.ps1"

##########
Write-Host "INFO: Installing features..." -Foreground Magenta
$features = Get-WindowsOptionalFeature -Online | Select-Object FeatureName,State | Where-Object { $_.State -eq "Enabled" }
@("NetFx3",
"NetFx4-AdvSrvs",
"SmbDirect",
"SMB1Protocol",
"Printing-PrintToPDFServices-Features",
"Printing-Foundation-Features",
"Printing-Foundation-InternetPrinting-Client",
"Printing-Foundation-LPRPortMonitor",
"Printing-Foundation-LPDPrintService"
) | ForEach-Object {
   $feature_name = $_
   if (($features | Where-Object { $_.FeatureName -eq $feature_name }) -eq $null) {
      Write-Host "Enabling ${feature_name}..."
      Enable-WindowsOptionalFeature -Online -FeatureName $feature_name -All -NoRestart -ErrorAction SilentlyContinue | Out-Null
   }
}

##########
Write-Host "INFO: Configuring system drive..." -Foreground Magenta
Disable-ScheduledTask -TaskPath "\Microsoft\Windows\Defrag\" -TaskName "ScheduledDefrag" | Out-Null
manage-bde -off C:

##########
Write-Host "INFO: Configuring system services..." -Foreground Magenta
$services_list | ForEach-Object { & "${modules_dir}\Disable_services.ps1" -Name "$_" -Log $false }

##########
Read-Host ("Pause")
shutdown -r -t 0