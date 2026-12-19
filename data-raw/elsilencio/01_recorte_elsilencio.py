# %% 📦 Conjunto do curso a partir do El Silencio (matrizes de comunidade)
# ==============================================================================
# Propósito: converter as 770 gravações de 1 min do El Silencio
#   Multi-Taxonomic (Zenodo 10.5281/zenodo.17064353, CC BY 4.0) para FLAC,
#   uma pasta por sítio, e escrever o gabarito (rótulos fortes) e a lista de
#   espécies para o BirdNET.
# Entradas (somente leitura): ~/Data/elsilencio/raw/{H23,...}.zip,
#   strong_labels.csv, taxonomy_dict.csv (md5 conferidos contra o Zenodo)
# Saídas: ~/Data/elsilencio/derived/curso/
#   audio/<sítio>/<arquivo>.flac   áudio sem perda (FLAC 16 bits)
#   gabarito.csv                   rótulos fortes, com nome científico e grupo
#   species_list.txt               lista para o BirdNET (--slist)
#   species_list_fora.csv          espécies anotadas que o BirdNET 3.0 não tem
# Rodar com: ~/.venvs/birdnet3/bin/python -I data-raw/elsilencio/01_recorte_elsilencio.py

# %% ⚙️ Settings
# ==============================================================================
import io
import zipfile
from datetime import datetime
from pathlib import Path
from zoneinfo import ZoneInfo

import pandas as pd
import soundfile as sf

RAW = Path.home() / "Data/elsilencio/raw"
OUT = Path.home() / "Data/elsilencio/derived/curso"
OVERWRITE = False  # True refaz os FLAC já escritos
# Lista de espécies: só as identificadas no gabarito que o BirdNET 3.0
# conhece. Funciona como uma lista regional; sem ela o BirdNET devolve
# milhares de espécies que nenhum rótulo pode confirmar.
GRUPOS_BIRDNET = ["AVE", "ANU", "MAM"]
# Nomes do taxonomy_dict.csv que não batem com o BirdNET 3.0. Os três
# primeiros são erros de grafia no dicionário; Milvago -> Daptrius é mudança
# de gênero; "Saltator olivaceus" não existe, e lemos como S. olivascens
# (Olive-grey Saltator, que ocorre no norte da Colômbia): interpretação nossa,
# não do depósito. Schiffornis turdinus fica fora: o complexo foi dividido e
# não sabemos qual das espécies atuais é.
SINONIMOS = {
    "Baryptengus martii": "Baryphthengus martii",
    "Zimerius chrysops": "Zimmerius chrysops",
    "Phyllomyias griceiceps": "Phyllomyias griseiceps",
    "Milvago chimachima": "Daptrius chimachima",
    "Saltator olivaceus": "Saltator olivascens",
}


def ts() -> str:
    return datetime.now(ZoneInfo("America/Campo_Grande")).strftime("%Y-%m-%d %H:%M:%S %Z")


# %% 1. Gabarito
# ==============================================================================
rotulos = pd.read_csv(RAW / "strong_labels.csv")
taxa = pd.read_csv(RAW / "taxonomy_dict.csv")
# a coluna `date` mistura formatos; data e hora vêm do nome do arquivo
stamp = rotulos["file_name"].str.extract(r"_(\d{8}_\d{6})\.", expand=False)
gabarito = (
    rotulos
    .assign(
        recording=rotulos["file_name"].str.replace(r"\.wav$", "", case=False, regex=True),
        datetime=pd.to_datetime(stamp, format="%Y%m%d_%H%M%S"),
    )
    .merge(taxa.rename(columns={"Label": "label", "Group": "tax_group",
                                "Identification": "identification"}),
           on="label", how="left", validate="many_to_one")
    .assign(identified=lambda d: ~d["label"].str.startswith("SON")
            & (d["label"] != "UNKNOWN"))
    .loc[:, ["recording", "site", "datetime", "group", "label", "identification",
             "identified", "begin_time_s", "end_time_s", "low_freq_hz", "high_freq_hz"]]
    .rename(columns={"begin_time_s": "start", "end_time_s": "end"})
)
assert gabarito["datetime"].notna().all(), "nome de arquivo fora do padrão"
print(f"[{ts()}] 📋 gabarito: {len(gabarito)} eventos, "
      f"{gabarito['recording'].nunique()} gravações, "
      f"{gabarito.loc[gabarito['identified'], 'label'].nunique()} táxons identificados")

# %% 2. Lista de espécies para o BirdNET
# ==============================================================================
from birdnet_analyzer.model_utils import acoustic_species_list  # noqa: E402

rotulos_bn = acoustic_species_list("3.0")
por_cientifico = {r.split("_", 1)[0]: r for r in rotulos_bn}
alvo = (
    gabarito
    .loc[gabarito["identified"] & gabarito["group"].isin(GRUPOS_BIRDNET),
         ["group", "label", "identification"]]
    .drop_duplicates()
    .assign(birdnet=lambda d: d["identification"]
            .replace(SINONIMOS)
            .map(por_cientifico))
)
OUT.mkdir(parents=True, exist_ok=True)
(OUT / "species_list.txt").write_text(
    "\n".join(sorted(alvo["birdnet"].dropna())) + "\n", encoding="utf-8")
alvo.loc[alvo["birdnet"].isna()].to_csv(OUT / "species_list_fora.csv", index=False)
print(f"[{ts()}] 🐦 lista: {alvo['birdnet'].notna().sum()} de {len(alvo)} "
      f"táxons no BirdNET 3.0 (por grupo: "
      f"{alvo.dropna(subset=['birdnet']).groupby('group').size().to_dict()})")

# O gabarito leva o rótulo do BirdNET, para cruzar com as detecções
gabarito = gabarito.merge(alvo[["label", "birdnet"]], on="label", how="left")
gabarito.to_csv(OUT / "gabarito.csv", index=False)

# %% 3. Áudio em FLAC
# ==============================================================================
for z in sorted(RAW.glob("H*.zip")):
    site = z.stem
    dest = OUT / "audio" / site
    dest.mkdir(parents=True, exist_ok=True)
    n = 0
    with zipfile.ZipFile(z) as za:
        wavs = [m for m in za.namelist() if m.lower().endswith(".wav")
                and not Path(m).name.startswith("._")]
        for m in wavs:
            alvo_flac = dest / (Path(m).stem + ".flac")
            if alvo_flac.exists() and not OVERWRITE:
                sr = sf.info(alvo_flac).samplerate
                n += 1
                continue
            x, sr = sf.read(io.BytesIO(za.read(m)), dtype="int16")
            tmp = alvo_flac.with_suffix(".tmp.flac")
            sf.write(tmp, x, sr, format="FLAC", subtype="PCM_16")
            tmp.rename(alvo_flac)  # escrita atômica
            n += 1
    print(f"[{ts()}] 🎧 {site}: {n} de {len(wavs)} gravações em FLAC ({sr} Hz)")

# Duas gravações anotadas não vêm nos zips do depósito: ficam no gabarito,
# marcadas com has_audio = False, para ninguém contá-las como esforço.
com_audio = {p.stem for p in (OUT / "audio").glob("*/*.flac")}
gabarito = gabarito.assign(has_audio=gabarito["recording"].isin(com_audio))
gabarito.to_csv(OUT / "gabarito.csv", index=False)
sem_audio = sorted(gabarito.loc[~gabarito["has_audio"], "recording"].unique())
print(f"[{ts()}] ⚠️ gravações do gabarito sem áudio no depósito: {sem_audio}")
