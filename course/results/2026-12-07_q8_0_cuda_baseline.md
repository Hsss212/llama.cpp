# 基线 v0 — Qwen3-0.6B Q8_0 / CUDA

- 日期：2026-12-07 23:05
- 二进制：llama-b13045-bin-win-cuda-12.4（build 330e9e899）
- 硬件：RTX 4060 Laptop 8GB / i7-14700HX / 16GB
- 命令：llama-bench -m Qwen3-0.6B-Q8_0.gguf -ngl 99 -p 512 -n 128 -r 3 -o md

| model           |    size    |  params  | backend | ngl |  test |              t/s |
| --------------- | ---------: | -------: | ------- | --: | ----: | ---------------: |
| qwen3 0.6B Q8_0 | 604.15 MiB | 596.05 M | CUDA    |  99 | pp512 | 17194.49 ± 1587.61 |
| qwen3 0.6B Q8_0 | 604.15 MiB | 596.05 M | CUDA    |  99 | tg128 |   220.23 ± 13.85  |

## 备注
- 二进制 commit（330e9e8）≠ 本地源码 commit（b40e0de7f），Day 2 需自编译复测
- 方差偏大（pp ±9.2%），疑似功耗墙/温控，Day 2 固定散热条件复测