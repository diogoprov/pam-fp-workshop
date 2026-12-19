# anuraset-curso: recorte do AnuraSet para o mini-curso sheepdog + crywolf

Material do mini-curso *Monitoramento acústico passivo com falsos positivos:
do escore do BirdNET ao modelo de ocupação* (https://provetelab.org/pam-fp-workshop/).

## Como usar

1. Baixe `anuraset-curso-comum.zip` e o zip de pelo menos um sítio
   (`anuraset-curso-INCT20955.zip` é o único com as quatro espécies).
2. Descompacte todos **na mesma pasta**, a pasta onde você vai rodar as
   práticas. Eles se juntam em `anuraset-curso/`.
3. Confira com `SHA256SUMS.txt` (por exemplo, `shasum -a 256 -c SHA256SUMS.txt`).

## Conteúdo

| Caminho | O que é |
|---|---|
| `audio/<sítio>/*.flac` | Gravações de 1 min, 22,05 kHz, estéreo, FLAC sem perda. Nome: `<sítio>_<AAAAMMDD>_<HHMMSS>.flac` |
| `birdnet/<sítio>/BirdNET_SelectionTable.txt` | Predições do classificador (escore ≥ 0,1), formato tabela de seleção do Raven; `Begin Path` relativo à pasta onde os zips foram descompactados |
| `gabarito.csv` | Rótulos fortes das quatro espécies-alvo nas gravações do curso: `recording`, `start`, `end` (s), `code`, `quality` (L, M, H), `site`, `species` |
| `classificador/` | Classificador customizado (BirdNET-Analyzer 3.0.0, base BirdNET 3.0) treinado para as quatro espécies |

Espécies-alvo: *Physalaemus cuvieri* (PHYCUV), *Dendropsophus minutus*
(DENMIN), *Leptodactylus latrans* (LEPLAT) e *Boana faber* (BOAFAB).

## Origem e divisão

O áudio e os rótulos vêm do AnuraSet (Cañas et al. 2023;
https://soundclim.github.io/anuraweb/; arquivos do Zenodo,
doi:10.5281/zenodo.8342596). Das gravações com rótulos fortes, metade de cada
sítio (sorteio com semente 2026) foi usada para treinar o classificador e não
está aqui; a outra metade forma este conjunto. O classificador nunca viu
estas gravações.

Os scripts que montam o pacote estão em `data-raw/` do repositório
https://github.com/diogoprov/pam-fp-workshop.

## Limites do gabarito

Os rótulos fortes do AnuraSet marcam cantos audíveis para os anotadores. Um
canto fraco não rotulado pode aparecer como "falso positivo" ao comparar com o
gabarito. Use o gabarito como referência, não como verdade absoluta.

## Licença e citação

CC BY, a licença do depósito original do AnuraSet. Ao usar, cite:

- Cañas, J. S., et al. (2023). A dataset for benchmarking Neotropical anuran
  calls identification in passive acoustic monitoring. *Scientific Data*, 10,
  771. https://doi.org/10.1038/s41597-023-02666-2
- este depósito: Provete, D. B., & Piatti, L. (2026). anuraset-curso. Zenodo.
  https://doi.org/10.5281/zenodo.25403124
