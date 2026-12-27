# CHANGELOG

## 2026-12-18 22:00 America/Campo_Grande — Repositório criado

- Estrutura inicial: site Quarto (pt-BR), slides das aulas 1 e 2, página de
  práticas, script de checagem da instalação, scripts `data-raw/01`–`03` do
  recorte do AnuraSet e workflow de publicação no GitHub Pages.

## 2026-12-18 22:15 America/Campo_Grande — Roteiros das práticas 1 a 5

- `praticas/01-ler-saidas-birdnet.qmd` a `praticas/05-historicos-e-exportacao.qmd`
  (sheepdog), com três trilhas: curso, seus dados, exemplo. Menu de práticas no
  `_quarto.yml`.
- Código testado na trilha "exemplo" (dados simulados do sheepdog 3.4.1.9000);
  a prática 3 foi testada com vereditos falsos gerados só para o teste. A trilha
  do curso ainda não foi testada: depende do pacote de dados do AnuraSet.

## 2026-12-18 22:40 America/Campo_Grande — Links das funções para a documentação

- `filters/links-funcoes.lua` (filtro do Quarto): código inline como
  `select_clips()` vira link para a página de referência do sheepdog ou do
  crywolf. Mapa em `filters/funcoes.json`, gerado por
  `tools/gerar_links_funcoes.py` a partir dos `\alias{}` dos `.Rd` dos dois
  pacotes. Genéricos (`summary()`, `loo()`, `predict()`...) apontam para os
  métodos de `fp_occu`.
- `code-link: true` no html: as funções dentro dos blocos de código também
  viram links (downlit).

## 2026-12-18 23:00 America/Campo_Grande — Práticas 6 a 9 e recorte do AnuraSet

- `praticas/06-modelo-taxa-constante.qmd` a `praticas/09-fechar-o-ciclo.qmd`
  (crywolf), ligadas no índice e no menu. Trilha do curso no dia 2: curiango.
- Links do AnuraSet apontam para a página do projeto
  (https://soundclim.github.io/anuraweb/); o DOI do Zenodo fica como origem dos
  arquivos em `data-raw/README.md`.
- `data-raw/01_recorte_anuraset.py` rodado (log em `logs/01_recorte_anuraset.log`):
  604 gravações no conjunto do curso, 1844 eventos-alvo no gabarito; 2200 janelas
  de treino (400 por espécie, 600 Noise). Corrigido o sorteio das janelas
  (`groupby().apply()` descartava a coluna `classe`; a primeira rodada, errada,
  foi movida para fora do `derived/`).

## 2026-12-18 23:30 America/Campo_Grande — Pacote em FLAC, por sítio, para o Zenodo

- `data-raw/01`: conjunto do curso agora em FLAC (sem perda; conferido amostra a
  amostra contra o WAV em 13 gravações). Os WAV antigos saíram do `derived/`.
- `data-raw/02`: instala o modelo base do BirdNET 3.0 a partir de um zip baixado
  à parte, quando existir.
- Novo `data-raw/04_empacotar.py` e `data-raw/LEIA-ME-pacote.md`.
- `dados.qmd`: seção de download (DOI a definir).

## 2026-12-18 23:40 America/Campo_Grande — Rascunho no Zenodo

- `data-raw/05_zenodo_deposito.R` (zen4R 0.10.6): criou o rascunho 25403124 com DOI
  reservado 10.5281/zenodo.25403124 (não publicado); id em
  `data-raw/zenodo-deposito.txt`. Rodar de novo sobe os zips que faltam.

## 2026-12-19 00:20 America/Campo_Grande — Prática 10: matrizes de comunidade

- `praticas/10-matrizes-de-comunidade.qmd`: calibração com brms →
  `history_draws()` → `community_matrices_draws()` → PCoA por sorteio com
  Procrustes; rota do crywolf (`fp_occu_ms_dyn()`, `fp_state_draws()`) como
  nota. Testada na trilha "exemplo" do sheepdog. Dia 2: a prática 10 ocupa
  16:15–17:00, e a clínica junta-se ao encerramento.

## 2026-12-19 00:40 America/Campo_Grande — Classificador, análise, pacote e teste da trilha do curso

- `02`: classificador treinado (early stopping na época 10, pesos da época 5;
  val_AUPRC 0,88, otimista). `03`: 9.534 predições (≥ 0,1) nos 4 sítios.
- `04`: 4 zips por sítio (350–748 MB) e o comum (75 MB); log em `logs/04_empacotar.log`.
- Trilha do curso testada a partir dos zips descompactados: práticas 1, 2, 4 e 5
  rodam. Na 3, a comparação com o gabarito roda; para a 4 e a 5, os vereditos do
  teste vieram do gabarito (só para o teste). `target_total = 3` dá 82 clipes por
  pessoa. A pasta de espécie é o código do AnuraSet; a tabela de correspondência
  da prática 4 saiu.

## 2026-12-19 10:48 America/Campo_Grande — Seção do El Silencio na prática 10

- `praticas/10-matrizes-de-comunidade.qmd`: nova seção 6 (núcleo vazio e núcleo com `min_n = 5` no El Silencio).
- `data-raw/elsilencio/README.md`: título e uso no curso atualizados.

## 2026-12-19 11:00 America/Campo_Grande — Citação do preprint na prática 8

- `praticas/08-taxa-fp-loo-predicao.qmd`: placeholder trocado pelo DOI do bioRxiv (10.64898/2026.12.11.773427, conferido no Crossref); números antigos da simulação trocados pela síntese do resumo do preprint.

## 2026-12-19 11:10 America/Campo_Grande — Slides reescritos com esquemas e figuras dos preprints

- Aulas 1 e 2 reescritas; versões anteriores arquivadas em `archive/slides-v1/`.
- Novo deck `slides/03-relatar-e-estender.qmd` (encerramento), no menu e no cronograma.
- `slides/figuras/`: figuras das vinhetas do sheepdog e do crywolf, dos dois preprints (bioRxiv e EcoEvoRxiv) e de Piatti et al. 2026 (CC BY); origem e licença em `FONTES.md`.
- `slides/figuras/R/esquemas.R`: cinco esquemas novos no estilo de ícones do sheepdog (cópia dos ícones em `R/icones_sheepdog.R`).
- `slides/estilo.css`: estilo comum dos decks.

## 2026-12-19 11:18 America/Campo_Grande — Figuras de Katsis et al. 2025 nos slides

- `slides/figuras/katsis2025_fig3_limiar.png` (deck de encerramento) e `katsis2025_fig4a_verificacao.png` (Aula 1), CC BY 4.0; registradas em `FONTES.md`.
- Aula 1 ganhou o slide sobre as recomendações do artigo de limiares (Box 2, sem números).
- Rhinehart et al. 2022 e Ogawa et al. 2025 ficaram de fora: Wiley e PMC/Europe PMC bloqueiam download automático.

## 2026-12-19 11:20 America/Campo_Grande — Figuras de Rhinehart et al. 2022 e Ogawa et al. 2025 no encerramento

- Três slides novos ("Sem limiar") no deck de encerramento: `rhinehart2022_fig1_mistura.png`, `ogawa2025_fig1a_modelos.png` (painel recortado) e `ogawa2025_fig3_mapas.png`, CC BY 4.0; extraídas dos PDFs que o Diogo baixou; registradas em `FONTES.md`.

## 2026-12-19 11:51 America/Campo_Grande — Prática 10 na trilha exemplo

- `praticas/10-matrizes-de-comunidade.qmd`: dados de exemplo do sheepdog para todos; `cell_status(..., detections = det)` com nota sobre a versão 3.4.1.9001; seção 6 reescrita com o `cell_status()` novo (sem filtro manual nem referência à issue aberta).

## 2026-12-19 11:58 America/Campo_Grande — Dicionário das tabelas do BirdNET

- `data-raw/README.md`: dicionário das tabelas de seleção (saída de 03) e contagens de predições por sítio, espécie e faixa de escore, no lugar do `[A DEFINIR]`.

## 2026-12-19 12:01 America/Campo_Grande — Depósito do Zenodo publicado; logs fora do git

- Depósito 10.5281/zenodo.25403124 publicado pelo Diogo (v1.0.0, CC BY 4.0); md5 dos 6 arquivos conferidos contra os zips locais. `dados.qmd` sem o aviso de rascunho, com o tamanho real do zip comum (75 MB) e a citação do depósito.
- `.gitignore`: `/logs/*.log` (logs de execução dos scripts de data-raw ficam só no disco).

## 2026-12-22 07:49 America/Campo_Grande — Dia 0: aula e prática sobre dados e classificadores

- Novos `slides/00-dados-e-classificadores.qmd` e `praticas/00-dados-e-classificador.qmd`, com `annotations_to_clips()`; no menu, no índice, no cronograma e na página inicial.
- Prática testada com os zips do Zenodo e o sheepdog 3.4.1.9001: trilha do curso (partes 1 a 6) no INCT20955 e partes 1 a 5 no INCT4, com marcas do Audacity fabricadas a partir do gabarito, só para o teste. A leitura do Raven foi testada só com uma tabela sintética.
- Figuras: três esquemas novos em `esquemas.R` e `anuraset_espectrograma_anotado.png` (`espectrograma_anotado.R`).
- `preparacao.qmd` e `checar_instalacao.R`: sheepdog do R-universe, pacotes auxiliares e aviso se faltar `annotations_to_clips()`.
- `filters/funcoes.json`: entrada de `annotations_to_clips()`.

## 2026-12-23 18:57 America/Campo_Grande — Versão remota e formulário

- Nova página `cronograma-remoto.qmd`, no menu.
- `divulgacao/formulario_inscricao.gs`: Apps Script que cria o formulário de inscrição e a planilha de respostas. Testado só com um simulador do FormApp, não no Google.
- `slides/webinar.qmd`: deck do webinar (1h15), com roteiro nas notas, no menu Slides. Figuras novas: curiango com e sem falsos positivos (ajustes refeitos com 1 noite em cada 4), precisão por escore no INCT20955 e captura do `run_app()`.

## 2026-12-27 13:22 America/Campo_Grande — Webinar: curiango com todas as noites

- `curiango_com_sem_fp.R` usa agora `passo <- 1` (1.753 sítios-noite, 97.806 minutos). Ocupação: 26% supondo zero falsos positivos, 10% com o crywolf (antes, com 1 noite em cada 4: 25% e 7%); p10 = 0,42% por minuto. Figura, slides e notas atualizados.

## 2026-12-27 14:31 America/Campo_Grande — Webinar: curiango com o modelo da Fig. 7 do preprint

- `curiango_com_sem_fp.R`: detecção com BIO e ACI e efeito aleatório do
  gravador, a especificação da Fig. 7 de Provete et al. (2026). O ajuste do
  crywolf usa 3000 iterações por cadeia depois do aquecimento, porque com 1000
  o R-hat do intercepto da detecção foi 1,013; com 3000, o máximo foi 1,003.
- Ocupação: 30% supondo zero falsos positivos, 14% com o crywolf (antes, com
  detecção constante, 26% e 10%). Taxa de falsos positivos: 0,35% por minuto.
- As notas não afirmam mais um efeito do luar: o intervalo mal exclui o zero, e
  Piatti et al. (2026) não acharam associação consistente.
- A vinheta do crywolf dá valores um pouco diferentes porque inclui as 239
  gravações do `test_set` 3, escolhidas pelo classificador.

## 2026-12-27 15:28 America/Campo_Grande — Link do formulário de inscrição

- Formulário publicado no Google Forms; link em `cronograma-remoto.qmd`, `preparacao.qmd` (seção 6) e no fim de `slides/webinar.qmd`.

## 2026-12-27 15:33 America/Campo_Grande — Nivelamento com o curso da Larissa

- Nova seção "Nivelamento" em `preparacao.qmd`, com links para os capítulos do curso virtual da Larissa Sayuri Moreira Sugai (https://lsmsugai.github.io/bioacustica/). Chamadas em `index.qmd`, `cronograma.qmd` e `cronograma-remoto.qmd`.
