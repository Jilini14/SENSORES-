# Ejecutar desde PowerShell, con JDK 17 configurado (JAVA_HOME o PATH).
$ErrorActionPreference = 'Stop'
$version = '8.7'
$zip = Join-Path $env:TEMP "gradle-$version-bin.zip"
$dest = Join-Path $env:LOCALAPPDATA 'StepCounterGradle'
$url = "https://services.gradle.org/distributions/gradle-$version-bin.zip"
Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing
$expected = (Invoke-WebRequest -Uri "$url.sha256" -UseBasicParsing).Content.Trim().ToLowerInvariant()
$actual = (Get-FileHash $zip -Algorithm SHA256).Hash.ToLowerInvariant()
if ($actual -ne $expected) { throw 'La suma SHA256 de Gradle no coincide.' }
New-Item -ItemType Directory -Force -Path $dest | Out-Null
Expand-Archive -Path $zip -DestinationPath $dest -Force
Push-Location $PSScriptRoot
try {
  & (Join-Path $dest "gradle-$version\bin\gradle.bat") wrapper --gradle-version $version --distribution-type bin
  if ($LASTEXITCODE -ne 0) { throw 'No se pudo generar el wrapper. Revisa JDK 17, SDK y conexión.' }
} finally { Pop-Location }
