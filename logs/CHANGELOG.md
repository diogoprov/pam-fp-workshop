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
