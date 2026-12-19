#!/usr/bin/env bash
# 🧠 Treina o classificador customizado do BirdNET 3.0 com as janelas de treino
#
# Entrada: ~/Data/anuraset/derived/treino/<classe>/*.wav (script 01)
# Saída:   ~/Data/anuraset/derived/classificador/anuraset_4spp.tflite e os
#          arquivos de parâmetros e métricas que o birdnet-train escreve
# Rodar com: bash data-raw/02_treinar_classificador.sh
set -euo pipefail

# ⚙️ Settings ------------------------------------------------------------------
BIRDNET_BIN="$HOME/.venvs/birdnet3/bin"  # BirdNET-Analyzer 3.0.0
BASE="3.0"           # base do BirdNET; o classificador só funciona com ela
THREADS=8            # núcleos (a máquina tem 18; deixamos folga)
EPOCHS=50            # padrão do birdnet-train
VAL_SPLIT=0.2        # fração dos arquivos de cada classe usada na validação
DERIVED="$HOME/Data/anuraset/derived"
OUT="$DERIVED/classificador/anuraset_4spp"

ts() { TZ=America/Campo_Grande date "+%Y-%m-%d %H:%M:%S %Z"; }
# 0. Modelo base. O birdnet baixa sozinho os 317 MB do Zenodo, mas o download
#    dele não retoma de onde parou e falha em conexões lentas. Se o zip já foi
#    baixado à parte (curl -C -, em MODELO_LOCAL), instalamos com o próprio
#    instalador do birdnet, que confere o sha256 antes de extrair.
MODELO_LOCAL="$HOME/Data/birdnet-models/BirdNET+_V3.0_Global_12K_FP32_Protobuf.zip"
if [ -f "$MODELO_LOCAL" ]; then
  echo "[$(ts)] 📦 instalando o modelo base a partir de $MODELO_LOCAL"
  "$BIRDNET_BIN/python" -I - "$MODELO_LOCAL" <<'PY'
import shutil, sys
import birdnet.utils.downloads as dl
from birdnet.acoustic.models.v3_0.pb import AcousticPBDownloaderV3_0 as M
local = sys.argv[1]
dl.download_file_tqdm = lambda url, dest, **kw: shutil.copyfile(local, dest)
if not M._check_model_files_available():
    M._download_model()
print("modelo base instalado:", M._check_model_files_available())
PY
fi

echo "[$(ts)] 🧠 treinando sobre a base BirdNET $BASE"
mkdir -p "$(dirname "$OUT")"
"$BIRDNET_BIN/birdnet-train" "$DERIVED/treino" \
  --birdnet "$BASE" -o "$OUT" -t "$THREADS" \
  --epochs "$EPOCHS" --val_split "$VAL_SPLIT" \
  --crop_mode center --model_save_mode replace --model_formats tflite
echo "[$(ts)] ✅ classificador em $OUT"
