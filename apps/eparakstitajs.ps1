<#
.Synopsis
   e-Parakstitajs (offline)
.EXAMPLE
   .\eparakstitajs.ps1
.REFERENCES
   https://www.eparaksts.lv/lv/lejupielades
   https://www.eparaksts.lv/files/ep3updates/eparakstitajs3-user-lv.pdf
   https://www.pmlp.gov.lv/lv/datora-sagatavosana-darbam-ar-personas-apliecibu-eid-karti
#>

[CmdletBinding()]
param(
  [Parameter(Mandatory=$false)]
  [string]$Lang, #unused, just placeholder

  [Parameter(Mandatory=$false)]
  [switch]$All = $false,

  [Parameter(Mandatory=$false)]
  [string]$Ext = "$(Split-Path -Path ${PSScriptRoot} -Parent)\modules"
)

try {
   if ($All) {
      & "${Ext}\Install.ps1" -Name "eParakstitajs" -Path "${PSScriptRoot}\eParakstitajs\eparakstitajs3-bundle.exe" -Args "/quiet /norestart" -Check:$false -Clean:$false -Wait:$false
      while ((Get-Process -Name "eparakstitajs3-bundle" -ErrorAction SilentlyContinue) -ne $null) { Write-Output "" | Out-Null }

      @("eidLvUI","eidLvCertProp","OTCertSynchronizer") | ForEach-Object {
         $process = (Get-Process -Name $_).Id
         if ($process -eq $null) { throw "ERROR: Cannot install eParakstitajs" }
      }
   }
   else {
      & "${Ext}\Install.ps1" -Name "eParakstitajs" -Path "${Env:SystemRoot}\System32\msiexec.exe" -Args "/i ${PSScriptRoot}\eParakstitajs\eparakstitajs.msi /quiet CREATE_EDOC_ASSOCIATION=1 CREATE_SHORTCUT_DESKTOP=1 CREATE_SHORTCUT_STARTMENU=1 SET_UPDATE_TYPE_MANUAL=1 SET_SHOW_ABOUT_VERSION_INFO=0 ALLUSERS=1 MSIINSTALLPERUSER= FORCE_KILL=1" -Clean:$false
   }
}
catch { Write-Host "ERROR:" $_.Exception.Message -ForegroundColor Red }