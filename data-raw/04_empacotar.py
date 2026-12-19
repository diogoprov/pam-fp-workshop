# %% 📦 Empacotar o recorte do AnuraSet para o depósito do curso
# ==============================================================================
# Objetivo: montar os zips que os participantes baixam (depósito no Zenodo):
#   - anuraset-curso-<SÍTIO>.zip (um por sítio): o áudio FLAC do sítio e a
#     tabela de seleção do classificador para esse sítio;
#   - anuraset-curso-comum.zip: gabarito, classificador, LEIA-ME e
#     checksums.
#   Todos se descompactam na mesma pasta `anuraset-curso/`, que fica ao lado
#   dos scripts das práticas. Os caminhos do áudio nas tabelas (Begin Path)
#   são reescritos como relativos (`anuraset-curso/audio/<sítio>/<arquivo>`),
#   para funcionar em qualquer máquina.
# Entradas (de ~/Data/anuraset/derived/, scripts 01 a 03):
#   curso/audio/<sítio>/*.flac, curso/birdnet/<sítio>/BirdNET_SelectionTable.txt,
#   curso/gabarito.csv, classificador/anuraset_4spp*
# Saídas: ~/Data/anuraset/derived/pacote/*.zip e SHA256SUMS.txt
# Rodar com: ~/.venvs/birdnet3/bin/python -I data-raw/04_empacotar.py

# %% ⚙️ Settings
# ==============================================================================
from pathlib import Path

DERIVED = Path.home() / "Data/anuraset/derived"
OUT = DERIVED / "pacote"
RAIZ = "anuraset-curso"           # pasta criada ao descompactar
LEIAME = Path(__file__).resolve().parent / "LEIA-ME-pacote.md"
OVERWRITE = False                 # True refaz zips já escritos

# %% 📦 Imports e funções
# ==============================================================================
import hashlib
import zipfile
from datetime import datetime
from zoneinfo import ZoneInfo

import pandas as pd


def log(msg: str) -> None:
    now = datetime.now(ZoneInfo("America/Campo_Grande")).strftime("%Y-%m-%d %H:%M:%S %Z")
    print(f"[{now}] {msg}", flush=True)


def write_zip(dest: Path, members: list[tuple[str, Path | bytes]]) -> None:
    """Escreve o zip num arquivo temporário e renomeia no fim (atômico).

    FLAC já é comprimido: vai com ZIP_STORED; o resto, com DEFLATE.
    """
    tmp = dest.with_name(dest.name + ".tmp")
    with zipfile.ZipFile(tmp, "w") as z:
        for arcname, src in members:
            comp = zipfile.ZIP_STORED if arcname.endswith(".flac") else zipfile.ZIP_DEFLATED
            if isinstance(src, bytes):
                z.writestr(arcname, src, compress_type=comp)
            else:
                z.write(src, arcname, compress_type=comp)
    tmp.replace(dest)


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with path.open("rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


OUT.mkdir(parents=True, exist_ok=True)
sites = sorted(p.name for p in (DERIVED / "curso/audio").iterdir() if p.is_dir())
log(f"📍 sítios: {sites}")

# %% 1️⃣ Um zip por sítio
# ==============================================================================
for site in sites:
    dest = OUT / f"{RAIZ}-{site}.zip"
    if dest.exists() and not OVERWRITE:
        log(f"⏭️ {dest.name} já existe")
        continue
    audio = sorted((DERIVED / "curso/audio" / site).glob("*.flac"))
    tab_path = DERIVED / "curso/birdnet" / site / "BirdNET_SelectionTable.txt"
    tab = pd.read_csv(tab_path, sep="\t")
    n_antes = len(tab)
    # Begin Path absoluto desta máquina -> relativo à pasta das práticas
    tab["Begin Path"] = [
        f"{RAIZ}/audio/{site}/{Path(p).name}" for p in tab["Begin Path"]
    ]
    faltam = set(tab["Begin Path"].map(lambda p: Path(p).name)) - {a.name for a in audio}
    if faltam:
        raise SystemExit(f"❌ {site}: {len(faltam)} arquivos da tabela sem áudio")
    assert len(tab) == n_antes
    members = [(f"{RAIZ}/audio/{site}/{a.name}", a) for a in audio]
    members.append((f"{RAIZ}/birdnet/{site}/BirdNET_SelectionTable.txt",
                    tab.to_csv(sep="\t", index=False).encode()))
    write_zip(dest, members)
    log(f"✅ {dest.name}: {len(audio)} gravações, {len(tab)} predições, "
        f"{dest.stat().st_size / 1e6:.0f} MB")

# %% 2️⃣ Zip comum
# ==============================================================================
dest = OUT / f"{RAIZ}-comum.zip"
if not dest.exists() or OVERWRITE:
    clf = sorted((DERIVED / "classificador").glob("anuraset_4spp*"))
    if not clf:
        raise SystemExit("❌ classificador não encontrado (script 02)")
    members = [(f"{RAIZ}/gabarito.csv", DERIVED / "curso/gabarito.csv"),
               (f"{RAIZ}/LEIA-ME.md", LEIAME)]
    members += [(f"{RAIZ}/classificador/{c.name}", c) for c in clf if c.is_file()]
    write_zip(dest, members)
    log(f"✅ {dest.name}: {dest.stat().st_size / 1e6:.1f} MB")

# %% 3️⃣ Checksums
# ==============================================================================
linhas = [f"{sha256(z)}  {z.name}" for z in sorted(OUT.glob("*.zip"))]
(OUT / "SHA256SUMS.txt").write_text("\n".join(linhas) + "\n")
log("🔐 SHA256SUMS.txt:\n" + "\n".join(linhas))
