# =============================================================================
# precisao_por_escore.R
#
# Fração de predições verdadeiras por faixa de escore e espécie, no recorte do
# AnuraSet (webinar). Verdade: rótulos fortes do especialista, janela a janela,
# com annotations_to_windows() do sheepdog.
#
# Entrada: anuraset-curso/ (zips comum e INCT20955 do Zenodo, doi:10.5281/zenodo.25403124)
# Saída:   slides/figuras/anuraset_precisao_por_escore.png
# Rode a partir da raiz: Rscript slides/figuras/R/precisao_por_escore.R [pasta]
# em que [pasta] contém anuraset-curso/ (padrão: a pasta atual)
# =============================================================================

# ⚙️ Settings ----
# =============================================================================
arg <- commandArgs(trailingOnly = TRUE)
raiz <- if (length(arg)) arg[1] else "."
sitio <- "INCT20955"     # o único com as quatro espécies
faixas <- seq(0.1, 1, by = 0.15)
min_n <- 20              # faixas com menos janelas não são mostradas

library(sheepdog)
library(dplyr)
library(ggplot2)

# 1. Janelas rotuladas ----
# =============================================================================
base <- file.path(raiz, "anuraset-curso")
gab <- readr::read_csv(file.path(base, "gabarito.csv"), show_col_types = FALSE) |>
  filter(site == sitio) |>
  select(recording, begin_time = start, end_time = end, species = code)
todas <- tools::file_path_sans_ext(list.files(file.path(base, "audio", sitio)))
tmp <- tempfile(fileext = ".csv")
bind_rows(gab, tibble(recording = setdiff(todas, gab$recording))) |>
  readr::write_csv(tmp, na = "")
janelas <- annotations_to_windows(
  read_annotation_tables(tmp, format = "csv"),
  read_selection_tables(file.path(base, "birdnet", sitio)),
  recording_duration = 60, min_confidence = 0.1)

# 2. Precisão por faixa ----
# =============================================================================
prec <- janelas |>
  filter(!is.na(confidence), label != "uncertain") |>
  mutate(faixa = cut(confidence, faixas, include.lowest = TRUE),
         especie = sub("_.*", "", species_code)) |>
  summarise(n = n(), escore = mean(confidence), k = sum(label == "positive"),
            .by = c(especie, faixa)) |>
  filter(n >= min_n) |>
  mutate(precisao = k / n,
         inf = qbeta(0.025, k + 0.5, n - k + 0.5),   # intervalo de Jeffreys
         sup = qbeta(0.975, k + 0.5, n - k + 0.5))
print(arrange(prec, especie, escore), n = 50)

g <- ggplot(prec, aes(escore, precisao, colour = especie, fill = especie)) +
  geom_abline(linetype = "dashed", colour = "grey60") +
  geom_ribbon(aes(ymin = inf, ymax = sup), alpha = 0.12, colour = NA) +
  geom_line(linewidth = 1) + geom_point(size = 2.5) +
  scale_colour_manual(values = c("#1f5c8b", "#a33a3a", "#8a5a00", "#1e6b3a"), aesthetics = c("colour", "fill")) +
  scale_x_continuous(limits = c(0, 1)) + scale_y_continuous(limits = c(0, 1)) +
  labs(x = "Escore do classificador", y = "Fração de predições verdadeiras", colour = NULL, fill = NULL) +
  theme_minimal(base_size = 15) + theme(legend.text = element_text(face = "italic"))
ggsave("slides/figuras/anuraset_precisao_por_escore.png", g, width = 9.5, height = 5, dpi = 200, bg = "white")
