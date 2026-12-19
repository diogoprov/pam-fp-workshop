# %% 📋 Recorte do AnuraSet para o mini-curso
# ==============================================================================
# Objetivo: separar as gravações do AnuraSet em dois conjuntos disjuntos,
#   por sítio:
#   - "treino": dele saem janelas de 3 s das quatro espécies-alvo e de ruído
#     (Noise), para treinar o classificador customizado do BirdNET 3.0
#     (script 02);
#   - "curso": gravações inteiras de 1 min, que o classificador vai analisar
#     (script 03) e que os participantes vão amostrar, ouvir e calibrar.
#     Os rótulos fortes dessas gravações viram o gabarito.
# Entradas (somente leitura, fora do repositório):
#   ~/Data/anuraset/raw/raw_data.zip, strong_labels.zip, weak_labels.csv
#   (Cañas et al. 2023, Zenodo doi:10.5281/zenodo.8342596).
# Saídas (fora do repositório, em ~/Data/anuraset/derived/):
#   treino/<classe>/*.wav    janelas de 3 s por classe, para o birdnet-train
#   curso/audio/<sítio>/*.flac gravações do conjunto do curso (FLAC, sem perda)
#   curso/gabarito.csv       rótulos fortes das espécies-alvo no conjunto do curso
#   divisao.csv              gravação -> conjunto (treino ou curso)
#   treino_inventario.csv    uma linha por janela de treino
# Rodar com: ~/.venvs/birdnet3/bin/python data-raw/01_recorte_anuraset.py

# %% ⚙️ Settings
# ==============================================================================
from pathlib import Path

SEED = 2026  # semente da divisão treino/curso e do sorteio de janelas
TARGETS = {  # código do AnuraSet -> nome científico (species.csv do depósito)
    "PHYCUV": "Physalaemus cuvieri",
    "DENMIN": "Dendropsophus minutus",
    "LEPLAT": "Leptodactylus latrans",
    "BOAFAB": "Boana faber",
}
FRAC_TREINO = 0.5      # fração das gravações de cada sítio que vai para o treino
WIN = 3.0              # janela do BirdNET, em segundos
MAX_WIN_POR_EVENTO = 3 # coros longos rendem no máximo 3 janelas por evento
MAX_WIN_CLASSE = 400   # teto de janelas por espécie (equilibra as classes)
N_NOISE = 600          # janelas sem nenhuma espécie-alvo rotulada
OVERWRITE = False      # True refaz tudo; False pula arquivos já escritos

RAW = Path.home() / "Data/anuraset/raw"
OUT = Path.home() / "Data/anuraset/derived"

# %% 📦 Imports e funções de registro
# ==============================================================================
import io
import zipfile
from datetime import datetime
from zoneinfo import ZoneInfo

import numpy as np
import pandas as pd
import soundfile as sf


def log(msg: str) -> None:
    now = datetime.now(ZoneInfo("America/Campo_Grande")).strftime("%Y-%m-%d %H:%M:%S %Z")
    print(f"[{now}] {msg}", flush=True)


def write_atomic(path: Path, data: np.ndarray, sr: int) -> None:
    """Escreve em arquivo temporário e renomeia, para nunca deixar wav parcial."""
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_suffix(".tmp.wav")
    sf.write(tmp, data, sr, subtype="PCM_16")
    tmp.replace(path)


# %% 1️⃣ Rótulos fortes
# ==============================================================================
# Cada .txt tem: início (s), fim (s), CÓDIGO_QUALIDADE (L, M ou H).
# O nome da pasta do sítio INCT04 é "INCT4" nos rótulos fortes e "INCT04" no
# áudio e nos rótulos fracos; normalizamos tudo para o nome do arquivo de áudio,
# que começa com o sítio (ex.: INCT17_20191113_040000).
zl = zipfile.ZipFile(RAW / "strong_labels.zip")
rows = []
for name in zl.namelist():
    if not name.endswith(".txt"):
        continue
    rec = Path(name).stem
    for line in zl.read(name).decode().splitlines():
        parts = line.strip().split("\t")
        if len(parts) < 3:
            continue
        code, quality = parts[2].rsplit("_", 1)
        rows.append({"recording": rec, "start": float(parts[0]), "end": float(parts[1]),
                     "code": code, "quality": quality})
labels = pd.DataFrame(rows)
labels["site"] = labels["recording"].str.split("_").str[0]
log(f"🏷️ rótulos fortes: {len(labels)} eventos em {labels['recording'].nunique()} gravações")

# %% 2️⃣ Inventário do áudio
# ==============================================================================
za = zipfile.ZipFile(RAW / "raw_data.zip")
audio_members = {Path(n).stem: n for n in za.namelist() if n.lower().endswith(".wav")}
recs = pd.DataFrame({"recording": sorted(audio_members)})
recs["site"] = recs["recording"].str.split("_").str[0]
log(f"🎧 áudio: {len(recs)} gravações; por sítio: {recs['site'].value_counts().to_dict()}")

sem_audio = set(labels["recording"]) - set(recs["recording"])
if sem_audio:
    log(f"⚠️ {len(sem_audio)} arquivos de rótulo sem áudio correspondente; ficam de fora")

# Gravações sem nenhum rótulo forte não estão anotadas: não sabemos se estão
# vazias ou só não foram anotadas, então ficam de fora (não viram negativos).
anotadas = set(labels["recording"])
n_sem_rotulo = (~recs["recording"].isin(anotadas)).sum()
log(f"🕳️ {n_sem_rotulo} gravações de áudio sem arquivo de rótulo ficam de fora")
recs = recs[recs["recording"].isin(anotadas)].reset_index(drop=True)

# %% 3️⃣ Divisão treino/curso, por sítio
# ==============================================================================
# Sortear por gravação (não por janela) impede que a mesma gravação apareça no
# treino e no conjunto que os participantes avaliam.
rng = np.random.default_rng(SEED)
recs["conjunto"] = "curso"
for site, idx in recs.groupby("site").groups.items():
    idx = np.array(idx)
    n_tr = int(round(FRAC_TREINO * len(idx)))
    recs.loc[rng.choice(idx, size=n_tr, replace=False), "conjunto"] = "treino"
OUT.mkdir(parents=True, exist_ok=True)
recs.to_csv(OUT / "divisao.csv", index=False)
log(f"✂️ divisão: {recs.groupby(['site', 'conjunto']).size().to_dict()}")

# %% 4️⃣ Janelas de treino
# ==============================================================================
lab_tr = labels.merge(recs[recs["conjunto"] == "treino"][["recording"]], on="recording")
alvo = lab_tr[lab_tr["code"].isin(TARGETS)]

windows = []
for ev in alvo.itertuples():
    dur = ev.end - ev.start
    if dur <= WIN:
        starts = [max(0.0, (ev.start + ev.end) / 2 - WIN / 2)]  # janela centrada
    else:
        n = min(MAX_WIN_POR_EVENTO, int(dur // WIN))
        starts = list(ev.start + WIN * np.arange(n))
    for s in starts:
        windows.append({"recording": ev.recording, "site": ev.site,
                        "classe": f"{TARGETS[ev.code]}_{ev.code}", "start": round(s, 3)})
win = pd.DataFrame(windows).drop_duplicates(["recording", "classe", "start"])

# Equilibrar: no máximo MAX_WIN_CLASSE janelas por espécie, sorteadas
# (embaralha e pega as primeiras de cada classe; groupby().apply() descartaria
# a coluna `classe` no pandas atual).
win = (win.sample(frac=1, random_state=SEED)
          .groupby("classe")
          .head(MAX_WIN_CLASSE))

# Noise: janelas que não se sobrepõem a nenhum evento das espécies-alvo.
# Podem conter outras espécies de anuros: é isso que o classificador precisa
# aprender a rejeitar.
def livre(rec: str, s: float) -> bool:
    ev = alvo[alvo["recording"] == rec]
    return not ((ev["start"] < s + WIN) & (ev["end"] > s)).any()

tr_recs = recs[recs["conjunto"] == "treino"]["recording"].to_numpy()
noise = []
tentativas = 0
while len(noise) < N_NOISE and tentativas < 50 * N_NOISE:
    tentativas += 1
    rec = rng.choice(tr_recs)
    s = round(float(rng.uniform(0, 60 - WIN)), 3)
    if livre(rec, s):
        noise.append({"recording": rec, "site": rec.split("_")[0], "classe": "Noise", "start": s})
win = pd.concat([win, pd.DataFrame(noise)], ignore_index=True)
log(f"🪟 janelas de treino por classe: {win['classe'].value_counts().to_dict()}")

# %% 5️⃣ Escrever janelas e conjunto do curso
# ==============================================================================
cache: dict[str, tuple[np.ndarray, int]] = {}

def load(rec: str) -> tuple[np.ndarray, int]:
    if rec not in cache:
        cache.clear()  # mantém só uma gravação na memória
        cache[rec] = sf.read(io.BytesIO(za.read(audio_members[rec])), always_2d=False)
    return cache[rec]

win = win.sort_values(["recording", "start"]).reset_index(drop=True)
win["file"] = [f"treino/{r.classe}/{r.recording}_{r.start:07.3f}.wav" for r in win.itertuples()]
for i, r in enumerate(win.itertuples(), 1):
    path = OUT / r.file
    if path.exists() and not OVERWRITE:
        continue
    x, sr = load(r.recording)
    a = int(r.start * sr)
    seg = x[a:a + int(WIN * sr)]
    if len(seg) < int(WIN * sr):  # completa o fim da gravação com silêncio
        seg = np.pad(seg, [(0, int(WIN * sr) - len(seg))] + [(0, 0)] * (seg.ndim - 1))
    write_atomic(path, seg, sr)
    if i % 200 == 0:
        log(f"   {i}/{len(win)} janelas")
win.to_csv(OUT / "treino_inventario.csv", index=False)

curso = recs[recs["conjunto"] == "curso"]
for i, r in enumerate(curso.itertuples(), 1):
    # FLAC: sem perda, sem reamostrar e com os dois canais; o pacote cai de
    # ~3,2 GB (WAV) para ~2 GB.
    path = OUT / "curso/audio" / r.site / f"{r.recording}.flac"
    if path.exists() and not OVERWRITE:
        continue
    x, sr = sf.read(io.BytesIO(za.read(audio_members[r.recording])), always_2d=False)
    path.parent.mkdir(parents=True, exist_ok=True)
    tmp = path.with_name(path.stem + ".tmp.flac")
    sf.write(tmp, x, sr, format="FLAC", subtype="PCM_16")
    tmp.replace(path)
    if i % 100 == 0:
        log(f"   {i}/{len(curso)} gravações do curso")

gab = labels.merge(curso[["recording"]], on="recording")
gab = gab[gab["code"].isin(TARGETS)].assign(species=lambda d: d["code"].map(TARGETS))
gab.to_csv(OUT / "curso/gabarito.csv", index=False)
log(f"✅ curso: {len(curso)} gravações, {len(gab)} eventos-alvo no gabarito")
