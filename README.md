# pam-fp-workshop

Material do mini-curso **"Falsos positivos em monitoramento acústico passivo:
da saída do BirdNET ao modelo de ocupação, com sheepdog e crywolf"**.

Site: <https://provetelab.org/pam-fp-workshop/>

## Estrutura

| Pasta / arquivo | O que tem |
|---|---|
| `index.qmd`, `cronograma.qmd`, `preparacao.qmd`, `dados.qmd` | Páginas do site (Quarto) |
| `slides/` | Aulas em Quarto revealjs (Aula 0 do dia opcional, Aula 1, Aula 2, encerramento); figuras em `slides/figuras/`, com a origem e a licença de cada uma em `slides/figuras/FONTES.md` e os esquemas novos em `slides/figuras/R/esquemas.R`; o espectrograma da Aula 0 em `slides/figuras/R/espectrograma_anotado.R` |
| `cronograma-remoto.qmd` | Formatos remotos: webinar, oficina, curso e módulo 0 |
| `divulgacao/` | Script que cria o formulário de inscrição no Google Forms |
| `praticas/` | Roteiros das práticas |
| `preparacao/checar_instalacao.R` | Script que os participantes rodam antes do curso |
| `data-raw/` | Scripts numerados que montam o recorte do AnuraSet (ver `data-raw/README.md`) |
| `assets/` | Logos dos pacotes |
| `logs/` | `CHANGELOG.md` e `DECISIONS.md` |
| `archive/` | Arquivos aposentados |

## Renderizar o site

```bash
quarto preview
```

O GitHub Actions (`.github/workflows/publish.yml`) renderiza e publica no
branch `gh-pages` a cada push no `main`. Cálculos ficam congelados em
`_freeze/` (`execute: freeze: auto`): renderize localmente e faça commit do
`_freeze/` quando um documento com código executável mudar.

## Dados

O áudio bruto do AnuraSet e o pacote de dados do curso não ficam no git.
O bruto fica em `~/Data/anuraset/raw/` (somente leitura) e os derivados em
`~/Data/anuraset/derived/`; o pacote final vai como asset de release. Ver
`data-raw/README.md`.

## Idiomas

Primeira versão em português (pt-BR). A versão em inglês vem depois.

## Licença

Material sob CC BY 4.0; código sob MIT. Ver `LICENSE.md`.
