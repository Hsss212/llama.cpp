<#
.SYNOPSIS
    Build llama.cpp with CUDA support (Ninja + MSVC + nvcc).

.DESCRIPTION
    Prerequisites: VS 2022 with "Desktop development with C++", CUDA Toolkit 12.4.
    Output: <repo>\build-cuda\bin\llama-bench.exe

.EXAMPLE
    .\build.ps1              # incremental build
    .\build.ps1 -Clean       # wipe build-cuda and rebuild from scratch

.NOTES
    This file is intentionally ASCII-only so that Windows PowerShell 5.1
    (which reads BOM-less files as ANSI/GBK) never mangles it.
#>
param(
    [switch]$Clean,
    [int]$Jobs = 12,
    [string[]]$Target = @("llama-bench")
)

$ErrorActionPreference = "Stop"

# bench -> course -> repo root
$root  = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$build = Join-Path $root "build-cuda"

$vs    = "C:\Program Files\Microsoft Visual Studio\2022\Community"
$cmake = Join-Path $vs "Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
$ninja = Join-Path $vs "Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe"
$cuda  = "C:\Program Files\NVIDIA GPU Computing Toolkit\CUDA\v12.4\bin"

# --- 1. environment ---------------------------------------------------------
if (-not (Get-Command cl.exe -ErrorAction SilentlyContinue)) {
    Write-Host "Entering VS developer environment..."
    Import-Module (Join-Path $vs "Common7\Tools\Microsoft.VisualStudio.DevShell.dll")
    Enter-VsDevShell -VsInstallPath $vs -SkipAutomaticLocation `
        -DevCmdArguments "-arch=x64 -host_arch=x64" | Out-Null
}
if (-not (Get-Command nvcc.exe -ErrorAction SilentlyContinue)) {
    $env:Path += ";$cuda"
}

# CMake resolves CMAKE_MAKE_PROGRAM by name, so ninja must be on PATH
$env:Path = "$(Split-Path -Parent $ninja);$(Split-Path -Parent $cmake);$env:Path"

# --- 2. clean ---------------------------------------------------------------
if ($Clean -and (Test-Path $build)) {
    Write-Host "Removing $build"
    Remove-Item $build -Recurse -Force
}

# --- 3. configure -----------------------------------------------------------
Write-Host "`n=== CMake configure ==="
& $cmake -B $build -G Ninja -DCMAKE_MAKE_PROGRAM="$ninja" `
    -DCMAKE_BUILD_TYPE=Release `
    -DGGML_CUDA=ON `
    -DCMAKE_CUDA_ARCHITECTURES=89
if ($LASTEXITCODE -ne 0) { throw "CMake configure failed" }

# --- 4. build ---------------------------------------------------------------
Write-Host "`n=== Build llama-bench ==="
& $cmake --build $build --target $Target -j $Jobs
if ($LASTEXITCODE -ne 0) { throw "Build failed" }

Write-Host "`nOK: $build\bin\llama-bench.exe" -ForegroundColor Green