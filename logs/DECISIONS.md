# DECISIONS

## 2026-12-18 22:00 America/Campo_Grande — Dados públicos do dia 1: AnuraSet

AnuraSet (Cañas et al. 2023) é o conjunto principal da escuta e da calibração;
Western US soundscapes (Kahl et al. 2022) fica como alternativa para turmas de
ornitologia. Motivo: anuros do Brasil, rótulos fortes que servem de gabarito,
licença CC BY. O AnuraSet tem só 4 sítios, então não sustenta ocupação entre
sítios; a ocupação usa o curiango (Piatti et al. 2026).

## 2026-12-18 22:00 America/Campo_Grande — Classificador customizado no BirdNET 3.0

Nenhuma das 42 espécies do AnuraSet está nos rótulos do BirdNET 2.4
pré-treinado. Decisão do Diogo: treinar um classificador customizado sobre a
base do BirdNET 3.0 (BirdNET-Analyzer 3.0.0), em vez de usar um classificador
do DiverSons ou trocar para aves.

## 2026-12-18 22:00 America/Campo_Grande — Espécies-alvo e divisão

Quatro espécies presentes em mais de um sítio nos rótulos fracos:
*Physalaemus cuvieri*, *Dendropsophus minutus*, *Leptodactylus latrans*,
*Boana faber*. Motivo: variação entre sítios para a calibração hierárquica.
Rejeitado: as 5 mais frequentes, porque várias ocorrem num só sítio.
Divisão treino/curso por gravação dentro de cada sítio (50/50, semente 2026),
para que o conjunto avaliado pelos participantes nunca tenha sido visto no
treino.

## 2026-12-18 22:00 America/Campo_Grande — Licenças e hospedagem

Material CC BY 4.0, código MIT. Site no GitHub Pages
(diogoprov.github.io/pam-fp-workshop), publicado por GitHub Actions a partir do
branch gh-pages, com `freeze: auto`. Versão em inglês fica para depois.

## 2026-12-18 23:00 America/Campo_Grande — curiango com 1 noite em 4 e `init = 0.5` no modelo com covariáveis no fp

- Dia 2 usa `passo <- 4` (439 sítios-noite): cada ajuste < 1 min no M5.
- Com `passo` 4 ou 2 e `seed = 1`, `fp = ~ temp + rh + moon` deixa uma cadeia
  presa num modo secundário (p11 ≈ 0,03, fp_gap ≈ 0,2; lp__ ~266 abaixo das
  outras). Não resolveram: `adapt_delta = 0.95` + 2000 de warm-up, prioris
  `gap_mean = 3, gap_sd = 1` e `gap_sd = 0.75`, `slope_sd = 1`. Resolveu
  `init = 0.5` (e `init = 0`), R-hat ≤ 1,003 em 5 sementes. A prática 8 mostra o
  caso como exercício de diagnóstico.
- O LOO com o ajuste quebrado invertia a ordem (covariáveis 258 elpd pior);
  com o ajuste bom, covariáveis à frente da taxa constante por 11,2 (EP 6,9).

## 2026-12-18 23:30 America/Campo_Grande — Pacote do AnuraSet: 604 gravações, FLAC estéreo, zip por sítio, Zenodo

- Decisão do Diogo: manter as 604 gravações em FLAC (cerca de 1,95 GB no total),
  um zip por sítio mais um comum, depositado no Zenodo.
- Rejeitado: cortar para cerca de 150 gravações (poucas detecções por célula
  sítio × espécie para a calibração) e mono (os canais diferem; correlação
  entre −0,6 e 0,4; não se sabe qual canal os rótulos usaram).

## 2026-12-19 01:05 America/Campo_Grande — Segundo conjunto para matrizes de comunidade: El Silencio avaliado

Baixadas só as anotações do El Silencio Multi-Taxonomic (Zenodo 17064353,
CC BY 4.0; md5 conferido) em `~/Data/elsilencio/raw/`. Achados:
- 747 arquivos de 1 min anotados, 7 sítios, só abril e maio de 2023 (a
  descrição do depósito fala em março a agosto); horas 05–07 e 17–19.
- Dias com gravação por sítio: abril 6–11, maio 18–22, então os 14
  sítio-meses passam por `min_nights_month = 5`.
- 91 aves, 8 anuros e 1 mamífero nomeados (mais sonótipos de insetos);
  23 aves, 4 anuros e 1 mamífero em ≥ 4 sítios.
- BirdNET+ 3.0 (11.725 rótulos) tem 84 das 91 aves e 4 dos 8 anuros, então
  o classificador padrão serve sem treino.
- Para comparação, o recorte do AnuraSet tem 29 sítio-meses, 21 com ≥ 5 dias,
  mas só 4 espécies.
Ainda sem decisão sobre incluir no curso.

## 2026-12-19 02:10 America/Campo_Grande — El Silencio não sustenta o núcleo de espécies do sheepdog

Rota testada (scratchpad, vereditos do gabarito): BirdNET 3.0 padrão + lista
→ `random_detections` (`strata = "month"`, `n_top = 1`) → rodadas com
`review_support()`/`cells` → brms m5 → `cell_status()`.
- Rodada 1: 1.521 clipes, precisão 0,44. Seis rodadas: 2.473 clipes.
- `suggest_core_species()` devolve **0 espécies** em todos os cenários: das 560
  células sítio × espécie, 243 não têm nenhuma detecção e contam como
  "unreliable: no reviewed clip"; 22–24 foram revisadas por inteiro (censo) e
  ainda caem em "fewer than min_n".
- Tratando à parte as células sem detecção: 2 espécies com `min_n = 15`,
  3 com 10, 8 com 5.
- brms no limite: R-hat 1,01–1,015, ESS 250–600, 1 divergência.
Causa: arquivos de 1 min (~4 min por dia) dão poucas detecções por célula.
Sem decisão: levar as opções ao Diogo.

## 2026-12-19 10:48 America/Campo_Grande — Prática 10 fica no exemplo do sheepdog; El Silencio como demonstração

Decisão do Diogo: a prática 10 continua com os dados de exemplo do sheepdog.
O El Silencio entra numa seção de demonstração do instrutor ("Quando o núcleo
não se forma"), em duas partes: a regra padrão dá núcleo vazio; o núcleo
escolhido pelo analista (`min_n = 5`, células sem nenhuma detecção fora da
conta) dá 8 espécies e segue até `community_matrices_draws()` (112 células,
15 variam entre sorteios; frequência média de dias com detecção 0,3–6%).
O El Silencio não será empacotado nem depositado no Zenodo. Os dois
comportamentos de `cell_status()` foram levados ao sheepdog (issue #198).

## 2026-12-19 11:10 America/Campo_Grande — Números dos slides vêm só dos preprints

Os números citados nos slides (coberturas, vieses, frações de variância) foram
tirados do texto dos preprints (bioRxiv doi:10.64898/2026.12.11.773427;
EcoEvoRxiv doi:10.32942/x2h99s), não dos resumos antigos do CLAUDE.md do
crywolf, que trazem números de versões anteriores da simulação. Figuras de
terceiros só entram com licença CC BY conferida no Crossref; por ora, só
Piatti et al. 2026 (PDF local). Os esquemas novos usam valores ilustrativos,
marcados como tal em cada slide.

## 2026-12-19 11:15 America/Campo_Grande — Recomendações do artigo de limiares na Aula 1

Decisão do Diogo: a Aula 1 ganha um slide com as oito recomendações do Box 2 do manuscrito de limiares (Sugai, Piatti & Provete, em preparação, alvo Ecol Appl), em forma qualitativa e sem números nem figuras, porque o manuscrito ainda não tem preprint. Números e figuras entram depois do preprint.

## 2026-12-19 11:51 America/Campo_Grande — Prática 10 roda na trilha exemplo para todos

Teste da prática 10 na trilha AnuraSet (rodada 1 da prática 2: 82 clipes,
`random_detections`, limiar 0,5; veredictos do gabarito, só para teste): a
calibração brms convergiu (R-hat 1,00, ESS ≥ 940, 0 divergências), mas
`suggest_core_species()` devolveu vazio e `community_matrices_draws()` parou
com erro. Com o sheepdog 3.4.1.9001 (PR #199, `detections` e
`min_confidence = 0.5`), o núcleo continuou vazio com `min_n = 15` e teve uma
espécie (BOAFAB) com `min_n = 10` ou 5: o sorteio da prática 2 deixa células
sítio × espécie com 0 a 2 clipes. Decisão do Diogo: a prática 10 usa os dados
de exemplo do sheepdog para todos (núcleo de 5 espécies, com ou sem
`detections`), sem mudar o desenho da prática 2. Alternativa rejeitada:
estratificar o sorteio da prática 2 por sítio × espécie, que aumentaria a
carga de escuta e exigiria testar de novo as práticas 2 a 4.

A seção 6 (El Silencio) passa a usar `cell_status(..., detections = det_els)`
em vez do filtro manual. Resultado idêntico ao filtro: 3, 4 e 8 espécies com
`min_n` 15, 10 e 5; com 5, as mesmas 8 espécies e a mesma matriz (112
células, 15 variam). Das 55 células "fewer than min_n" com `min_n = 15`, 29
têm menos de 15 detecções no total.

## 2026-12-19 21:23 America/Campo_Grande — Liliana Piatti aprovou os dados e o cronograma

Segundo o Diogo, a Liliana Piatti (co-instrutora) revisou o site e o curso e
aprovou a escolha dos conjuntos de dados (recorte do AnuraSet com o
classificador customizado; curiango para a ocupação; dados de exemplo do
sheepdog na prática 10; El Silencio como demonstração) e o cronograma.

## 2026-12-22 07:49 America/Campo_Grande — Dia 0 opcional: dados, boas práticas e classificador

Sugestão da Liliana Piatti, repassada pelo Diogo: o ideal são 2 dias; se a
turma ainda não começou a trabalhar com os dados, cabe um dia anterior sobre
gerenciamento de dados, boas práticas e construção de classificadores.
- O dia 0 é **opcional** e vem antes dos dias 1 e 2, que não mudam. A versão de
  1 dia continua no cronograma como alternativa.
- Uma prática (0) e um deck (Aula 0), numerados com zero para não renumerar o resto.
- O material passa a pedir o sheepdog do R-universe: `annotations_to_clips()`
  não está na versão 3.4.1 do CRAN. Voltar ao CRAN quando sair a próxima versão.
- A trilha do curso corta clipes do conjunto do **curso**, porque a metade de
  treino não está no Zenodo. A prática avisa que o classificador treinado ali
  não serve para os dias 1 e 2.
- O treino (Python) é demonstração do instrutor, para não exigir mais uma
  instalação.
- Clipes com mais de uma espécie-alvo vão para pastas com rótulos separados por
  vírgula, aceitas pelo BirdNET-Analyzer 3.0.0 (conferido em
  `train/utils.py`). No INCT20955 são 496 de 1.155 (43%). O
  `data-raw/01_recorte_anuraset.py` usou um rótulo só por janela.

## 2026-12-23 18:57 America/Campo_Grande — Versão remota: proposta de formatos

Objetivo definido pelo Diogo: treinamento para divulgar o sheepdog e o crywolf.
Proposta, ainda sem datas e a conferir com a Liliana: webinar aberto, oficina
de 3h30, curso em 5 sessões de 3h e módulo 0 opcional. O curiango abre todos os
formatos, para mostrar o resultado antes do método. A escuta e os ajustes da
prática 8 viram tarefa; a prática 10 vira demonstração.

## 2026-12-27 15:33 America/Campo_Grande — Curso da Larissa como nivelamento

Pedido do Diogo, a partir da sugestão da Larissa de cobrir a pré-análise.
- Leitura mínima: capítulos 15 a 17 (escore, desempenho, limiar). Para o dia 0,
  também 3, 11, 13 e 14. Os capítulos 18 a 20 ficam como revisão, porque tratam
  do que o curso pratica.
- Só links: a autora permite compartilhar o endereço, mas não copiar textos,
  figuras ou exercícios sem autorização.
- Tempo de leitura estimado pela contagem de palavras (cerca de 6.200 em cada
  grupo de capítulos, a 200 por minuto), sem os exercícios.
