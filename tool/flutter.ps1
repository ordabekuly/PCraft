# Shorten SDK paths with spaces for Windows native build hooks.
$ErrorActionPreference = 'Stop'
$flutter = (Get-Command flutter.bat -CommandType Application | Select-Object -First 1).Source
$sdk = Split-Path (Split-Path $flutter)
$drive = $null
Push-Location (Split-Path $PSScriptRoot)
try {
    if ($sdk.Contains(' ')) {
        $name = Split-Path $sdk -Leaf
        $parent = Split-Path $sdk
        $letter = 90..68 | ForEach-Object { [char]$_ } | Where-Object {
            -not (Get-PSDrive -Name "$_" -ErrorAction SilentlyContinue)
        } | Select-Object -First 1
        if (-not $letter) { throw 'No free drive letter for the Flutter SDK.' }
        $target = "$letter" + ':'
        subst.exe $target $parent
        if ($LASTEXITCODE -ne 0) { throw 'Could not map the Flutter SDK directory.' }
        $drive = $target
        $flutter = "$drive\$name\bin\flutter.bat"
    }
    & $flutter @args
    $status = $LASTEXITCODE
} finally {
    if ($drive) {
        subst.exe $drive /D
        # Restore generated package URIs and Gradle settings for IDE sessions.
        $properties = Join-Path $PWD 'android\local.properties'
        if (Test-Path -LiteralPath $properties) {
            $lines = [IO.File]::ReadAllLines($properties)
            $lines = foreach ($line in $lines) {
                if ($line.StartsWith("flutter.sdk=$drive")) {
                    'flutter.sdk=' + $sdk.Replace('\','\\')
                } else { $line }
            }
            [IO.File]::WriteAllLines($properties, [string[]]$lines)
        }
        $config = Join-Path $PWD '.dart_tool\package_config.json'
        if ((Test-Path -LiteralPath $config) -and
            ([IO.File]::ReadAllText($config).Contains("file:///$drive/"))) {
            & "$sdk\bin\flutter.bat" pub get --offline | Out-Null
            if ($LASTEXITCODE -ne 0) { throw 'Could not restore IDE package paths.' }
        }
    }
    Pop-Location
}
exit $status
