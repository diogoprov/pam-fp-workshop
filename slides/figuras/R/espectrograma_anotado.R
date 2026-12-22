# =============================================================================
# espectrograma_anotado.R
#
# Espectrograma de um trecho real do AnuraSet com os eventos anotados e o clipe
# de 3 s que annotations_to_clips() corta em volta de um deles (Aula 0).
#
# Entrada: anuraset-curso/ (zips comum e INCT4 do Zenodo, doi:10.5281/zenodo.25403124)
# Saída:   slides/figuras/anuraset_espectrograma_anotado.png
# Rode a partir da raiz: Rscript slides/figuras/R/espectrograma_anotado.R [pasta]
# em que [pasta] contém anuraset-curso/ (padrão: a pasta atual)
# =============================================================================

# ⚙️ Settings ----
# =============================================================================
arg <- commandArgs(trailingOnly = TRUE)
raiz <- if (length(arg)) arg[1] else "."
gravacao <- "INCT4_20200318_230000"
inicio <- 13; duracao <- 21      # s, trecho mostrado
canto_clipe <- 17.05             # s, começo do canto cujo clipe é destacado
f_max <- 3                       # kHz

library(dplyr)
library(ggplot2)

# 1. Espectrograma ----
# =============================================================================
arquivo <- file.path(raiz, "anuraset-curso/audio", sub("_.*", "", gravacao),
                     paste0(gravacao, ".flac"))
# STFT à mão: av::read_audio_fft() normaliza cada coluna e esconde os cantos
n <- 1024; passo <- 256
x <- av::read_audio_bin(arquivo, channels = 1, start_time = inicio,
                        end_time = inicio + duracao)
sr <- attr(x, "sample_rate")
x <- as.numeric(x) / 2^31
i0 <- seq(1, length(x) - n, passo)
w <- 0.5 - 0.5 * cos(2 * pi * (0:(n - 1)) / n)      # janela de Hann
f <- (0:(n / 2 - 1)) * sr / n / 1000                # kHz
db <- vapply(i0, \(i) 20 * log10(Mod(fft(x[i:(i + n - 1)] * w))[1:(n / 2)] + 1e-9),
             numeric(n / 2))
esp <- expand.grid(f = f, t = inicio + (i0 + n / 2) / sr) |>
  mutate(db = as.vector(db)) |>
  filter(f > 0.1, f <= f_max)
esp$db <- pmin(pmax(esp$db, quantile(esp$db, 0.5)), quantile(esp$db, 0.999))

# 2. Eventos e clipe ----
# =============================================================================
ev <- readr::read_csv(file.path(raiz, "anuraset-curso/gabarito.csv"), show_col_types = FALSE) |>
  filter(recording == gravacao, end > inicio, start < inicio + duracao) |>
  mutate(ini = pmax(start, inicio), fim = pmin(end, inicio + duracao))
alvo <- slice_min(ev, abs(start - canto_clipe), n = 1)
meio <- (alvo$start + alvo$end) / 2
cores <- c("Boana faber" = "#e6a700")

g <- ggplot() +
  geom_raster(aes(t, f, fill = db), esp) +
  scale_fill_viridis_c(option = "magma", guide = "none") +
  annotate("rect", xmin = meio - 1.5, xmax = meio + 1.5, ymin = 0.02, ymax = f_max - 0.02,
           fill = NA, colour = "white", linewidth = 0.9, linetype = "22") +
  annotate("text", x = meio, y = f_max - 0.2, label = "clipe de 3 s", colour = "white", size = 4.5) +
  geom_segment(aes(ini, 0.15, xend = fim, yend = 0.15, colour = species), ev, linewidth = 2.2) +
  scale_colour_manual(values = cores, name = "Anotação") +
  scale_x_continuous(expand = c(0, 0)) + scale_y_continuous(expand = c(0, 0)) +
  labs(x = "Tempo na gravação (s)", y = "Frequência (kHz)") +
  theme_minimal(base_size = 14) +
  theme(legend.position = "top", legend.text = element_text(face = "italic"))
ggsave("slides/figuras/anuraset_espectrograma_anotado.png", g, width = 10, height = 4.6, dpi = 200, bg = "white")
