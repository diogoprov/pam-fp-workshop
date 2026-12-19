#!/usr/bin/env bash
# 🔎 Roda o classificador customizado no conjunto do curso
#
# Entrada: ~/Data/anuraset/derived/curso/audio/<sítio>/*.flac (script 01)
#          ~/Data/anuraset/derived/classificador/anuraset_4spp.tflite (script 02)
# Saída:   ~/Data/anuraset/derived/curso/birdnet/<sítio>/*.selection.table.txt
#          (tabelas de seleção do Raven, o formato que o sheepdog lê)
# Rodar com: bash data-raw/03_analisar_conjunto_curso.sh
set -euo pipefail

# ⚙️ Settings ------------------------------------------------------------------
BIRDNET_BIN="$HOME/.venvs/birdnet3/bin"
BASE="3.0"
MIN_CONF=0.1   # baixo de propósito: o curso precisa de escores baixos e altos
WORKERS=8
DERIVED="$HOME/Data/anuraset/derived"
CLF="$DERIVED/classificador/anuraset_4spp.tflite"

ts() { TZ=America/Campo_Grande date "+%Y-%m-%d %H:%M:%S %Z"; }
for site_dir in "$DERIVED"/curso/audio/*/; do
  site=$(basename "$site_dir")
  echo "[$(ts)] 🔎 $site"
  "$BIRDNET_BIN/birdnet-analyze" "$site_dir" \
    --birdnet "$BASE" -c "$CLF" --min_conf "$MIN_CONF" \
    --rtype table --n_workers "$WORKERS" \
    -o "$DERIVED/curso/birdnet/$site"
done
echo "[$(ts)] ✅ tabelas em $DERIVED/curso/birdnet"
