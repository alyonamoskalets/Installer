<#
.Synopsis
   Configures regional settings to Latvian for all users
.EXAMPLE
   .\lv.ps1
#>

Set-Culture lv-LV | Out-Null
Set-WinSystemLocale ru-RU | Out-Null #for non-UTF8
Set-WinHomeLocation -GeoId 140 | Out-Null #Latvia

$UserLanguageList = New-WinUserLanguageList -Language "en-US"
$UserLanguageList.Add("lv-LV")
$UserLanguageList.Add("ru-RU")
Set-WinUserLanguageList -LanguageList $UserLanguageList -Force | Out-Null
Set-WinDefaultInputMethodOverride -InputTip "0409:00000409" | Out-Null #English (United States): US QWERTY

function Set_regional_LV {
    param(
        [Parameter(Mandatory=$true)]
        [string]$REG_HIVE
    )

    @("${REG_HIVE}\Control Panel\International\User Profile\en-US",
    "${REG_HIVE}\Control Panel\International\User Profile\lv",
    "${REG_HIVE}\Control Panel\International\User Profile\ru",
    "${REG_HIVE}\Control Panel\International\User Profile System Backup\en-US",
    "${REG_HIVE}\Control Panel\International\User Profile System Backup\lv",
    "${REG_HIVE}\Control Panel\International\User Profile System Backup\ru") | ForEach-Object { New-Item -Path "$_" -Force -ErrorAction SilentlyContinue | Out-Null }

    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International" -Name "LocaleName" -Value "lv-LV" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International" -Name "Locale" -Value "00000426" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\Geo" -Name "Nation" -Value "140" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\Geo" -Name "Name" -Value "LV" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "Languages" -Value @("en-US", "lv", "ru") -PropertyType MultiString -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "ShowAutoCorrection" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "ShowTextPrediction" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "ShowCasing" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "ShowShiftLock" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "UserLocaleFromLanguageProfileOptOut" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile" -Name "WindowsOverride" -Value "en-US" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile\en-US" -Name "0409:00000409" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile\en-US" -Name "CachedLanguageName" -Value "@Winlangdb.dll,-1121" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile\lv" -Name "0426:00020426" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile\lv" -Name "CachedLanguageName" -Value "@Winlangdb.dll,-1290" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile\ru" -Name "0419:00000419" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile\ru" -Name "CachedLanguageName" -Value "@Winlangdb.dll,-1390" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "Languages" -Value @("en-US", "lv", "ru") -PropertyType MultiString -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "ShowAutoCorrection" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "ShowTextPrediction" -Value 0 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "ShowCasing" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "ShowShiftLock" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "UserLocaleFromLanguageProfileOptOut" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup" -Name "WindowsOverride" -Value "en-US" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup\en-US" -Name "0409:00000409" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup\en-US" -Name "CachedLanguageName" -Value "@Winlangdb.dll,-1121" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup\lv" -Name "0426:00020426" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup\lv" -Name "CachedLanguageName" -Value "@Winlangdb.dll,-1290" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup\ru" -Name "0419:00000419" -Value 1 -PropertyType DWord -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Control Panel\International\User Profile System Backup\ru" -Name "CachedLanguageName" -Value "@Winlangdb.dll,-1390" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Keyboard Layout\Substitutes" -Name "00000426" -Value "00020426" -PropertyType String -Force | Out-Null
    New-ItemProperty -Path "${REG_HIVE}\Keyboard Layout\Preload" -Name "1" -Value "00000426" -PropertyType String -Force | Out-Null
}

#System
reg load "HKEY_USERS\DEFAULT_USER" "C:\Users\Default\NTUSER.DAT" | Out-Null
Set_regional_LV -REG_HIVE "Registry::HKEY_USERS\DEFAULT_USER"
Start-Sleep -Seconds 5
reg unload "HKEY_USERS\DEFAULT_USER" | Out-Null
New-ItemProperty -Path "Registry::HKEY_LOCAL_MACHINE\SYSTEM\CurrentControlSet\Services\tzautoupdate" -Name "Start" -Value 3 -PropertyType DWord -Force | Out-Null

#Default user (for all new user profiles)
Set_regional_LV -REG_HIVE "Registry::HKEY_USERS\.DEFAULT"