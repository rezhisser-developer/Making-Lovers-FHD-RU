param([string]$SteamGameDir = '')
$ErrorActionPreference = 'Stop'
$root = $PSScriptRoot
$payload = Join-Path $root 'MakingLovers_Data'
$expectedDll = 'AB38BF48116DFD8E6E282E745F08D0F4FD637EF964780ABBD6F5A5704D6CED12'
$originalDll = '9D4A4B2794B49B59DCB82B3EC27F8413541F8949EEED819172170EB43D9C0E4D'
$expectedScenario = 'BEBA19D2CE9D9F89862487D9A7D6A43C7C69D6A6B5AFA5A0C3E1877464C446D4'
$officialScenario = 'A2FA6F0961F99E478CADF17D6C40662206164DC8950AA4DBB3A7EFA0CB027832'
$originalAssets = @{
    'resources.assets' = '39E4FB7F49E22080103343CA058F313E84BF3925C48250802BA11F3EBECEE124'
    'sharedassets0.assets' = 'BFB83E8B57B585F21605D79179651112FA6EAABF9EC6F658678CD255934AB485'
}
function Hash($p) { (Get-FileHash -LiteralPath $p -Algorithm SHA256).Hash }

if (-not $SteamGameDir) {
    $candidates = New-Object System.Collections.Generic.List[string]
    try {
        $sp = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -Name SteamPath -ErrorAction Stop).SteamPath
        $sp = $sp -replace '/', '\'
        $candidates.Add((Join-Path $sp 'steamapps\common\Making_Lovers_FHD'))
        $vdf = Join-Path $sp 'steamapps\libraryfolders.vdf'
        if (Test-Path -LiteralPath $vdf) {
            $txt = Get-Content -LiteralPath $vdf -Raw -Encoding UTF8
            foreach ($m in [regex]::Matches($txt, '"path"\s+"([^"]+)"')) {
                $lib = $m.Groups[1].Value -replace '\\\\', '\'
                $candidates.Add((Join-Path $lib 'steamapps\common\Making_Lovers_FHD'))
            }
        }
    } catch { }
    $candidates.Add('C:\Program Files (x86)\Steam\steamapps\common\Making_Lovers_FHD')
    foreach ($c in $candidates) {
        if ((Test-Path -LiteralPath (Join-Path $c 'MakingLovers.exe')) -and (Test-Path -LiteralPath (Join-Path $c 'MakingLovers_Data\Managed\Assembly-CSharp.dll'))) {
            $SteamGameDir = $c; break
        }
    }
}
if (-not $SteamGameDir -or -not (Test-Path -LiteralPath (Join-Path $SteamGameDir 'MakingLovers.exe'))) {
    throw 'Игра Making*Lovers FHD не найдена. Запустите: .\install.ps1 -SteamGameDir "путь\к\Making_Lovers_FHD"'
}
$data = Join-Path $SteamGameDir 'MakingLovers_Data'
$dstDll = Join-Path $data 'Managed\Assembly-CSharp.dll'
$srcDll = Join-Path $payload 'Managed\Assembly-CSharp.dll'
$dstScenario = Join-Path $data 'Managed\Scenario.dll'
$srcScenario = Join-Path $payload 'Managed\Scenario.dll'
if (-not (Test-Path -LiteralPath $srcDll) -or -not (Test-Path -LiteralPath $srcScenario)) {
    throw 'В репозитории лежат только исходники установщика. Скачайте готовый Making_Lovers_RU_Patch_v1.1.zip со страницы GitHub Releases, распакуйте его и запустите INSTALL.bat из распакованной папки.'
}
if (-not (Test-Path -LiteralPath $dstDll)) { throw "Не найден $dstDll" }
if ((Hash $srcDll) -ne $expectedDll) { throw 'Повреждён DLL в составе патча (SHA-256 не совпал).' }
if ((Hash $srcScenario) -ne $expectedScenario) { throw 'Повреждён Scenario.dll в составе патча (SHA-256 не совпал).' }
if (Get-Process MakingLovers -ErrorAction SilentlyContinue) { throw 'Сначала полностью закройте игру.' }

if (-not (Test-Path -LiteralPath (Join-Path $SteamGameDir 'FD\Visual.pac')) -or -not (Test-Path -LiteralPath (Join-Path $SteamGameDir 'Update\VisualUpdate1.pac'))) {
    throw 'Не установлен официальный патч HIKARI FIELD с After Story (нужны папки FD и Update). Откройте https://appendingpulse.jp/dl/mak3dv97meb7 , установите полный ML_Steam_Patch.7z, затем поверх него ML_Steam_Patch_update240503.7z, и повторите запуск установщика.'
}
if (-not (Test-Path -LiteralPath $dstScenario)) { throw 'Не найден MakingLovers_Data\Managed\Scenario.dll. Установите официальный патч HIKARI FIELD (240422 + обновление 240503).' }

foreach ($name in $originalAssets.Keys) {
    $p = Join-Path $data $name
    if ((Hash $p) -ne $originalAssets[$name]) {
        throw "Файл $name отличается от оригинального. Восстановите игру в Steam (Проверить целостность файлов) и повторите установку."
    }
}
$backup = $dstDll + '.ru_original'
$cur = Hash $dstDll
if ($cur -eq $originalDll) {
    if (-not (Test-Path -LiteralPath $backup)) { Copy-Item -LiteralPath $dstDll -Destination $backup -Force }
} elseif ($cur -ne $expectedDll) {
    $alt = $dstDll + '.ru_before_' + (Get-Date -Format 'yyyyMMdd_HHmmss')
    Copy-Item -LiteralPath $dstDll -Destination $alt -Force
    Write-Host "Прежний DLL сохранён как: $alt"
}
Copy-Item -LiteralPath $srcDll -Destination $dstDll -Force
if ((Hash $dstDll) -ne $expectedDll) { throw 'Проверка DLL после копирования не прошла.' }
$scBackup = $dstScenario + '.ru_original'
$scCur = Hash $dstScenario
if ($scCur -eq $officialScenario) {
    if (-not (Test-Path -LiteralPath $scBackup)) { Copy-Item -LiteralPath $dstScenario -Destination $scBackup -Force }
} elseif ($scCur -ne $expectedScenario) {
    throw 'Версия Scenario.dll не совпадает с официальным обновлением 240503. Установите полный официальный патч, затем поверх него ML_Steam_Patch_update240503.7z.'
}
Copy-Item -LiteralPath $srcScenario -Destination $dstScenario -Force
if ((Hash $dstScenario) -ne $expectedScenario) { throw 'Проверка Scenario.dll после копирования не прошла.' }
$dstUi = Join-Path $data 'ru_ui'
if (Test-Path -LiteralPath $dstUi) { Remove-Item -LiteralPath $dstUi -Recurse -Force }
Copy-Item -LiteralPath (Join-Path $payload 'ru_ui') -Destination $dstUi -Recurse -Force
$count = (Get-ChildItem -LiteralPath $dstUi -Filter '*.png' | Measure-Object).Count
if ($count -ne 447) { throw "Скопировано неверное число PNG интерфейса: $count" }
Write-Host 'Готово! Русская локализация v1.1 (основная история + H-сцены + After Story) установлена.'
Write-Host 'Запускайте игру только через библиотеку Steam (AppID 2510810).'
