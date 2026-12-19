# data-raw: recorte do AnuraSet para o curso

Scripts em ordem de execução. Entradas e saídas ficam **fora** do repositório.

| Script | Entrada | Saída |
|---|---|---|
| `01_recorte_anuraset.py` | `~/Data/anuraset/raw/raw_data.zip`, `strong_labels.zip` | `~/Data/anuraset/derived/{divisao.csv, treino/, treino_inventario.csv, curso/audio/, curso/gabarito.csv}` |
| `02_treinar_classificador.sh` | `derived/treino/` | `derived/classificador/anuraset_4spp.tflite` |
| `03_analisar_conjunto_curso.sh` | `derived/curso/audio/`, o classificador | `derived/curso/birdnet/<sítio>/` (tabelas de seleção) |
| `04_empacotar.py` | saídas de 01 a 03, `LEIA-ME-pacote.md` | `derived/pacote/anuraset-curso-<sítio>.zip`, `anuraset-curso-comum.zip`, `SHA256SUMS.txt` (para o Zenodo) |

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

## Conjunto do curso (saída de 01)

- 604 gravações de 1 min (metade das gravações com rótulo forte de cada sítio),
  em FLAC sem perda, 22,05 kHz, estéreo, como no original. Por sítio: INCT17
  173 (531 MB), INCT20955 217 (714 MB), INCT4 95 (334 MB), INCT41 119 (371 MB).
- `gabarito.csv`: 1844 eventos das quatro espécies-alvo. Colunas `recording`
  (nome sem extensão), `start` e `end` (s desde o início da gravação), `code`
  (código do AnuraSet), `quality` (L, M, H, do rótulo forte), `site`,
  `species`. Sem NA. Eventos por sítio e espécie:

  | Sítio | BOAFAB | DENMIN | LEPLAT | PHYCUV |
  |---|---|---|---|---|
  | INCT17 | 0 | 677 | 0 | 12 |
  | INCT20955 | 128 | 103 | 506 | 62 |
  | INCT4 | 139 | 0 | 59 | 0 |
  | INCT41 | 0 | 0 | 0 | 158 |

- Treino (saída de 01, não vai no pacote): 400 janelas de 3 s por espécie e
  600 de `Noise`.
- O pacote é depositado no Zenodo, com um zip por sítio e um comum; o
  `LEIA-ME-pacote.md` vai dentro do zip comum.

## Tabelas de seleção do BirdNET (saída de 03)

Uma tabela por sítio, `birdnet/<sítio>/BirdNET_SelectionTable.txt`
(separada por tabulação, formato de tabela de seleção do Raven), ao lado de
`birdnet.analyze-params.csv` com os parâmetros da análise. Configuração:
BirdNET-Analyzer 3.0.0, base BirdNET 3.0, classificador customizado
`anuraset_4spp.tflite`, janelas de 3 s sem sobreposição, escore mínimo 0,1
(baixo de propósito, para o curso ter escores baixos e altos), sensibilidade
1,0, sem filtro de espécies por local ou semana.

| Coluna | Conteúdo |
|---|---|
| `Selection` | número da linha dentro da tabela do sítio, a partir de 1 |
| `Begin Time (s)`, `End Time (s)` | tempo acumulado ao longo das gravações do sítio, como o Raven espera (0 a 12.925,6 s); para o tempo dentro da gravação use `File Offset (s)` |
| `Common Name` | código do AnuraSet: `BOAFAB`, `DENMIN`, `LEPLAT`, `PHYCUV` |
| `Scientific Name` | *Boana faber*, *Dendropsophus minutus*, *Leptodactylus latrans*, *Physalaemus cuvieri* |
| `Species Code` | `<nome científico>_<código>`, como o classificador nomeia as classes (ex.: `Boana faber_BOAFAB`) |
| `Confidence` | escore do classificador, 0,1 a 1,0 (mediana 0,42) |
| `View`, `Channel` | constantes (`Spectrogram 1`, `1`) |
| `File Offset (s)` | início da janela dentro da gravação: 0, 3, …, 57 s; 43 linhas em 60 s, porque algumas gravações passam um pouco de 60 s e a última janela tem cerca de 0,02 s |
| `Low Freq (Hz)`, `High Freq (Hz)` | constantes (0 e 11.025 Hz, a frequência de Nyquist a 22,05 kHz) |
| `Begin Path` | caminho do áudio; nas tabelas do pacote do Zenodo ele é relativo (`anuraset-curso/audio/<sítio>/<gravação>.flac`), e no disco local é absoluto |

Nenhuma coluna tem NA. Uma predição ausente não é um zero: significa escore
abaixo de 0,1 naquela janela e espécie.

Predições (9.534 no total) por sítio e espécie:

| Sítio | BOAFAB | DENMIN | LEPLAT | PHYCUV | Gravações com predição |
|---|---|---|---|---|---|
| INCT17 | 3 | 2465 | 89 | 420 | 168 de 173 |
| INCT20955 | 1042 | 458 | 2723 | 374 | 212 de 217 |
| INCT4 | 978 | 112 | 99 | 0 | 92 de 95 |
| INCT41 | 63 | 4 | 15 | 689 | 87 de 119 |

Por faixa de escore:

| Espécie | [0,1; 0,5) | [0,5; 0,9) | [0,9; 1] |
|---|---|---|---|
| BOAFAB | 1150 | 483 | 453 |
| DENMIN | 1559 | 539 | 941 |
| LEPLAT | 1635 | 917 | 374 |
| PHYCUV | 877 | 271 | 335 |

Compare com o `gabarito.csv`: há predições em células sítio × espécie sem
nenhum evento anotado (por exemplo, BOAFAB em INCT17 e DENMIN em INCT4). São
candidatas a falsos positivos, e é isso que a validação das práticas 2 a 4
mede. Contagens de 2026-12-19, lidas das tabelas em
`~/Data/anuraset/derived/curso/birdnet/`.
