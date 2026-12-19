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
