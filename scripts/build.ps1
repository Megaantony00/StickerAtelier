$ErrorActionPreference = 'Stop'

$root = Split-Path -Parent $PSScriptRoot
$flutter = if ($env:FLUTTER) {
    $env:FLUTTER
} else {
    Join-Path $root '.tools\flutter-3.38\flutter\bin\flutter.bat'
}

if (-not (Test-Path $flutter)) {
    throw "Flutter non trovato: $flutter. Imposta `$env:FLUTTER o installa la SDK in .tools/flutter-3.38."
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
