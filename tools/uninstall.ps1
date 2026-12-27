param([string]$SteamGameDir = '')
$ErrorActionPreference = 'Stop'
if (-not $SteamGameDir) {
    try {
        $sp = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -Name SteamPath -ErrorAction Stop).SteamPath -replace '/', '\'
        $candidates = @((Join-Path $sp 'steamapps\common\Making_Lovers_FHD'))
        $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            $txt = Get-Content -LiteralPath $vdf -Raw -Encoding UTF8
            foreach ($m in [regex]::Matches($txt, '"path"\s+"([^"]+)"')) {
                $candidates += (Join-Path ($m.Groups[1].Value -replace '\\\\', '\') 'steamapps\common\Making_Lovers_FHD')
            }
        }
        $candidates += 'C:\Program Files (x86)\Steam\steamapps\common\Making_Lovers_FHD'
        $SteamGameDir = $candidates | Where-Object { Test-Path -LiteralPath (Join-Path $_ 'MakingLovers.exe') } | Select-Object -First 1
    } catch { }
}
if (-not $SteamGameDir -or -not (Test-Path -LiteralPath (Join-Path $SteamGameDir 'MakingLovers.exe'))) {
    throw 'Игра не найдена. Запустите: .\uninstall.ps1 -SteamGameDir "путь\к\Making_Lovers_FHD"'
}
if (Get-Process MakingLovers -ErrorAction SilentlyContinue) { throw 'Сначала полностью закройте игру.' }
$data = Join-Path $SteamGameDir 'MakingLovers_Data'
$dll = Join-Path $data 'Managed\Assembly-CSharp.dll'
$backup = $dll + '.ru_original'
$scenario = Join-Path $data 'Managed\Scenario.dll'
$scBackup = $scenario + '.ru_original'
$ui = Join-Path $data 'ru_ui'
if (Test-Path -LiteralPath $ui) { Remove-Item -LiteralPath $ui -Recurse -Force }
$restoredAsm = $false
if (Test-Path -LiteralPath $backup) {
    Copy-Item -LiteralPath $backup -Destination $dll -Force
    $h = (Get-FileHash -LiteralPath $dll -Algorithm SHA256).Hash
    if ($h -ne '9D4A4B2794B49B59DCB82B3EC27F8413541F8949EEED819172170EB43D9C0E4D') { Write-Warning 'Восстановленный DLL не совпал с ожидаемым оригиналом. Проверьте игру в Steam.' }
    Remove-Item -LiteralPath $backup -Force
    $restoredAsm = $true
} else {
    Write-Host 'Резервная копия Assembly-CSharp.dll не найдена. В Steam откройте Свойства → Установленные файлы → Проверить целостность файлов, чтобы вернуть оригинальную игру.'
}
$restoredScenario = $false
if (Test-Path -LiteralPath $scBackup) {
    Copy-Item -LiteralPath $scBackup -Destination $scenario -Force
    $h = (Get-FileHash -LiteralPath $scenario -Algorithm SHA256).Hash
    if ($h -notin @('DCEF3AFE9E50BE54967760301FDFE45FFA07090F3AE8C57419D099A5134DE8CA', 'A2FA6F0961F99E478CADF17D6C40662206164DC8950AA4DBB3A7EFA0CB027832')) { Write-Warning 'Восстановленный Scenario.dll не совпал с известными официальными версиями 240422/240503. Проверьте игру.' }
    Remove-Item -LiteralPath $scBackup -Force
    $restoredScenario = $true
} else {
    Write-Host 'Резервная копия Scenario.dll не найдена. Верните его, снова установив официальный патч HIKARI FIELD.'
}
if ($restoredAsm -and $restoredScenario) { Write-Host 'Русский патч удалён: оригинальные Assembly-CSharp.dll и Scenario.dll восстановлены, папка ru_ui удалена.' }
else { Write-Host 'Папка ru_ui удалена. Смотрите предупреждения выше о восстановлении DLL.' }
