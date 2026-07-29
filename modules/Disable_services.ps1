<#
.Synopsis
   Creates a new disabled local user, configures the pre-defined services' startup mode and log on credentials to that disabled user.
.EXAMPLE
   .\Disable_services.ps1
.EXAMPLE
   .\Disable_services.ps1 -Name "Service Name"
.EXAMPLE
   .\Disable_services.ps1 -User "disabled" -Password "MySecurePassword123!"
.LINK
   References:
      https://learn.microsoft.com/en-us/windows/win32/cimwin32prov/change-method-in-class-win32-service
      https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/get-wmiobject?view=powershell-5.1
      https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/set-wmiinstance?view=powershell-5.1
      https://learn.microsoft.com/en-us/powershell/module/microsoft.powershell.management/set-service?view=powershell-5.1
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Name,

  [Parameter(Mandatory=$false)]
  [string]$User = "disabled",

  [Parameter(Mandatory=$false)]
  [string]$Password = "MySecurePassword123!",

  [Parameter(Mandatory=$false)]
  [bool]$Log = $true
)
$PasswordSecured = ConvertTo-SecureString "${Password}" -AsPlainText -Force
$Description = "Disable services"

function CreateUser {
   try {
      if ((Get-LocalUser -Name "${User}") -ne $null) {
         Set-LocalUser -Name "${User}" -AccountNeverExpires -Description "${Description}" -Password ${PasswordSecured} -PasswordNeverExpires $True -UserMayChangePassword $False -ErrorAction SilentlyContinue
      }
      New-LocalUser -Name "${User}" -Password ${PasswordSecured} -AccountNeverExpires -Description "${Description}" -Disabled -PasswordNeverExpires -UserMayNotChangePassword -ErrorAction SilentlyContinue
   }
   catch {
      Write-Host "Error: Cannot create a new user." -Foreground Red
      exit
   }
}

function ConfigureServices {
   try {
      if (${Name} -ne "") { $Services = ${Name} } else { $Services = @("UsoSvc", "wuauserv", "ONLYOFFICE Update Service", "edgeupdate", "edgeupdatem") }
      ${Services} | ForEach-Object {
         $Service = Get-WmiObject win32_service -Filter "name='$_'"
         if (${Service} -ne $null) {
            $Service.Change($null, $null, $null, $null, "Disabled", $null, ".\${User}", "${Password}", $null, $null, $null) | Out-Null
         }
      }
   }
   catch {
      Write-Host "Error: Cannot configure the services." -Foreground Red
      exit
   }
}

CreateUser
ConfigureServices
if (${Log} -eq $true) { Write-Host "Success: A new disabled user created and pre-defined services configured." -Foreground Green }
exit