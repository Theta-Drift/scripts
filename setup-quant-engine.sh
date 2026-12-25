#!/usr/bin/env bash
# Sets up quant-engine: packages, FinBERT, Kronos and the gRPC code.
set -e
cd "$(dirname "$0")/../quant-engine"

echo "== Python packages"
uv sync

echo "== FinBERT"
if [ ! -f models/finbert/model.safetensors ]; then
  uv run python - <<'PY'
from transformers import AutoModelForSequenceClassification, AutoTokenizer

AutoTokenizer.from_pretrained("ProsusAI/finbert").save_pretrained("models/finbert")
AutoModelForSequenceClassification.from_pretrained("ProsusAI/finbert").save_pretrained("models/finbert")
PY
fi

echo "== Kronos"
# not part of transformers
if [ ! -d models/kronos/code ]; then
  git clone --depth 1 https://github.com/shiyu-coder/Kronos models/kronos/code
fi
uv run hf download NeoQuasar/Kronos-small --local-dir models/kronos/small
uv run hf download NeoQuasar/Kronos-Tokenizer-base --local-dir models/kronos/tokenizer

echo "== gRPC code"
uv run python -m grpc_tools.protoc -I src --python_out=src --grpc_python_out=src src/quant_engine/grpc/quant.proto

echo "Done. Start it with: cd quant-engine && uv run quant-engine"
