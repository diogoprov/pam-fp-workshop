# =============================================================================
# curiango_com_sem_fp.R
#
# A mesma análise do curiango com e sem falsos positivos (webinar): ocupação
# ingênua, modelo padrão (fp = NULL) e crywolf com taxa constante (fp = ~ 1).
# Detecção com BIO, ACI e efeito aleatório do gravador, como na vinheta "curiango"
# do crywolf, mas sem o conjunto de teste 3 (veja ?curiango). As práticas 6 e 8
# usam um modelo mais simples (detecção constante).
# Demora: 20 a 60 minutos por ajuste, conforme a máquina. Os ajustes ficam em `cache`.
#
# Entrada: objeto `curiango` do crywolf (Piatti et al. 2026, CC BY 4.0)
# Saída:   slides/figuras/curiango_com_sem_fp.png
# Rode a partir da raiz: Rscript slides/figuras/R/curiango_com_sem_fp.R
# =============================================================================

# ⚙️ Settings ----
# =============================================================================
passo  <- 1      # 1 = todas as noites; as práticas 6 e 8 usam 4
limiar <- 0.40   # MaxF1 em Piatti et al. (2026)
cache  <- Sys.getenv("CURIANGO_CACHE", "cache_curiango")   # pasta dos ajustes (.rds)

library(crywolf)
library(dplyr)
library(ggplot2)
library(patchwork)
zs <- function(v) as.numeric(scale(v))

# 1. Dados (prática 6) ----
# =============================================================================
noites <- curiango$nights[seq(1, nrow(curiango$nights), by = passo), ]
minutos <- filter(curiango$minutes, site_night %in% noites$site_night)
verificados <- filter(curiango$verified, test_set < 3, site_night %in% noites$site_night)
auto <- data.frame(site_night = minutos$site_night,
                   y = as.integer(minutos$conf_custom >= limiar),
                   bio = zs(minutos$bio), aci = zs(minutos$aci),
                   recorder = minutos$site)
sitios <- data.frame(site_night = noites$site_night, temp = zs(noites$temp),
                     rh = zs(noites$rh), moon = zs(log(noites$moon)))
d <- fp_data(auto, sitios, select(verificados, site_night, y), site = "site_night",
             recorder = "recorder")
print(d)
ingenua <- mean(tapply(auto$y, auto$site_night, max))

# 2. Ajustes ----
# =============================================================================
dir.create(cache, showWarnings = FALSE, recursive = TRUE)
ajustar <- function(fp, nome, iter = 1000) {
  arq <- file.path(cache, paste0(nome, ".rds"))
  if (file.exists(arq)) return(readRDS(arq))
  m <- fp_occu(d, occ = ~ temp + rh + moon, det = ~ bio + aci, fp = fp,
               random_recorder = TRUE, chains = 4, parallel_chains = 4,
               threads_per_chain = 1, seed = 1,
               iter_warmup = 1000, iter_sampling = iter)
  s <- list(resumo = summary(m), draws = as.data.frame(posterior::as_draws_df(m)))
  saveRDS(s, arq)
  s
}
modelos <- list(`Supondo zero falsos positivos` = ajustar(NULL, "padrao"),
                # com 1000 iterações, o R-hat do intercepto da detecção foi 1,013
                `crywolf` = ajustar(~ 1, "constante", iter = 3000))
for (m in modelos) print(m$resumo)

# 3. Resumos ----
# =============================================================================
X <- cbind(1, as.matrix(sitios[c("temp", "rh", "moon")]))
q <- function(x) c(media = mean(x), inf = unname(quantile(x, .025)), sup = unname(quantile(x, .975)))
post <- lapply(modelos, \(m) as.matrix(m$draws[
  c("occ_(Intercept)", "occ_temp", "occ_rh", "occ_moon")]))
psi <- bind_rows(lapply(post, \(b) q(colMeans(plogis(X %*% t(b))))), .id = "modelo") |>
  bind_rows(tibble(modelo = "Noites com alguma detecção", media = ingenua))
decl <- bind_rows(lapply(post, \(b) bind_rows(
  Temperatura = q(b[, 2]), Umidade = q(b[, 3]), Luar = q(b[, 4]), .id = "cov")), .id = "modelo")
print(psi); print(decl)

# 4. Figura ----
# =============================================================================
niveis <- c("crywolf", "Supondo zero falsos positivos", "Noites com alguma detecção")
cores <- setNames(c("#1f5c8b", "#a33a3a", "grey45"), niveis)
tema <- theme_minimal(base_size = 15) +
  theme(legend.position = "none", panel.grid.minor = element_blank())
a <- ggplot(psi, aes(media, factor(modelo, niveis), colour = modelo)) +
  geom_linerange(aes(xmin = inf, xmax = sup), linewidth = 1.2, na.rm = TRUE) +
  geom_point(size = 4) + scale_colour_manual(values = cores) +
  geom_text(aes(label = scales::percent(media, 1)), vjust = -1.2, size = 5) +
  scale_x_continuous(limits = c(0, 0.4), labels = scales::percent) +
  labs(x = "Sítios-noite com curiango", y = NULL) + tema
b <- ggplot(decl, aes(media, factor(cov, c("Luar", "Umidade", "Temperatura")), colour = modelo)) +
  geom_vline(xintercept = 0, linetype = "dashed", colour = "grey50") +
  geom_pointrange(aes(xmin = inf, xmax = sup), linewidth = 1, size = 0.9,
                  position = position_dodge(width = 0.5)) +
  scale_colour_manual(values = cores) +
  labs(x = "Efeito no uso noturno (logito)", y = NULL) + tema
ggsave("slides/figuras/curiango_com_sem_fp.png", a + b, width = 12, height = 4.6, dpi = 180, bg = "white")
