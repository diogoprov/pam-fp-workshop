# =============================================================================
# calibracao_exemplo.R
#
# Curvas de calibração dos dados de exemplo do sheepdog (webinar).
# Saída: slides/figuras/sheepdog_calibracao_exemplo.png
# Rode a partir da raiz: Rscript slides/figuras/R/calibracao_exemplo.R
# =============================================================================
library(sheepdog)

pasta <- file.path(system.file("extdata", "example", package = "sheepdog"), "validation")
val <- read_validations(list.files(pasta, full.names = TRUE))
modelos <- calibration_models()
cv <- compare_calibration_models(val, modelos)
m <- select_calibration_model(cv)
fit <- fit_calibration(val, modelos[[m]])
g <- plot_calibration(fit, val, p_min = 0.95, model_name = m)
ggplot2::ggsave("slides/figuras/sheepdog_calibracao_exemplo.png", g,
                width = 10, height = 6, dpi = 170, bg = "white")
