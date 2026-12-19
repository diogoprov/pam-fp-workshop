# El Silencio: demonstração do limite das matrizes de comunidade

Fonte: El Silencio Multi-Taxonomic (Zenodo 10.5281/zenodo.17064353, CC BY 4.0),
baixado em 19/12/2026 para `~/Data/elsilencio/raw/` (md5 conferidos).

| Script | Faz | Saída em `~/Data/elsilencio/derived/curso/` |
|---|---|---|
| `01_recorte_elsilencio.py` | WAV → FLAC 16 bits; gabarito; lista de espécies | `audio/<sítio>/*.flac` (770; 2,5 GB), `gabarito.csv`, `species_list.txt` (94 táxons), `species_list_fora.csv` |
| `02_analisar_birdnet.sh` | BirdNET 3.0 padrão com `--slist`, `min_conf` 0,1 | `birdnet/<sítio>/BirdNET_SelectionTable.txt` (11.327 predições, 80 espécies) |

Gravações: 7 sítios × 110 arquivos de 1 min (48 kHz, mono), abril e maio de
2023, 05–07 h e 17–19 h. Duas gravações anotadas não vêm nos zips
(`H23_20230427_060000`, `H64_20230424_065000`): ficam no gabarito com
`has_audio = FALSE`.

`gabarito.csv`: `recording`, `site`, `datetime` (do nome do arquivo; a coluna
`date` original mistura formatos), `group` (AVE, ANU, INS, MAM), `label`,
`identification`, `identified` (FALSE para sonótipos e UNKNOWN), `start`,
`end` (s), `low_freq_hz`, `high_freq_hz`, `birdnet` (rótulo do BirdNET 3.0;
NA fora da lista), `has_audio`.

Nomes corrigidos ao cruzar com o BirdNET (script 01, `SINONIMOS`): três
erros de grafia do dicionário, *Milvago* → *Daptrius chimachima*, e *Saltator
olivaceus* lido como *S. olivascens* (interpretação nossa).

Cuidado: aves rotuladas como UNKNOWN fazem um verdadeiro positivo do BirdNET
parecer falso positivo quando o gabarito serve de revisor.

Uso no curso (decidido em 19/12/2026): demonstração do instrutor na seção 6
da prática 10, sobre quando o núcleo de espécies não se forma e o núcleo
escolhido pelo analista com `min_n = 5`. A prática segue com
os dados de exemplo do sheepdog. Estes dados não vão para o Zenodo do curso.
