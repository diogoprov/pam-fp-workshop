# %% 🔗 Gera o mapa função -> página de referência dos pacotes
# ==============================================================================
# Objetivo: montar filters/funcoes.json, que o filtro filters/links-funcoes.lua
#   usa para transformar `funcao()` do texto em link para a documentação.
# Entrada: os arquivos man/*.Rd dos repositórios locais do sheepdog e do
#   crywolf (os \alias{} de cada .Rd viram entradas; a página do pkgdown tem o
#   nome do .Rd). Páginas com \keyword{internal} ficam de fora.
# Saída: filters/funcoes.json
# Rodar com: python3 tools/gerar_links_funcoes.py  (refazer quando os pacotes
#   ganharem ou renomearem funções)

# %% ⚙️ Settings
# ==============================================================================
from pathlib import Path

PACOTES = {  # nome -> (pasta local do repositório, URL da referência no pkgdown)
    "sheepdog": (Path.home() / "GitHub/birdnet-validation-sampler",
                 "https://provetelab.org/sheepdog/reference/"),
    "crywolf": (Path.home() / "GitHub/crywolf",
                "https://provetelab.org/crywolf/reference/"),
}
# Genéricos citados sem classe no curso (summary(), loo() ...) apontam para os
# métodos de fp_occu, que é o objeto usado nas práticas.
GENERICOS = {
    "summary": ("crywolf", "fp_occu-methods"),
    "print": ("crywolf", "fp_occu-methods"),
    "coef": ("crywolf", "fp_occu-methods"),
    "predict": ("crywolf", "fp_occu-methods"),
    "loo": ("crywolf", "fp_occu-methods"),
    "as_draws_df": ("crywolf", "fp_occu-methods"),
    "simulate": ("crywolf", "simulate.fp_occu"),
    "plot": ("crywolf", "plot.fp_occu"),
}
SAIDA = Path(__file__).resolve().parent.parent / "filters/funcoes.json"

# %% 1️⃣ Ler os aliases
# ==============================================================================
import json
import re

mapa: dict[str, dict[str, str]] = {}
for pkg, (pasta, url) in PACOTES.items():
    for rd in sorted((pasta / "man").glob("*.Rd")):
        txt = rd.read_text()
        if "\\keyword{internal}" in txt:
            continue
        for alias in re.findall(r"\\alias\{([^}]*)\}", txt):
            if alias in mapa and mapa[alias]["pkg"] != pkg:
                raise SystemExit(f"❌ alias em dois pacotes: {alias}")
            mapa[alias] = {"pkg": pkg, "url": f"{url}{rd.stem}.html"}

for nome, (pkg, pagina) in GENERICOS.items():
    mapa[nome] = {"pkg": pkg, "url": f"{PACOTES[pkg][1]}{pagina}.html"}

SAIDA.write_text(json.dumps(dict(sorted(mapa.items())), indent=1, ensure_ascii=False))
print(f"✅ {len(mapa)} funções em {SAIDA}")
