<# Builds the self-contained app, a portable single-file exe and the Inno Setup installer.
   Run on Windows with .NET 10 SDK, internet (NuGet) and Inno Setup 6 installed (GitHub Actions does this for you).
   Tests are skipped by default: pass -RunTests to run them first. #>
param([switch]$RunTests, [string]$Version = '1.0.0')
$ErrorActionPreference = 'Stop'
Set-Location $PSScriptRoot

$app = 'src/FeasibilityPro.App/FeasibilityPro.App.csproj'
if (-not (Test-Path $app)) { throw "WPF project not found ($app)." }

dotnet restore $app
if ($LASTEXITCODE) { throw 'Restore failed' }
if ($RunTests) { dotnet test tests/FeasibilityPro.Tests -c Release; if ($LASTEXITCODE) { throw 'Tests failed' } }

Remove-Item artifacts -Recurse -Force -ErrorAction SilentlyContinue
New-Item -ItemType Directory -Path artifacts | Out-Null

dotnet publish $app -c Release -r win-x64 --self-contained true -p:Version=$Version -o artifacts/publish
if ($LASTEXITCODE) { throw 'Publish failed' }

dotnet publish $app -c Release -r win-x64 --self-contained true -p:Version=$Version -p:PublishSingleFile=true -p:IncludeNativeLibrariesForSelfExtract=true -o artifacts/portable
if ($LASTEXITCODE) { throw 'Portable publish failed' }
Copy-Item artifacts/portable/FeasibilityPro.App.exe artifacts/FEASIBILITY-PRO-Portable.exe

$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 (ISCC.exe) not found.' }
& $iscc "/DAppVersion=$Version" installer/FeasibilityPro.iss
if ($LASTEXITCODE) { throw 'Installer compile failed' }

Get-ChildItem artifacts/FEASIBILITY-PRO-*.exe | ForEach-Object { "$((Get-FileHash $_.FullName -Algorithm SHA256).Hash)  $($_.Name)" } | Set-Content artifacts/SHA256SUMS.txt
Write-Host 'Done: artifacts/FEASIBILITY-PRO-Setup.exe, artifacts/FEASIBILITY-PRO-Portable.exe, artifacts/SHA256SUMS.txt'
