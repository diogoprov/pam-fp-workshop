# Checagem da instalação para o mini-curso sheepdog + crywolf
#
# Objetivo: conferir, antes do curso, que R, sheepdog, crywolf, cmdstanr e
#   CmdStan estão instalados e que um modelo pequeno compila e roda.
# Entrada: nenhuma (dados simulados pelo próprio crywolf, rotulados como tal).
# Saída: mensagens no console; termina com "✅ Tudo pronto" ou com o passo que
#   falhou. Envie a saída aos instrutores se algo falhar.
#
# Rodar com: source("checar_instalacao.R")

# ⚙️ Settings ----
# ==============================================================================
r_minimo <- "4.2.0"        # sheepdog exige R >= 4.2
cmdstan_minimo <- "2.40.0" # crywolf >= 1.7.0 exige CmdStan >= 2.40
semente <- 2026            # semente do ajuste de teste (reprodutível)

agora <- function() {
  format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Campo_Grande")
}
falhou <- function(...) stop(paste0("❌ [", agora(), "] ", ...), call. = FALSE)
ok <- function(...) message("✅ [", agora(), "] ", ...)

# 1. Versão do R ----
# ==============================================================================
if (getRversion() < r_minimo) {
  falhou("R ", getRversion(), " é antigo; instale R >= ", r_minimo, ".")
}
ok("R ", getRversion())

# 2. Pacotes ----
# ==============================================================================
# sheepdog, crywolf e cmdstanr vêm do R-universe.
for (pkg in c("sheepdog", "crywolf", "cmdstanr")) {
  if (!requireNamespace(pkg, quietly = TRUE)) {
    falhou("pacote '", pkg, "' não instalado. Veja a página de preparação.")
  }
  ok(pkg, " ", as.character(utils::packageVersion(pkg)))
}

# annotations_to_clips() (dia 0) entrou depois da versão 3.4.1 do CRAN.
if ("annotations_to_clips" %in% getNamespaceExports("sheepdog")) {
  ok("sheepdog com annotations_to_clips()")
} else {
  message("⚠️ [", agora(), "] este sheepdog não tem annotations_to_clips(), usada no ",
          "dia 0. Instale o do R-universe (página de preparação).")
}

# 3. CmdStan ----
# ==============================================================================
versao_cmdstan <- tryCatch(cmdstanr::cmdstan_version(), error = function(e) NA)
if (is.na(versao_cmdstan)) {
  falhou("CmdStan não encontrado. Rode cmdstanr::install_cmdstan().")
}
if (package_version(versao_cmdstan) < cmdstan_minimo) {
  falhou("CmdStan ", versao_cmdstan, " é antigo; rode cmdstanr::install_cmdstan().")
}
ok("CmdStan ", versao_cmdstan)

# 4. Compilar e ajustar um modelo pequeno ----
# ==============================================================================
# Dados SIMULADOS (simulate_fp), só para testar a instalação; não são dados do
# curso. A primeira compilação leva alguns minutos e fica em cache.
message("⏳ [", agora(), "] Compilando o modelo do crywolf (só na primeira vez)...")
crywolf::fp_compile()
sim <- crywolf::simulate_fp(nsite = 60, nocc = 8, seed = semente)
fit <- crywolf::fp_occu(sim$data, chains = 2, iter_warmup = 300,
                        iter_sampling = 300, threads_per_chain = 1,
                        seed = semente, refresh = 0)
print(fit)
ok("Tudo pronto. Até o curso!")
