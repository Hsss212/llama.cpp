<#
.SYNOPSIS
    Smoke test for the benchmark environment.

.DESCRIPTION
    Verifies that the measurement pipeline is usable before running experiments:
      1. llama-bench binary exists
      2. model file exists and its SHA256 matches the recorded value
      3. the binary reports a CUDA backend (not CPU fallback)
      4. the benchmark produces a parseable tg128 result

    Exits 0 when every check passes, 1 otherwise.

.EXAMPLE
    .\test-bench.ps1
    .\test-bench.ps1 -Model D:\proj\models\Qwen3-0.6B-Q4_K_M.gguf -ExpectSha256 AC2D...

.NOTES
    ASCII-only on purpose: Windows PowerShell 5.1 reads BOM-less files as ANSI.
#>
param(
    [string]$Bench = "D:\proj\llama.cpp\build-cuda\bin\llama-bench.exe",
    [string]$Model = "D:\proj\models\Qwen3-0.6B-Q8_0.gguf",
    [string]$ExpectSha256 = "9465E63A22ADD5354D9BB4B99E90117043C7124007664907259BD16D043BB031"
)

$ErrorActionPreference = "Stop"
$failed = 0

function Test-Step {
    param([string]$Name, [bool]$Ok, [string]$Detail = "")
    if ($Ok) {
        Write-Host ("[PASS] {0}" -f $Name) -ForegroundColor Green
    } else {
        Write-Host ("[FAIL] {0} {1}" -f $Name, $Detail) -ForegroundColor Red
        $script:failed++
    }
}

Write-Host "=== smoke test ===" -ForegroundColor Cyan
Write-Host ("bench : {0}" -f $Bench)
Write-Host ("model : {0}" -f $Model)
Write-Host ""

# 1. binary
Test-Step "binary exists" (Test-Path $Bench)

# 2. model + hash
$modelOk = Test-Path $Model
Test-Step "model exists" $modelOk
if ($modelOk) {
    $hash = (Get-FileHash $Model -Algorithm SHA256).Hash
    Test-Step "model sha256 matches" ($hash -eq $ExpectSha256) ("(got {0})" -f $hash.Substring(0, 8))
}

# 3 & 4. run once, inspect output
if ((Test-Path $Bench) -and $modelOk) {
    Write-Host "`nrunning one short benchmark..." -ForegroundColor Cyan
    $prev = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $out = & $Bench -m $Model -ngl 99 -p 32 -n 16 -r 1 2>&1 | Out-String
    $ErrorActionPreference = $prev

    Test-Step "CUDA backend active" ($out -match "CUDA") "(backend fell back to CPU?)"
    Test-Step "tg row produced" ($out -match "tg\d+")

    $m = [regex]::Match($out, "tg\d+\s*\|\s*([0-9.]+)")
    if ($m.Success) {
        $ts = [double]$m.Groups[1].Value
        Test-Step ("tg128 plausible ({0} t/s)" -f $ts) ($ts -gt 0)
    }
}

Write-Host ""
if ($failed -eq 0) {
    Write-Host "ALL PASSED" -ForegroundColor Green
    exit 0
} else {
    Write-Host ("{0} CHECK(S) FAILED" -f $failed) -ForegroundColor Red
    exit 1
}