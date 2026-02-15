<#
.Synopsis
   Installs all applications specified one by one
.EXAMPLE
   .\Apps.ps1
#>

####################################################

#Check network connection
if (!(Test-Connection google.com -Count 2)) {
   Write-Host "ERROR: Network connection is not available, exiting." -Foreground Red
   exit 1
} else { Write-Host "INFO: Network connection is available, starting..." -Foreground Cyan }

#Variables
if ([int](Get-ItemProperty "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Microsoft\Windows NT\CurrentVersion").CurrentBuildNumber -ge 22000) { $win_version = "11" } else { $win_version = "10" }
$settings = (Get-Content "settings.json" | ConvertFrom-Json)
$apps_dir = ($settings.Paths.WorkingDirectory.Apps).Replace("/","\")
$modules_dir = ($settings.Paths.WorkingDirectory.Modules).Replace("/","\")
$regional_dir = ($settings.Paths.WorkingDirectory.Regional).Replace("/","\")
$temp_dir = ($settings.Paths.TempDirectory).Replace("/","\")
$config = (Get-Content "config.win${win_version}.json" | ConvertFrom-Json)
$apps_list = $config.apps.list
$apps_lang = $config.apps.language

#Check admin rights
& "${modules_dir}\Check_admin_rights.ps1"
if ($? -eq $false) { exit 1 }

####################################################

function Edge_OFF {
   Write-Host "INFO: Configuring Edge..." -Foreground Magenta
   try {
      @("edgeupdate", "edgeupdatem") | ForEach-Object {
         $service = Get-Service -Name "$_" -ErrorAction SilentlyContinue
         if ($service -ne $null) {
            $service | Stop-Service -Force | Out-Null
            $service | Set-Service -StartupType Disabled | Out-Null
         }
      }

      $schedtasks = Get-ScheduledTask -TaskPath "\" -TaskName "MicrosoftEdgeUpdateTaskMachine*" -ErrorAction SilentlyContinue
      if ($schedtasks -ne $null) {
         $schedtasks | Stop-ScheduledTask | Out-Null
         $schedtasks | Disable-ScheduledTask | Out-Null
      }

      & "${modules_dir}\Remove_shortcut.ps1" -Name "Microsoft Edge.lnk"
   }
   catch { Write-Host "ERROR: Cannot configure Edge." -Foreground Red }
}

function OneDrive_OFF {
   Write-Host "INFO: Uninstalling OneDrive..." -Foreground Magenta
   try {
      Start-Process -FilePath "${Env:LocalAppData}\Microsoft\OneDrive\Update\OneDriveSetup.exe" -ArgumentList "/uninstall" -Wait -NoNewWindow -ErrorAction SilentlyContinue
   }
   catch { Write-Host "ERROR: Cannot uninstall OneDrive." -Foreground Red }
}

# function Uninstaller {
#    Write-Host "INFO: Downloading Geek Uninstaller..." -Foreground Magenta
#    try {
#       Invoke-WebRequest -UserAgent "Wget" -Uri "https://geekuninstaller.com/geek.zip" -OutFile "${temp_dir}\geek.zip"
#       Expand-Archive -Path "${temp_dir}\geek.zip" -DestinationPath "${temp_dir}" -ErrorAction Stop
#       Start-Process -FilePath "${temp_dir}\geek.exe" -WorkingDirectory "${temp_dir}"
#       #Get-ChildItem -Path "${temp_dir}" -Recurse -Force -Filter "geek*" -ErrorAction SilentlyContinue | Remove-Item -Recurse -Force -ErrorAction SilentlyContinue
#    }
#    catch { Write-Host "ERROR: Cannot download/unzip/execute Geek Uninstaller." -Foreground Red }
# }

& "${modules_dir}\Create_shortcut.ps1" -Path "${temp_dir}\LocalAppData_Temp.lnk" -TargetPath "${Env:LocalAppData}\Temp"
& "${modules_dir}\Create_shortcut.ps1" -Path "${Env:UserProfile}\Desktop\Downloads.lnk" -TargetPath "${Env:UserProfile}\Downloads"

Edge_OFF
OneDrive_OFF
#Uninstaller
$apps_list | ForEach-Object { & "${apps_dir}\$_.ps1" -Lang "${apps_lang}" -Ext "${modules_dir}" }

####################################################

Write-Host "INFO: Enabling UAC..." -Foreground Magenta
Set-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\Software\Microsoft\Windows\CurrentVersion\Policies\System" -Name "ConsentPromptBehaviorAdmin" -Value 5 -Type DWord | Out-Null

Write-Host "INFO: Disabling Windows updates..." -Foreground Magenta
New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate" -Force | Out-Null
New-Item -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Force | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SOFTWARE\Policies\Microsoft\Windows\WindowsUpdate\AU" -Name "NoAutoUpdate" -Value 1 -PropertyType DWord | Out-Null

Read-Host ("Pause")
exit