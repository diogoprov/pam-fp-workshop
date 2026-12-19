#!/usr/bin/env bash
# 🔎 Roda o BirdNET 3.0 padrão (sem treino) no conjunto do El Silencio
#
# Entrada: ~/Data/elsilencio/derived/curso/audio/<sítio>/*.flac (script 01)
#          ~/Data/elsilencio/derived/curso/species_list.txt   (script 01)
# Saída:   ~/Data/elsilencio/derived/curso/birdnet/<sítio>/BirdNET_SelectionTable.txt
#          (tabela de seleção do Raven, o formato que o sheepdog lê)
# Rodar com: bash data-raw/elsilencio/02_analisar_birdnet.sh
set -euo pipefail

# ⚙️ Settings ------------------------------------------------------------------
BIRDNET_BIN="$HOME/.venvs/birdnet3/bin"
BASE="3.0"
MIN_CONF=0.1   # baixo de propósito: a calibração precisa de escores baixos e altos
WORKERS=8
CURSO="$HOME/Data/elsilencio/derived/curso"
# A lista de espécies restringe o modelo às espécies anotadas (script 01),
# o papel que uma lista regional cumpre num estudo real.
SLIST="$CURSO/species_list.txt"

ts() { TZ=America/Campo_Grande date "+%Y-%m-%d %H:%M:%S %Z"; }
for site_dir in "$CURSO"/audio/*/; do
  site=$(basename "$site_dir")
  echo "[$(ts)] 🔎 $site"
  "$BIRDNET_BIN/birdnet-analyze" "$site_dir" \
    --birdnet "$BASE" --slist "$SLIST" --min_conf "$MIN_CONF" \
    --rtype table --n_workers "$WORKERS" \
    -o "$CURSO/birdnet/$site"
done
echo "[$(ts)] ✅ tabelas em $CURSO/birdnet"
