$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$candidates = @(
    $env:FLUTTER,
    (Join-Path $root '.tools\flutter-3.38\flutter\bin\flutter.bat'),
    (Join-Path $env:USERPROFILE 'Documents\Toolchains\flutter-3.38\flutter\bin\flutter.bat')
)
$flutter = $candidates |
    Where-Object { $_ -and (Test-Path $_) } |
    Select-Object -First 1
if (-not $flutter) {
    $flutter = 'flutter'
}

if (-not (Get-Command $flutter -ErrorAction SilentlyContinue) -and -not (Test-Path $flutter)) {
    throw "Flutter non trovato. Imposta `$env:FLUTTER o installa la SDK 3.38.10 in Toolchains/flutter-3.38."
}

if (-not $env:JAVA_HOME) {
    $env:JAVA_HOME = 'C:\Program Files\Java\jdk-21'
}

Set-Location $root

& $flutter pub get
& $flutter analyze --no-fatal-infos

if (Test-Path (Join-Path $root 'test')) {
    & $flutter test
} else {
    Write-Host 'Nessun test Flutter dell app ancora.'
}

& $flutter build apk --debug
