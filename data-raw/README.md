# data-raw: recorte do AnuraSet para o curso

Scripts em ordem de execução. Entradas e saídas ficam **fora** do repositório.

| Script | Entrada | Saída |
|---|---|---|
| `01_recorte_anuraset.py` | `~/Data/anuraset/raw/raw_data.zip`, `strong_labels.zip` | `~/Data/anuraset/derived/{divisao.csv, treino/, treino_inventario.csv, curso/audio/, curso/gabarito.csv}` |
| `02_treinar_classificador.sh` | `derived/treino/` | `derived/classificador/anuraset_4spp.tflite` |
| `03_analisar_conjunto_curso.sh` | `derived/curso/audio/`, o classificador | `derived/curso/birdnet/<sítio>/` (tabelas de seleção) |

Ambiente: Python 3.12 em `~/.venvs/birdnet3` com `birdnet-analyzer==3.0.0`
(que traz `birdnet` 1.7.0), `numpy`, `pandas` e `soundfile`.

## Fonte

Cañas, J. S. et al. (2023). AnuraSet. Página do projeto:
<https://soundclim.github.io/anuraweb/>. Arquivos baixados do Zenodo,
doi:10.5281/zenodo.8342596.
Baixado em 2026-12-18: `raw_data.zip` (7,2 GB), `strong_labels.zip`,
`weak_labels.csv`, `species.csv`. Licença do registro no Zenodo: CC BY.

## Ressalvas conhecidas

- O sítio INCT04 aparece como `INCT4` nas pastas dos rótulos fortes; o script
  usa o prefixo do nome da gravação, que é consistente.
- Gravações sem arquivo de rótulo forte ficam de fora: não sabemos se estão
  vazias ou só não foram anotadas.
- As janelas de `Noise` podem conter outras espécies de anuros, de propósito.
- O `birdnet-train` separa a validação por arquivo, e cada janela é um arquivo.
  Por isso janelas vizinhas da mesma gravação podem cair em lados diferentes, e
  as métricas de validação do treino são otimistas. O teste honesto é o
  conjunto do curso, que vem de gravações disjuntas.

[A DEFINIR: dicionário de dados de `gabarito.csv` e das tabelas de seleção,
contagens finais e tamanho do pacote.]
