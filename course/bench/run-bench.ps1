param(
    [string]$Model     = "D:\proj\models\Qwen3-0.6B-Q8_0.gguf",
    [string]$Bench     = "D:\proj\bin\llama-cuda\llama-bench.exe",
    [int]$GpuLayers    = 99,
    [int]$Prompt       = 512,
    [int]$Gen          = 128,
    [int]$Reps         = 5,
    [string]$Tag       = "base"
)

$outDir = Join-Path $PSScriptRoot "..\results"
New-Item -ItemType Directory -Force $outDir | Out-Null

$stamp = Get-Date -Format "yyyyMMdd-HHmm"
$name  = "$stamp`_$Tag"

# 1) 环境快照
$envPath = Join-Path $outDir "$name`_env.txt"
"=== $(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') ===" | Set-Content $envPath -Encoding ascii
"model : $Model"                                     | Add-Content $envPath -Encoding ascii
"params: ngl=$GpuLayers p=$Prompt n=$Gen r=$Reps"    | Add-Content $envPath -Encoding ascii
nvidia-smi --query-gpu=name,driver_version,memory.total,memory.used,temperature.gpu,power.draw --format=csv |
    Add-Content $envPath -Encoding ascii

# 2) 跑基准
& $Bench -m $Model -ngl $GpuLayers -p $Prompt -n $Gen -r $Reps -o md   | Out-File (Join-Path $outDir "$name.md")   -Encoding utf8
& $Bench -m $Model -ngl $GpuLayers -p $Prompt -n $Gen -r $Reps -o json | Out-File (Join-Path $outDir "$name.json") -Encoding utf8

Write-Host "`n结果 -> $outDir\$name.*"