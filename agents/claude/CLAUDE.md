## Plugins à utiliser systématiquement
- Doc d'une lib, d'un outil ou d'une API : interroge context7 avant d'écrire du code, ne te fie pas à ta mémoire.
- Commits : passe toujours par /commit-commands:commit (format Conventional Commits).
- Nouvelle fonctionnalité de plus de quelques fichiers : démarre avec /feature-dev:feature-dev.
- Avant une PR ou un merge sur main : lance pr-review-toolkit.
- Dockerfile, compose, ou commande Docker destructive : charge le skill docker-skills correspondant.
- Mise en place d'un nouveau projet : lance claude-code-setup:claude-automation-recommender.

## graphify
- **graphify** (`~/.claude/skills/graphify/SKILL.md`) - any input to knowledge graph. Trigger: `/graphify`
When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

## Dépôts à ignorer
- Ne jamais analyser, modifier, désarchiver ni créer de tâches/flashcards pour `Balise`, `SelfLlama`, `MyLittleAnsible`, `Velaluna`, `AirAlert`, `ETNAir` et `ancient-portfolio`.
