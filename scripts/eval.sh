#!/usr/bin/env bash
# ReTool AIME25 评测（start.md 第 3 节，30 题 × 12 次采样，约 ¥4.5/次）
# 用法：bash scripts/eval.sh <name> [trio://.../sampler_weights/...]   不给路径即评测 Base
cd "$(dirname "$0")/.."
name="$1"; mp="${2:-}"
args=(experiments/retool/eval.py --mode retool --val-n 12 --temperature 1.0 --top-p 0.7
      --output "experiments/retool/eval-results/aime25-retool-$name.jsonl")
[ -n "$mp" ] && args+=(--model-path "$mp")
bash scripts/launch.sh "eval-$name" "${args[@]}"
