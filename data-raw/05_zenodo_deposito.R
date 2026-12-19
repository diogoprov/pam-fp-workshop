# 📤 Depósito do pacote do curso no Zenodo (zen4R)
# ==============================================================================
# Objetivo: criar (uma vez) o rascunho do depósito com os metadados e reservar
#   o DOI; nas rodadas seguintes, subir os zips de ~/Data/anuraset/derived/pacote/
#   que ainda não estão no rascunho. O script NUNCA publica: a publicação é
#   feita à mão, na página do Zenodo, depois de revisar.
# Entradas: token em ZENODO_PAT (~/.Renviron); zips e SHA256SUMS.txt do
#   script 04 (opcional na primeira rodada).
# Saída: data-raw/zenodo-deposito.txt (id do rascunho e DOI reservado), para
#   não criar um segundo rascunho ao rodar de novo.
# Rodar com: Rscript data-raw/05_zenodo_deposito.R

# ⚙️ Settings ----
# ==============================================================================
pasta_pacote <- file.path(Sys.getenv("HOME"), "Data/anuraset/derived/pacote")
arquivo_id   <- here::here("data-raw", "zenodo-deposito.txt")
sandbox      <- FALSE   # TRUE usa sandbox.zenodo.org (exige outro token)

ts <- function() format(Sys.time(), "%Y-%m-%d %H:%M:%S %Z", tz = "America/Campo_Grande")
token <- Sys.getenv("ZENODO_PAT")
if (!nzchar(token)) stop("❌ ZENODO_PAT não definido")

zen <- zen4R::ZenodoManager$new(token = token, sandbox = sandbox, logger = "INFO")

# 1️⃣ Rascunho: criar uma vez ----
# ==============================================================================
if (!file.exists(arquivo_id)) {
  rec <- zen4R::ZenodoRecord$new()
  rec$setResourceType("dataset")
  rec$setTitle("anuraset-curso: an AnuraSet subset with a custom BirdNET classifier for teaching false-positive-aware acoustic monitoring")
  rec$setDescription(paste(
    "<p>Teaching data for the short course <em>Passive acoustic monitoring with false positives:",
    "from BirdNET scores to occupancy models</em>",
    "(<a href=\"https://provetelab.org/pam-fp-workshop/\">https://provetelab.org/pam-fp-workshop/</a>),",
    "which teaches the R packages sheepdog and crywolf.</p>",
    "<p>The data are a subset of AnuraSet (Cañas et al. 2023), restricted to four target",
    "species: <em>Physalaemus cuvieri</em> (PHYCUV), <em>Dendropsophus minutus</em> (DENMIN),",
    "<em>Leptodactylus latrans</em> (LEPLAT) and <em>Boana faber</em> (BOAFAB).",
    "Half of the strongly labelled one-minute recordings of each site (random split, seed 2026)",
    "were used to train a custom classifier on BirdNET 3.0 (BirdNET-Analyzer 3.0.0); the other",
    "half (604 recordings) form this course set, which the classifier never saw.</p>",
    "<p>Files: one zip per site with the recordings (lossless FLAC, 22.05 kHz, stereo, as in the",
    "original) and the classifier's selection table for that site; a common zip with the strong",
    "labels of the four species for the course recordings (<code>gabarito.csv</code>, the answer key),",
    "the classifier and a README (in Portuguese). All zips unpack into the same folder",
    "<code>anuraset-curso/</code>. <code>SHA256SUMS.txt</code> lists the checksums.</p>",
    "<p>The scripts that build the subset are in",
    "<a href=\"https://github.com/diogoprov/pam-fp-workshop\">https://github.com/diogoprov/pam-fp-workshop</a>",
    "(folder <code>data-raw/</code>).</p>"
  ))
  rec$addCreator(firstname = "Diogo B.", lastname = "Provete",
                 orcid = "0000-0002-0097-0651",
                 affiliations = c("Universidade Federal de Mato Grosso do Sul",
                                  "Gothenburg Global Biodiversity Centre"))
  rec$addCreator(firstname = "Liliana", lastname = "Piatti",
                 orcid = "0000-0001-6324-1723",
                 affiliations = "Universidade Federal de Mato Grosso do Sul")
  # CC BY, como o depósito original do AnuraSet (licença "cc-by" no Zenodo)
  rec$setLicense("cc-by-4.0", sandbox = sandbox)
  rec$setKeywords(c("passive acoustic monitoring", "anurans", "BirdNET",
                    "false positives", "classifier calibration", "teaching"))
  rec$setLanguage("por")
  rec$setVersion("1.0.0")
  rec$addRelatedIdentifier("10.5281/zenodo.8342596", scheme = "doi",
                           relation_type = "isderivedfrom", resource_type = "dataset")
  rec$addRelatedIdentifier("10.1038/s41597-023-02666-2", scheme = "doi",
                           relation_type = "references", resource_type = "publication-article")
  rec$addRelatedIdentifier("https://github.com/diogoprov/pam-fp-workshop", scheme = "url",
                           relation_type = "issupplementedby", resource_type = "software")
  rec <- zen$depositRecord(rec, reserveDOI = TRUE, publish = FALSE)
  if (is.null(rec$id)) stop("❌ o Zenodo não devolveu o rascunho")
  doi <- rec$pids$doi$identifier
  writeLines(c(paste("id:", rec$id), paste("doi:", doi),
               paste("url:", rec$links$self_html)), arquivo_id)
  message(sprintf("[%s] ✅ rascunho %s, DOI reservado %s", ts(), rec$id, doi))
}

# 2️⃣ Subir os arquivos que faltam ----
# ==============================================================================
id <- sub("^id: ", "", grep("^id:", readLines(arquivo_id), value = TRUE))
rec <- zen$getDepositionById(id)
arquivos <- c(list.files(pasta_pacote, "\\.zip$", full.names = TRUE),
              file.path(pasta_pacote, "SHA256SUMS.txt"))
arquivos <- arquivos[file.exists(arquivos)]
ja <- vapply(rec$files, \(f) f$filename, character(1))
for (a in setdiff(arquivos, file.path(pasta_pacote, ja))) {
  message(sprintf("[%s] ⬆️ %s (%.0f MB)", ts(), basename(a), file.size(a) / 1e6))
  zen$uploadFile(a, record = rec)
}
message(sprintf("[%s] 📦 no rascunho: %d arquivo(s); nada foi publicado", ts(),
                length(zen$getDepositionById(id)$files)))
