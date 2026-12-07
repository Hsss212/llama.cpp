# 基线卡片 v1

| 项目 | 值 |
|---|---|
| 固定日期 | 2026-12-07 |
| 上游仓库 | ggml-org/llama.cpp |
| 基线 commit | b40e0de7f |
| 硬件 | i7-14700HX (8P+12E / 28T) / 16GB / RTX 4060 Laptop 8GB |
| 驱动 | 616.56 |
| 后端 | CUDA 预编译包（release 标签待填） |
| 模型 | Qwen3-0.6B-Q4_K_M.gguf（sha256 待填） |
| 基线参数 | -ngl 99 -p 512 -n 128 -r 3 -b 2048 -ub 512 |
| 主指标 | tg128（decode tok/s） |
| 辅指标 | pp512（prefill tok/s）、峰值显存 |
| 成功判据 | tg128 ≥ +20%，或 pp512 ≥ +30%，且可复现 |
| 冻结项 | commit / 驱动 / 模型 sha256，一周内不变 |