<#
lean-webp (webp-verify) release for Windows x86_64, offline and reproducible.
  powershell -ExecutionPolicy Bypass -File SRC\packaging\windows\release.ps1 -Deps <dir> -Out <dir>
-Deps holds the two files that veriapps-build.toml lists for this platform (VeriLib checks their
hashes before it calls this script): Lean for Windows and an embedded Python for the checks.
Nothing is installed: both are unpacked in -Work, which is wiped first. Needs SOURCE_DATE_EPOCH.
#>
param(
    [Parameter(Mandatory = $true)] [string] $Deps,
    [Parameter(Mandatory = $true)] [string] $Out,
    [string] $Work = 'C:\lwb'   # short: some build paths are long, and Windows stops at 260 characters
)
$ErrorActionPreference = 'Stop'
if (-not $env:SOURCE_DATE_EPOCH) { throw 'SOURCE_DATE_EPOCH must be set' }
$Root = (Resolve-Path (Join-Path $PSScriptRoot '..\..\..')).Path
$Deps = (Resolve-Path $Deps).Path
New-Item -ItemType Directory -Force $Out | Out-Null
$Out = (Resolve-Path $Out).Path
$Output = 'lean-webp-windows-x86_64.zip'
$Tar = "$env:SystemRoot\System32\tar.exe"

# Run a program; only its exit status counts (Windows PowerShell makes any stderr line an error).
function Run([string] $Exe) {
    $ErrorActionPreference = 'Continue'
    & $Exe @args 2>&1 | ForEach-Object { "$_" } | Tee-Object -Variable script:Printed | Out-Host
    if ($LASTEXITCODE -ne 0) { throw "$Exe $($args): exit $LASTEXITCODE" }
}
function Dep([string] $Pattern) {
    $hit = @(Get-ChildItem -LiteralPath $Deps -Filter $Pattern)
    if ($hit.Count -ne 1) { throw "expected one $Pattern in $Deps, found $($hit.Count)" }
    $hit[0].FullName
}
function New-Dir([string] $Path) { New-Item -ItemType Directory -Force $Path | Out-Null; $Path }

if (Test-Path $Work) { Remove-Item -Recurse -Force $Work }
$null = New-Dir $Work
$Lean = New-Dir "$Work\lean"
Run $Tar -xf (Dep 'lean-*-windows.zip') -C $Lean --strip-components=1
$Python = New-Dir "$Work\python"
Run $Tar -xf (Dep 'python-*-embed-amd64.zip') -C $Python

# Nothing else from the machine: the toolchain and Windows itself.
$env:PATH = "$Lean\bin;$Python;$env:SystemRoot\System32;$env:SystemRoot"
$env:TZ = 'UTC'; $env:LC_ALL = 'C'
foreach ($v in 'CC', 'CFLAGS', 'CPATH', 'C_INCLUDE_PATH', 'LEAN_PATH', 'LEAN_SYSROOT', 'LEAN_CC') {
    Remove-Item "env:$v" -ErrorAction SilentlyContinue
}

# The Lake project, in a short path that is the same for every run.
$Project = "$(New-Dir "$Work\src")\LEAN"
Copy-Item -Recurse "$Root\SRC\LEAN" $Project
Set-Location $Project
$wanted = (Get-Content lean-toolchain -Raw).Trim() -replace '.*:v', ''
Run lean --version
if ("$script:Printed" -notlike "*version $wanted,*") { throw "the Lean in $Deps is not $wanted" }

Run lake build
if ($script:Printed -match "declaration uses 'sorry'") { throw 'sorry in the build' }
Run lake build webp-verify
# The same checks as the Linux and macOS releases: the axiom audit of specs.csv, then the project's
# own gate. scripts/check.sh is a list of commands after its `cd`; there is no bash here, so they
# are run one by one. (-X utf8: the sources are UTF-8, not in the ANSI code page.)
Run python -X utf8 "$Root\SRC\packaging\check_axioms.py" "$Root\specs.csv" LeanWebPProofs PROOF.LeanWebPProofs
$env:LEAN_ABORT_ON_PANIC = '1'
$commands = @(Get-Content scripts\check.sh | Where-Object { $_ -match '\S' })
$first = [array]::IndexOf($commands, 'cd "$(dirname "$0")/.."') + 1
if ($first -eq 0) { throw 'scripts/check.sh has changed: update this script' }
foreach ($line in $commands[$first..($commands.Count - 1)]) {
    if ($line -notmatch '^(lake|python3|\./\.lake/build/bin/)[\w ./-]*$') { throw "scripts/check.sh: cannot run here: $line" }
    "+ $line"
    $exe, $rest = $line -split ' '; $rest = @($rest)
    if ($exe -eq 'python3') { $exe = 'python'; $rest = @('-X', 'utf8') + $rest }
    elseif ($exe -ne 'lake') { $exe = (Resolve-Path "$exe.exe").Path }
    Run $exe @rest
}

# Stage and pack. The README is the Linux one with the program's Windows name.
$Stage = New-Dir "$Work\dist\lean-webp"
$null = New-Dir "$Stage\bin"
Copy-Item .lake\build\bin\webp-verify.exe "$Stage\bin"
if (Test-Path "$Root\LICENSE") { Copy-Item "$Root\LICENSE" $Stage }
$readme = [IO.File]::ReadAllText("$Root\SRC\packaging\README-release.md").Replace('bin/webp-verify', 'bin\webp-verify.exe')
[IO.File]::WriteAllText("$Stage\README.md", $readme)
Copy-Item "$Root\LIMITS.md" $Stage
Run python -X utf8 "$Root\SRC\packaging\pack_zip.py" $Stage "$Out\$Output"

# The packed program: decode a sample from and to names that are not ASCII, and compare the pixels.
Run $Tar -xf "$Out\$Output" -C (New-Dir "$Work\unpacked")
$name = "$(New-Dir "$Work\t")\" + [char]0x17E + [char]0x65E5 + ' 1'
Copy-Item Tests\samples\lossless-64x48.webp "$name.webp"
Run "$Work\unpacked\lean-webp\bin\webp-verify.exe" decode "$name.webp" -o "$name.pam"
$got, $want = "$name.pam", "$Project\Tests\conformance\lossless-64x48.expected.pam" | ForEach-Object { (Get-FileHash -LiteralPath $_).Hash }
if ($got -ne $want) { throw 'the packed program decodes the sample differently' }

Set-Location $env:SystemRoot
(Get-FileHash -Algorithm SHA256 "$Out\$Output").Hash.ToLower() + "  $Output"
Remove-Item -Recurse -Force $Work -ErrorAction SilentlyContinue
