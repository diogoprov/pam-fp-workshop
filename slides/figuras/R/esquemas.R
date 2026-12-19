# =============================================================================
# esquemas.R
#
# Esquemas didáticos dos slides do curso, no estilo dos esquemas do sheepdog:
# ícones, uma ideia por figura, fundo branco, legenda curta (função ou ideia
# em cima, uma frase em cinza). Todos os valores são ILUSTRATIVOS: desenhos
# para ensinar, não dados.
#
# Entrada: slides/figuras/R/icones_sheepdog.R (cópia dos ícones do sheepdog)
# Saída:   slides/figuras/esquema_*.png
# Rode a partir da raiz do repositório: Rscript slides/figuras/R/esquemas.R
# =============================================================================

# ⚙️ Settings ----
# =============================================================================
escala <- 2                     # pixels por unidade do SVG
pasta_saida <- "slides/figuras" # onde os PNG são gravados
set.seed(2026)                  # só para a nuvem de escores do esquema do limiar

source("slides/figuras/R/icones_sheepdog.R")

# o save_schematic() do sheepdog grava em pkgdown/; aqui gravamos nos slides
save_schematic <- function(body, name, w, h, scale = escala) {
  svg <- sprintf('<svg xmlns="http://www.w3.org/2000/svg" width="%s" height="%s" viewBox="0 0 %s %s"><rect width="%s" height="%s" fill="white"/>%s</svg>',
                 w, h, w, h, w, h, paste(body, collapse = "\n"))
  arquivo <- file.path(pasta_saida, paste0(name, ".png"))
  rsvg::rsvg_png(charToRaw(svg), arquivo, width = w * scale)
  message("🖼️ ", format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Campo_Grande"),
          " ", arquivo)
}

# 1. Um falso positivo faz um sítio vazio parecer ocupado ----
# =============================================================================
# Seis sítios, dez noites. Sítios 1–3 ocupados; o sítio 5 está vazio, mas tem
# uma detecção falsa (vermelha). A ocupação ingênua conta 4 de 6.
z <- c(1, 1, 1, 0, 0, 0)
noites <- 10
hist <- matrix(0, 6, noites)
hist[1, c(1, 3, 4, 7, 9)] <- 1
hist[2, c(2, 6)] <- 1
hist[3, c(1, 2, 5, 8, 9, 10)] <- 1
falsa <- c(5, 6)                         # sítio 5, noite 6
cel <- 17; gap <- 4; x0 <- 120; y0 <- 40
b <- character()
for (i in 1:6) {
  y <- y0 + (i - 1) * (cel + gap)
  b <- c(b, svg_text(x0 - 12, y + 13, paste("sítio", i), 12, tinta, "end"))
  for (j in seq_len(noites)) {
    x <- x0 + (j - 1) * (cel + gap)
    cor <- if (i == falsa[1] && j == falsa[2]) vermelho else if (hist[i, j] == 1) azul else claro
    b <- c(b, svg_rect(x, y, cel, cel, cor, "none", 2))
  }
  xv <- x0 + noites * (cel + gap) + 30
  b <- c(b,
         svg_text(xv, y + 13, if (z[i] == 1) "ocupado" else "vazio", 12,
                  if (z[i] == 1) azul else cinza),
         svg_text(xv + 95, y + 13, if (any(hist[i, ] == 1) || i == falsa[1]) "detectado" else "–", 12,
                  if (i == falsa[1]) vermelho else if (any(hist[i, ] == 1)) azul else cinza))
}
xv <- x0 + noites * (cel + gap) + 30
b <- c(b,
       svg_text(x0 + noites * (cel + gap) / 2, y0 - 14, "noites", 12, cinza),
       svg_text(xv, y0 - 14, "verdade", 12, cinza),
       svg_text(xv + 95, y0 - 14, "o que vemos", 12, cinza),
       svg_caption(330, 205, "Uma detecção falsa basta",
                   c("ocupação verdadeira 3/6 = 0,50; ocupação ingênua 4/6 = 0,67")))
save_schematic(b, "esquema_fp_sitio_vazio", 560, 250)

# 2. O que o limiar faz com precisão e recall ----
# =============================================================================
# Uma nuvem de escores: verdadeiros (azul) mais altos, falsos (vermelho) mais
# baixos, com sobreposição. Dois limiares; os pontos acima contam.
n_v <- 26; n_f <- 26
esc_v <- plogis(rnorm(n_v, 1.4, 1.1))
esc_f <- plogis(rnorm(n_f, -0.9, 1.1))
painel <- function(xp, limiar, titulo) {
  w <- 240; h <- 150; yb <- 40 + h
  sc_y <- function(s) yb - s * h
  out <- c(svg_line(xp, yb, xp + w, yb), svg_line(xp, yb, xp, 40),
           svg_text(xp - 6, sc_y(1) + 4, "1", 11, cinza, "end"),
           svg_text(xp - 6, sc_y(0) + 4, "0", 11, cinza, "end"),
           svg_line(xp, sc_y(limiar), xp + w, sc_y(limiar), vermelho, 1.4, "5 4"),
           svg_text(xp + w + 4, sc_y(limiar) + 4, paste0("limiar ", format(limiar, decimal.mark = ",")), 11, vermelho, "start"))
  xs_v <- xp + 30 + runif(n_v, 0, 70); xs_f <- xp + 140 + runif(n_f, 0, 70)
  out <- c(out,
           vapply(seq_len(n_v), \(k) svg_dot(xs_v[k], sc_y(esc_v[k]), 4,
                  if (esc_v[k] >= limiar) azul else "#ffffff", azul), ""),
           vapply(seq_len(n_f), \(k) svg_dot(xs_f[k], sc_y(esc_f[k]), 4,
                  if (esc_f[k] >= limiar) vermelho else "#ffffff", vermelho), ""),
           svg_text(xp + 65, yb + 18, "verdadeiros", 11.5, azul),
           svg_text(xp + 175, yb + 18, "falsos", 11.5, vermelho))
  tp <- sum(esc_v >= limiar); fp <- sum(esc_f >= limiar)
  prec <- tp / (tp + fp); rec <- tp / n_v
  f2 <- \(v) format(round(v, 2), nsmall = 2, decimal.mark = ",")
  c(out, svg_caption(xp + w / 2, yb + 48, titulo,
                     paste0("precisão ", f2(prec), " · recall ", f2(rec))))
}
b <- c(svg_text(20, 115, "escore", 12, cinza, "middle"),
       painel(70, 0.3, "Limiar baixo"), painel(420, 0.8, "Limiar alto"),
       svg_text(345, 20, "pontos cheios: detecções que passam o limiar", 12, cinza))
save_schematic(b, "esquema_limiar", 720, 270)

# 3. Dois métodos: o classificador erra, o ouvinte não ----
# =============================================================================
b <- c(
  svg_caption(70, 150, "Um sítio", c("ocupado (z = 1)", "ou vazio (z = 0)")),
  icon_folder(47, 70, 46),
  svg_arrow(110, 95, 190, 55), svg_arrow(110, 105, 190, 165),
  # ramo automático
  icon_clip(200, 30, 44, 26), icon_clip(250, 30, 44, 26),
  icon_clip(300, 30, 44, 26, vermelho, vermelho_claro),
  svg_caption(272, 80, "Classificador (BirdNET)",
              c("todas as gravações; pode errar", "p11 se ocupado, p10 se vazio")),
  # ramo verificado
  icon_headphones(245, 135, 1),
  svg_caption(272, 205, "Ouvinte",
              c("algumas gravações, sorteadas", "r11 se ocupado; nunca se vazio")),
  svg_arrow(380, 55, 470, 95), svg_arrow(380, 165, 470, 110),
  icon_table(480, 82, 52, 38),
  svg_caption(506, 150, "fp_occu()", c("o ramo certo ancora p10", "e separa ψ de p10")))
save_schematic(b, "esquema_dois_metodos", 600, 250)

# 4. Verificar mais não basta quando p10 sobe com o gradiente ----
# =============================================================================
# Sítios ao longo de x. A ocupação cai com x (azul); a taxa de falsos positivos
# sobe com w, correlacionado com x (vermelho). O modelo de taxa constante põe
# os falsos positivos na ocupação e achata a inclinação.
x0 <- 60; x1 <- 420; yb <- 190; yt <- 40
t <- seq(0, 1, length.out = 50)
curva <- function(f, cor, dash = NULL, w = 2.4) {
  d <- if (is.null(dash)) "" else sprintf(' stroke-dasharray="%s"', dash)
  sprintf('<polyline points="%s" fill="none" stroke="%s" stroke-width="%s"%s/>',
          paste(sprintf("%.1f,%.1f", x0 + t * (x1 - x0), yb - f(t) * (yb - yt)), collapse = " "),
          cor, w, d)
}
sitios <- seq(0.05, 0.95, length.out = 12)
verif <- c(2, 4, 6, 7, 9, 11)              # sítios verificados (fones)
b <- c(svg_line(x0, yb, x1, yb), svg_line(x0, yb, x0, yt - 5),
       svg_text((x0 + x1) / 2, yb + 22, "gradiente ambiental x  →", 12, cinza),
       curva(\(u) plogis(2 - 4.5 * u), azul),
       curva(\(u) plogis(0.4 - 1.4 * u), azul, "6 5", 2),
       curva(\(u) 0.05 + 0.45 * plogis(6 * (u - 0.6)), vermelho),
       svg_text(x1 + 6, yb - plogis(2 - 4.5) * (yb - yt) + 4, "ψ verdadeira", 12, azul, "start"),
       svg_text(x1 + 6, yb - plogis(0.4 - 1.4) * (yb - yt) + 4, "ψ estimada", 12, azul, "start"),
       svg_text(x1 + 6, yb - 0.49 * (yb - yt) + 4, "p10 (falsos positivos)", 12, vermelho, "start"),
       vapply(seq_along(sitios), \(k) svg_dot(x0 + sitios[k] * (x1 - x0), yb, 4,
              if (k %in% verif) verde else "#ffffff", if (k %in% verif) verde else cinza), ""),
       svg_text(x0 + 4, yb - 8, "", 1),
       svg_caption(300, 250, "Verificar mais não basta",
                   c("pontos verdes: sítios verificados; mais pontos não endireitam a curva tracejada",
                     "o remédio é modelar p10 (fp = ~ x + correlatos da confusão)")))
save_schematic(b, "esquema_verificar_mais", 640, 300)

# 5. O fluxo dos dois dias ----
# =============================================================================
passos <- list(
  list("Gravações", c("read_selection_tables()", "list_recordings()")),
  list("Clipes", c("select_clips()", "rodadas com probabilidade")),
  list("Revisão", c("run_app()", "vereditos")),
  list("Calibração", c("fit_calibration()", "P(verdadeiro | escore)")),
  list("Históricos", c("detection_history()", "export_occupancy_data()")),
  list("Ocupação", c("fp_occu()", "ψ, p11, p10")),
  list("Comunidade", c("community_matrices_draws()", "uma matriz por sorteio")))
xs <- seq(95, 1145, length.out = length(passos))
icones <- list(
  \(x) icon_folder(x - 23, 40, 46),
  \(x) paste(icon_clip(x - 30, 38, 28, 18), icon_clip(x + 2, 38, 28, 18), icon_clip(x - 14, 60, 28, 18)),
  \(x) icon_headphones(x - 25, 30, 1),
  \(x) paste(svg_line(x - 26, 82, x + 26, 82), svg_logistic(x - 26, x + 26, 80, 34)),
  \(x) svg_grid(x - 26, 36, matrix(c(1,0,1,1, 0,0,1,0, 1,1,1,0), 3, byrow = TRUE), cell = 11, gap = 3, cor = ocre),
  \(x) icon_table(x - 24, 38, 48, 36),
  \(x) svg_grid(x - 26, 36, matrix(c(.9,.2,.6,1, .4,.8,.1,.5, .7,.3,.9,.2), 3, byrow = TRUE), cell = 11, gap = 3, cor = verde))
b <- character()
for (k in seq_along(passos)) {
  b <- c(b, icones[[k]](xs[k]), svg_caption(xs[k], 112, passos[[k]][[1]], passos[[k]][[2]]))
  if (k < length(passos)) b <- c(b, svg_arrow(xs[k] + 38, 58, xs[k + 1] - 38, 58))
}
b <- c(b,
       svg_line(25, 175, 715, 175, azul, 3), svg_text(370, 195, "dia 1 · sheepdog", 13, azul),
       svg_line(735, 175, 1215, 175, verde, 3), svg_text(975, 195, "dia 2 · crywolf (+ sheepdog)", 13, verde))
save_schematic(b, "esquema_fluxo_curso", 1240, 210)
