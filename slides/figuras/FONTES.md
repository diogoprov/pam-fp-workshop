# Figuras dos slides: origem e licença

Copiadas em 19/12/2026. Ao refazer uma figura na origem, copie de novo e atualize esta tabela.

## Esquemas novos do curso

`esquema_*.png` foram desenhados por `slides/figuras/R/esquemas.R`. Os ícones vêm de uma cópia de `data-raw/schematic_icons.R` do sheepdog (`R/icones_sheepdog.R`, commit `1447622`). Os valores desses esquemas são ilustrativos, não dados.

Para redesenhar, rode a partir da raiz:

```
Rscript slides/figuras/R/esquemas.R
```

O nome do clipe em `esquema_nome_clipe.png` é o de um clipe real da prática 0.

## Figura com dados do AnuraSet

`anuraset_espectrograma_anotado.png`: trecho de `INCT4_20200318_230000` e os rótulos fortes de *Boana faber*, do pacote do curso (doi:10.5281/zenodo.25403124; origem: AnuraSet, Cañas et al. 2023, doi:10.1038/s41597-023-02666-2), CC BY. Desenhada por `slides/figuras/R/espectrograma_anotado.R`, que precisa dos zips comum e INCT4.

## Vinhetas e site dos pacotes

| Arquivo | Origem | Licença |
|---|---|---|
| `sheepdog_*.png` | `pkgdown/assets/figures/` do sheepdog (diogoprov/sheepdog, commit `1447622`), esquemas baseados nos desenhos de Larissa S. M. Sugai | GPL-3 (pacote) |
| `sheepdog_pipeline.png` | `man/figures/pipeline.png` do sheepdog | GPL-3 |
| `sheepdog_sampling-designs.svg` | `vignettes/figures/` do sheepdog | GPL-3 |
| `crywolf_*-dag.png` | `vignettes/` do crywolf (commit `34d89cf`) | GPL-3 |

## Preprints e artigos (CC BY 4.0, atribuição na legenda de cada slide)

| Arquivo | Fonte |
|---|---|
| `crywolf-preprint_fig1_dag.png` … `fig7_curiango.png` | Provete, Rhinehart, Piatti & Sugai (2026), bioRxiv, doi:10.64898/2026.12.11.773427, Figs. 1–7. Os arquivos vêm de `manuscript/figures/` do compêndio fpcalib (commit `5658bf7`). A Fig. 2 é a versão enxuta (`Fig2_simulation_scheme_lean`). |
| `sheepdog-preprint_fig1_fluxo.png`, `sheepdog-preprint_fig2_curiango.png` | Provete, Piatti & Sugai (2026), EcoEvoRxiv, doi:10.32942/x2h99s, Figs. 1 e 2, extraídas do PDF do preprint com `pdfimages` |
| `piatti2026_fig3_desempenho.jpg`, `piatti2026_fig4_efeitos.png` | Piatti et al. (2026), *Journal of Avian Biology*, e03737, doi:10.1002/jav.03737, Figs. 3 e 4, extraídas do PDF publicado (CC BY 4.0, conferido no Crossref) |
| `katsis2025_fig3_limiar.png`, `katsis2025_fig4a_verificacao.png` | Katsis et al. (2025), *Scientific Reports*, 15, 14700, doi:10.1038/s41598-025-95207-3, Fig. 3 e painel (a) da Fig. 4, extraídas com `pdfimages` do PDF do site da Nature (licença CC BY 4.0 declarada no artigo e no Crossref) |
| `rhinehart2022_fig1_mistura.png` | Rhinehart, Turek & Kitzes (2022), *Methods in Ecology and Evolution*, 13, 1778–1789, doi:10.1111/2041-210x.13905, Fig. 1, extraída com `pdfimages` do PDF publicado (baixado pelo Diogo; CC BY 4.0 declarada no artigo e no Crossref) |
| `ogawa2025_fig1a_modelos.png`, `ogawa2025_fig3_mapas.png` | Ogawa et al. (2025), *Ecology*, 106, e70086, doi:10.1002/ecy.70086, painel (a) da Fig. 1 (recortado) e Fig. 3, extraídas com `pdfimages` do PDF publicado (baixado pelo Diogo; CC BY 4.0 declarada no artigo e no Crossref) |

## Webinar

| Arquivo | Fonte |
|---|---|
| `curiango_com_sem_fp.png` | `R/curiango_com_sem_fp.R`; dados `curiango` do crywolf (Piatti et al. 2026, CC BY 4.0) |
| `anuraset_precisao_por_escore.png` | `R/precisao_por_escore.R`; recorte do AnuraSet no Zenodo, doi:10.5281/zenodo.25403124 |
| `sheepdog_calibracao_exemplo.png` | `R/calibracao_exemplo.R`; dados de exemplo do sheepdog |
| `crywolf-preprint_fig4cd_intervalos.png` | Recorte (painéis c e d) de `crywolf-preprint_fig4_intervalos.png`, CC BY 4.0 |
| `sheepdog_run_app.png` | Captura do `run_app()` do sheepdog com clipes do sítio INCT4 |
