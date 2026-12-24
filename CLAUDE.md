# Consignes : Smart Loot

Ramassage et démontage automatiques du butin dans Cyberpunk 2077, par catégorie et par qualité.

Les règles communes à tous les mods sont dans le `CLAUDE.md` du dossier parent.

## Propre à ce mod

- Ne démonter que ce que le mod ou le joueur vient de ramasser, jamais le reste de l'inventaire ni les mods rendus par une arme.
- Inspecter le contenu d'un conteneur avant d'agir, et le laisser intact s'il contient un objet de quête, sauf si le joueur a activé l'option correspondante, sur Non par défaut (`gameLootContainerBase.IsQuest()`, étiquette `Quest`).
- Ne ni ramasser ni démonter les objets étiquetés `UnequipBlocked`, `TakeAndEquip` ou `Permanent…Food`, les cartes d'accès et les mitrailleuses lourdes. Les éclats se ramassent mais ne se démontent pas.
- Démontage des boosters (`Con_LongLasting`) et des piratages rapides : deux options, sur Non par défaut. Les boosters sont les seuls consommables que le jeu permet de démonter : aucun aliment, boisson ou alcool n'a d'action de démontage dans ses données.
- `RPGManager.GetItemDataQuality` ignore les niveaux « + » : y ajouter `RPGManager.GetItemPlus` (constaté en jeu, un 5++ y passe pour un 5).
- Niveau des armes ordinaires, d'après les données du jeu (`base_values.tweak`, courbes `quality_curves` et `quality_distribution_new`) : il suit le niveau du personnage, un palier vers 9-12, 17-20, 25-28 et 33-35. L'arme d'un ennemi vaincu est tirée entre 20 % et 120 % de ce niveau, d'où des niveaux 1 à 3 au niveau 22 et encore des niveaux 2 à 4 au niveau 60.
- Les niveaux « + » sont courants : environ une arme sur deux sous le niveau maximal du moment. Le 5++ ne vient qu'aux alentours du niveau 45 et au-delà. Le tirage du « + » ne concerne que les armes, pas les vêtements.
- Pour un objet empilable, `ItemAddedEvent.currentQuantity` est le total possédé ; la quantité ramassée est `ItemChangedEvent.difference`.
- Une arme démontée ne rend que ses modifications étiquetées `Retrievable` (Chimera et Clampdown) ; silencieux et lunettes sont perdus avec elle (vérifié en jeu). C'est le comportement du jeu : le garder.
- Le jeu démonte lui-même les armes cassées dès leur ramassage.
- Un ennemi vaincu fait quitter plusieurs fois la même arme : regrouper ces départs avant de démonter.
- `OnItemAddedToInventory` se déclenche pour tout ajout, y compris achat, fabrication et récompense : identifier l'origine avant de démonter.
- Pas de critère de visibilité : ramasser à travers une porte ou un mur est accepté, pour ne pas ralentir le jeu.
- Le jeu n'ouvre un corps à la fouille que 2,3 secondes après la mort (`items.dropSettings.delayBeforeEnablingLootPickUp`). Respecter ce délai, mais retenir le butin tombé dans le rayon pour un joueur qui s'éloigne.
- Vérifier de nouveau l'état du joueur juste avant chaque transfert.
- La valeur par défaut d'un réglage se trouve dans `SmartLootSettings.GetDefault`, d'où la description envoyée au menu la reprend.
