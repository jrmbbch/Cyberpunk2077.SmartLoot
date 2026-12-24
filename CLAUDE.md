# Consignes : Smart Loot

Ramassage et démontage automatiques du butin dans Cyberpunk 2077, par catégorie et par qualité.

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

## Langues

- Tout texte montré au joueur est traduit dans toutes les langues de texte du jeu, et la langue suit automatiquement celle du jeu, sans réglage dans le mod.
- Langues à fournir (19) : anglais, français, allemand, espagnol d'Espagne, espagnol d'Amérique latine, italien, portugais du Brésil, polonais, russe, ukrainien, tchèque, hongrois, turc, arabe, japonais, coréen, chinois simplifié, chinois traditionnel, thaï. Si une mise à jour du jeu en ajoute une, l'ajouter.
- Langue active : `ConfigVarListName` lu par `GameInstance.GetSettingsSystem( game ).GetVar( '/language', 'OnScreen' )`. Les codes ne sont pas homogènes dans les scripts du jeu (`ja`, `ko`, mais `ru-ru`, `ar-ar`) : relever les valeurs en jeu au lieu de les deviner.
- Langue inconnue ou texte manquant : afficher l'anglais, jamais une clé ni un texte vide.
- Quand le jeu possède déjà le terme (rareté, type d'objet, bouton…), ne pas le traduire : l'afficher par `GetLocalizedTextByKey`, avec l'anglais en secours (filtres d'inventaire : clés `UI-Filters-…`). Dans une phrase, employer le mot exact du jeu dans chaque langue, relevé dans les fichiers `lang_<langue>_text.archive` du jeu. Ne pas recopier ces fichiers dans le dépôt.
- Réunir les textes dans `r6/scripts/<Mod>Textes.script`, séparé de la logique : une fonction par texte, une ligne `if( code == "fr" ) { return "…"; }` par langue, puis le texte anglais en dernier `return`. Un texte ajouté ou modifié l'est dans les 19 langues dans le même commit.
- Avant chaque commit et chaque version, `tools/Verifier-Langues.ps1` doit réussir : il refuse une langue absente, un texte vide ou un séparateur interdit. GitHub le relance à chaque envoi. Ne publier aucune version tant qu'il échoue.
- Les traductions ne sont pas relues par des joueurs natifs : employer des formulations courtes et simples, et corriger celles qui sont signalées.
- Écrire des phrases complètes avec un emplacement pour la valeur, sans assembler des morceaux : l'ordre des mots change selon la langue. Vérifier la longueur (allemand, russe) et l'affichage de l'arabe, du thaï et des langues d'Asie de l'Est.
- Ne pas employer `|`, `;` ni de saut de ligne dans un texte de réglage : ce sont les séparateurs du format d'échange.
- Page mod.io : en anglais et en français.

## Plateformes

- Un même code pour PC, Mac, PlayStation 5, Xbox Series X|S et Nintendo Switch 2, publié par mod.io.
- Uniquement des scripts REDmod (`.script`). Aucune dépendance à RED4ext, redscript, Cyber Engine Tweaks, TweakXL, ArchiveXL ou Codeware : ces outils n'existent pas sur console.
- Toute fonction doit être utilisable entièrement à la manette.
- Essais faits sur PC, PlayStation 5 et Switch 2. Xbox et Mac sont publiés sans essai : le préciser sur la page du mod.

## Réglages

- Un mod réglable suit le format d'échange `EASYMS1` d'[EasyModSettings](https://github.com/Avi6481/EasyModSettings) : il apparaît ainsi dans Settings Hub comme dans EasyModSettings.
- Les mods sont compilés séparément et ne peuvent pas s'appeler directement ; ne pas chercher à compiler l'un contre l'autre.
- Sans menu de réglages installé, le mod fonctionne avec ses valeurs par défaut.
- N'écrire la valeur par défaut d'un réglage qu'à un seul endroit (`SmartLootSettings.GetDefault`), d'où la description envoyée au menu la reprend. Vérifier en jeu qu'un réglage jamais touché l'affiche bien.
- Les valeurs sont des faits du jeu (`QuestsSystem`), enregistrés avec la partie. Leur nom commence par celui du mod, et 0 signifie « jamais réglé ».
- Ne jamais renommer un réglage publié ni changer le sens de ses valeurs : les parties existantes les contiennent.

## Compilation et pièges

- Seuls les fichiers `.script` sont compilés. Le compilateur ignore les `.reds` en annonçant tout de même un succès : compiler aussi un témoin volontairement faux, qui doit échouer.
- Préférer `@wrapMethod` à `@replaceMethod`, pour cohabiter avec les autres mods. Dans une méthode enveloppée, l'originale s'appelle par son propre nom, et les membres s'atteignent par `this.`.
- Prendre la `GameInstance` sur un objet du jeu (`player.GetGame()`). `GetGameInstance()` échoue sans message depuis un contrôleur d'interface ou un `ScriptableSystem` ajouté par un mod.
- `StrReplaceAll` modifie aussi le texte passé en premier argument (constaté en jeu) : ne jamais lui donner une variable réutilisée ensuite, et se méfier de même de `StrReplace`.
- Les objets peuvent apparaître (`OnGameAttached`) sur un fil de chargement : ne pas y modifier l'état d'un système partagé. Passer par `GameInstance.QueueScriptableSystemRequest`, comme le jeu.
- `GetPlayerControlledObject()` peut être vide au menu principal : toujours vérifier l'objet avant de s'en servir.
- Une fonction de tableau s'appelle sur une variable, pas sur le résultat d'une fonction.
- Préfixer par le nom du mod les classes, méthodes et champs ajoutés, ainsi que les noms de fichiers : deux mods ne doivent pas se heurter.
- `ScriptLogError` écrit dans `ScriptLogger.log` avec l'option `-logScripts` ; `FTLogWarning` n'y écrit rien. Retirer les traces d'essai avant une version.
- Essai local : option `-LoadScriptMods`, un dossier par mod dans `r6\c77\<Mod>`, contenant `about.json` et `r6\cache\final.redscripts` avec son `.h64`.

## Respect de la partie du joueur

- Aucun objet du joueur n'est détruit ou perdu par erreur : en cas de doute, ne rien faire.
- Ne toucher aux objets de quête que si le joueur l'a demandé par un réglage, et ne jamais les démonter. Ne jamais agir pendant un dialogue, une scène, une danse sensorielle, le mode photo ou une séquence avec Johnny.
- Pas de traitement à chaque image : réagir à un événement du jeu, ou espacer les vérifications.
- Le mod peut être retiré sans casser une sauvegarde. Indiquer dans le README ce qu'il y enregistre.

## Sources d'autres mods

- Chercher un exemple public avant de multiplier les essais en jeu.
- Vérifier la licence avant toute reprise. Sans licence libre, étudier seulement le principe et écrire son propre code. Les mods publiés sur Nexus n'autorisent pas la reprise sauf mention contraire.
- Pour du code sous licence MIT, conserver la mention de droit d'auteur et citer le projet dans le README.

## Livraison

- Une version doit pouvoir être refaite à partir du seul dépôt : archive par `tools/Creer-Archive.ps1`, page mod.io (image, description, fiche) dans `modio/`, à tenir à jour avant le tag.
- Compiler, essayer en jeu, puis seulement annoncer qu'une fonction marche. Dire ce qui n'a pas été essayé.
- Tenir à jour `CHANGELOG.md` sous « Non publié » et le README dans le même commit que le changement.
- Publier sur mod.io ou pousser sur GitHub seulement après accord explicite.
