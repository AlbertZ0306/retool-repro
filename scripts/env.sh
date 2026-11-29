# source scripts/env.sh：HuggingFace 走镜像（本机连不上 huggingface.co），tokenizer 与数据集都从镜像下载
export HF_ENDPOINT=https://hf-mirror.com
export PATH="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)/.venv/bin:$PATH"
