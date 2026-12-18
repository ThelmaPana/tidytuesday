# tidytuesday

Mes contributions à [#TidyTuesday](https://github.com/rfordatascience/tidytuesday), en R.

C'est avant tout un projet bac à sable pour tester [Claude Code](https://claude.com/claude-code) : les analyses sont réalisées avec lui, en vue d'une future formation.

Un dossier par semaine, `AAAA/AAAA-MM-JJ/`, avec le script et la figure.

| Date | Jeu de données | Analyse | Figure |
|---|---|---|---|
| 2026-09-29 | Accès aux soins dans les centres urbains | ACP (FactoMineR) et cartes des deux premiers axes | [![](2026/2026-09-29/health.png)](2026/2026-09-29/) |
| 2026-09-29 | Accès aux soins dans les centres urbains | Accès à l'hôpital : densité, placement (modèle nul) et pharmacies | [![](2026/2026-09-29/health_access_placement.png)](2026/2026-09-29/) |
| 2026-12-15 | Personnalité de l'année du magazine Time | Pyramide des âges des désignations, hommes et femmes | [![](2026/2026-12-15/person_of_the_year.png)](2026/2026-12-15/) |

## Reproduire

Les dépendances sont gérées avec [renv](https://rstudio.github.io/renv/) : ouvrir le projet à la racine, lancer `renv::restore()`, puis exécuter le script de la semaine.
