# 基线卡片 v1

| 项目 | 值 |
|---|---|
| 固定日期 | 2026-12-07 |
| 上游仓库 | ggml-org/llama.cpp |
| 本地源码 commit | b40e0de7f |
| 运行二进制 | llama-b13045-bin-win-cuda-12.4（build 330e9e899） |
| 硬件 | i7-14700HX（8P+12E / 28T）/ 16GB / RTX 4060 Laptop 8GB |
| 驱动 | 616.56（CUDA UMD 13.4） |
| 后端 | CUDA，compute capability 8.9 |
| 模型 | Qwen3-0.6B-Q8_0.gguf，639,446,688 字节 |
| 模型 SHA256 | 9465E63A22ADD5354D9BB4B99E90117043C7124007664907259BD16D043BB031 |
| 基线命令 | llama-bench -m ...\Qwen3-0.6B-Q8_0.gguf -ngl 99 -p 512 -n 128 -r 3 -o md |
| 线程数 | 未指定 -t，使用默认值 |
| 主指标 | tg128（decode tok/s） |
| 辅指标 | pp512（prefill tok/s） |
| 基线 v0 数字 | pp512 17194 t/s / tg128 220 t/s（2026-12-07 23:05） |
| 成功判据 | tg128 ≥ +20%，或 pp512 ≥ +30%，且可复现 |
| 冻结项 | commit / 驱动 / 模型 sha256，一周内不变 |

## 已知偏差

1. 运行二进制 build 330e9e899 ≠ 本地源码 commit b40e0de7f，Day 2 自编译后需复测确认差异。
2. 单次测量方差偏大（pp512 ±9.2%，tg128 ±6.3%），疑似笔记本功耗墙与温控；
   Day 2 固定散热条件、提高 -r 后复测。
3. 模型为官方仓库唯一量化版本 Q8_0；Q4_K_M 等低比特版本需从第三方仓库获取，Day 3 使用。