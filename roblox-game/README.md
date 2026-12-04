# 🟣 GOOBER GRAB — jeu Roblox « collect, steal & rebirth »

Jeu Roblox **100 % original** dans le genre le plus viral du moment :
**acheter des créatures rigolotes → elles rapportent de l'argent sans rien faire → voler celles des autres → rebirth**.
Toute la map, les créatures et l'interface sont générées **par le code** : aucun asset à importer.

---

## 🎮 Le concept (en 10 secondes)

1. Des **Brainrots** (créatures absurdes originales, 8 raretés de *Common* à *OG*) défilent sur un **tapis roulant**.
2. Tu les **achètes** → ils vont dans **ta base** et te rapportent **$/seconde**.
3. Tu peux **VOLER** les Goobers des autres (maintenir E), puis courir jusqu'à ta base avec le Goober sur la tête.
4. Le propriétaire peut te **GIFLER** (outil *Slap*) pour récupérer son Goober.
5. Tu peux **verrouiller ta base** pendant 60 s (bouton rouge).
6. **Rebirth** = tu recommences avec +50 % de gains à vie et un emplacement en plus.
7. **Mutations** rares : Gold x2, Diamond x5, **Rainbow x10**.
8. **Événements** toutes les 12 min : *Lucky Rush* (chance x3) ou *Cash Rush* (argent x2).

## 🔥 Pourquoi ça peut devenir viral

| Mécanique | Effet |
|---|---|
| Voler / se faire voler + gifles | Des moments drôles et dramatiques, parfaits pour **TikTok et YouTube Shorts** |
| Annonces dans tout le serveur (« X a volé Y à Z ! ») | Crée de la rivalité et donne envie de se venger |
| **Bonus +10 % par ami dans le serveur** (max +50 %) + bouton INVITE | Les joueurs ramènent eux-mêmes leurs amis |
| Raretés Mythic / Secret annoncées à tout le serveur | Effet « jackpot », on reste pour attendre la prochaine |
| Gains hors-ligne + récompense quotidienne avec série | Les joueurs reviennent chaque jour (rétention D1/D7) |
| Rebirth | Rejouabilité infinie |
| Classement mondial au spawn | Compétition entre joueurs |

## 💰 Monétisation (déjà codée)

**Game Passes** (achat unique) : `2x Cash` · `VIP` (+25 %, auto-collecte) · `+5 Slots` · `Speed Boots`
**Developer Products** (achetables plusieurs fois) : `Server Luck x3` (pour TOUT le serveur, annoncé à tous, très bon pour les ventes) · `Lucky Goober` (Epic garanti) · 3 packs d'argent (proportionnels à tes revenus, donc toujours utiles) · `Instant Lock`

Les achats sont sécurisés : un même reçu ne peut pas être crédité deux fois (`ProcessReceipt` idempotent + sauvegarde immédiate).

---

## 🎄 ÉVÉNEMENT DE NOËL « MERRY GOOBMAS » (inclus)

Il s'active **automatiquement du 1er décembre au 6 janvier**. Réglage : `Config.Christmas.Mode` (`"auto"`, `true` ou `false`).

**Ambiance**
- Sol enneigé, **neige qui tombe**, grand **sapin** avec étoile et boules, petits sapins, bonshommes de neige
- **Guirlandes qui clignotent** sur toutes les bases, toits enneigés, rails rouges façon sucre d'orge, panneau « MERRY GOOBMAS! »

**Gameplay de Noël**
- **7 Goobers de Noël** (nouvelle rareté *Festive*) : Snowgoob, Gingerbread Gus, Elfie Jingles, Rudolfo, Present Mimic, **Santa Goober** (très rare) et **Golden Reindeer** (exclusif au Festive Pass)
- Nouvelle mutation **Frozen** (x3), seulement pendant l'événement
- **Cadeaux qui tombent du ciel** toutes les 40 s : le premier qui les touche gagne de l'argent ou un Goober de Noël, ce qui fait courir tout le monde sur la map
- **Calendrier de l'Avent** : une case par jour du 1er au 25 décembre. Les jours 6, 12, 18 et 24 donnent un Goober de Noël et **le 25 donne Santa Goober**. Les joueurs reviennent donc tous les jours.
- Événement **Snowstorm** : les Goobers de Noël apparaissent 5 fois plus souvent

**À vendre en Robux (Noël)**
| Article | Type | Prix conseillé | Contenu |
|---|---|---|---|
| Festive Pass | Game Pass | 349 R$ | Golden Reindeer exclusif, cadeaux x2, traînée de neige |
| Christmas Bundle | Produit | 499 R$ | 2 h de revenus et 3 Goobers de Noël |
| Christmas Present | Produit | 99 R$ | Un Goober de Noël au hasard (avec une chance d'avoir Santa) |
| Snowstorm | Produit | 199 R$ | Goobers de Noël x5 pour **tout le serveur** pendant 10 min, annoncé à tous |
| Frozen Touch | Produit | 129 R$ | Ton meilleur Goober devient Frozen (x3) |

Dans la boutique du jeu, ils apparaissent **en premier**, sur fond rouge, sous le titre « CHRISTMAS LIMITED! ». Crée-les sur create.roblox.com comme les autres articles et colle leurs IDs dans `Config.luau`.

Commande admin : `/event snow` (lance une tempête de neige).

**Idées de vidéos TikTok / Shorts pour Noël** : « J'ai ouvert le calendrier de l'Avent jusqu'au 25 pour avoir Santa Goober », « On s'est battus pour un cadeau tombé du ciel », « J'ai volé le Golden Reindeer d'un VIP ».

---

## ✨ Mise à jour « HYPE » (décors, Brainrots, raretés folles)

**Décors refaits** : herbe et pavés en Terrain, étangs, ~70 arbres, buissons fleuris, lampadaires, fontaine,
nuages, éclairage *Future* + bloom + rayons du soleil. Les bases sont de vraies maisons : sol en marbre à damier,
murs en briques, piliers néon, toit en verre, lasers rouges quand la base est verrouillée, socles lumineux
(couleur = rareté), pièces d'or qui jaillissent quand tu encaisses.

**20 Brainrots originaux** (modèles construits par le code, avec chapeaux, lunettes, ailes, hélices…) :

| Rareté | Chance (sans boost) | Effets |
|---|---|---|
| Common / Rare / Epic | très fréquent → 1 sur ~16 | — / étincelles |
| Legendary | ~1 sur 64 | lumière |
| Mythic | ~1 sur 280 | lumière + annonce |
| Brainrot God | ~1 sur 1 750 | pilier de lumière, aura arc-en-ciel, **gros écran HYPE** |
| Secret | ~1 sur 12 000 | aura noire/rouge, **annonce MONDIALE** (tous les serveurs) |
| **OG** | **~1 sur 1 000 000** | aura dorée, écran qui tremble, **annonce MONDIALE** |

**Mutations** : Gold x2, Diamond x4, Frozen x3 (Noël), Lava x6 (pendant *Lava Rain*), Rainbow x10, Galaxy x15 (pendant *Galaxy Night*).

**Météos** (toutes les ~10 min) : *Lava Rain*, *Galaxy Night*, *Snowstorm* (Noël) → ciel, particules et mutations spéciales.

**ADMIN ABUSE** chaque **samedi à 17h UTC** (18h en France l'hiver) pendant 30 min : chance x10, argent x2,
Secret/OG x25, tapis plus rapide, météos en boucle. C'est LE rendez-vous à annoncer sur TikTok/Discord.

**Animations** : Brainrots qui se dandinent sur le tapis, qui flottent et tournent sur leur socle, bandes du tapis
qui défilent, écran « HYPE » (zoom + flash + caméra qui tremble) pour les raretés folles.

**Tes propres modèles** : mets un Model nommé comme l'id (ex. `gooberissimo`) dans
`ReplicatedStorage > GooberModels` et il remplace le modèle généré.

## 🌙 Mise à jour « AESTHETIC » (persos, hiver, nuit, gros shop)

- **Brainrots = vrais personnages** : une tête-objet (requin, tasse, frigo, banane, volcan, planète…)
  sur un vrai corps (baskets, jambes, t-shirt, bras, gants), 2 fois plus grands, ailes, capes, couronnes.
  Le code est dans `src/server/BrainrotRig.luau` (25 types de têtes, 10 chapeaux, 7 visages).
- **31 Brainrots** et **2 nouvelles raretés** : *Celestial* (~1 sur 5 millions) et *Infinity* (~1 sur 50 millions).
- **Hiver** (décembre → février) : neige au sol avec des touffes d'herbe, sapins enneigés, étangs gelés.
- **Cycle jour/nuit** de 12 min : la nuit, **chance x2** pour tout le serveur (annoncé à l'écran).
- **Maisons aesthetic** : enduit pastel, parquet, tapis bordé de néon, ruban LED, lanternes, baies vitrées,
  jardinières fleuries, guirlande lumineuse, toit-terrasse avec verrière.
- **Gros shop à onglets** :
  - *UPGRADES* (argent du jeu) : Cash Boost (+20%/niv), Golden Touch (achats qui deviennent GOLD), Sprint, Stronger Lock, Offline Earnings
  - *CRATES* (Robux) : Mythic / God / Secret Crate (rareté garantie)
  - *BOOSTS* : ADMIN ABUSE pour tout le serveur, x2 Cash 30 min, Server Luck, paquets d'argent
  - *PASSES* : 3x Cash, 2x Cash, Lucky Hands, VIP, +5 Slots, Speed Boots
  Crée les produits sur create.roblox.com et colle les IDs dans `Config.luau`.

## 🛠️ Installation (15 minutes)

### Option A — avec Rojo (recommandé)
```bash
# 1. Installer Rokit : https://github.com/rojo-rbx/rokit
rokit install            # installe Rojo (version dans rokit.toml)
# 2. Construire le fichier de jeu
cd roblox-game
rojo build -o GooberGrab.rbxl
```
3. Ouvre `GooberGrab.rbxl` dans **Roblox Studio** → **Play** pour tester.

### Option la plus simple : sans rien installer
```bash
cd roblox-game
python3 build_place.py      # crée GooberGrab.rbxlx
```
Double-clique sur `GooberGrab.rbxlx` (ou Studio → File → Open), puis **Play**.

### Option B — sans Rojo (copier-coller dans Studio)
Crée cette structure dans Studio, avec le contenu des fichiers :

| Fichier | Où dans Studio | Type |
|---|---|---|
| `src/shared/*.luau` | `ReplicatedStorage > Shared` (Folder) | **ModuleScript** (nom = nom du fichier sans `.luau`) |
| `src/server/Main.server.luau` | `ServerScriptService > Server` (Folder) | **Script** nommé `Main` |
| `src/server/*.luau` (les autres) | `ServerScriptService > Server` | **ModuleScript** |
| `src/client/Main.client.luau` | `StarterPlayer > StarterPlayerScripts > Client` (Folder) | **LocalScript** |

### Réglages obligatoires dans Studio
- **File → Publish to Roblox** (crée l'expérience).
- **Game Settings → Security → Enable Studio Access to API Services = ON** (sinon pas de sauvegarde).
- **Game Settings → Places → Max Players = 8** (8 bases par serveur).
- Avatar : R15, **Game Settings → Avatar → Collision = Inner Box** (conseillé).

### Brancher la monétisation
1. Sur **create.roblox.com → ton expérience → Monetization**, crée les 4 *Passes* et les 6 *Developer Products* (noms et prix conseillés dans `src/shared/Config.luau`).
2. Copie chaque **ID** dans `Config.GamePasses[...].Id` et `Config.DevProducts[...].Id`.
3. Tant qu'un ID vaut `0`, le bouton affiche « Coming soon ».

### Commandes admin (créateur du jeu, dans le chat)
Dans Studio toutes les commandes marchent pour toi. Tape-les avec `!` (ou `/`) :

- `!abuse` (ou `!abuse 120` pour 2 min) → lance l'ADMIN ABUSE
- `!event luck` · `!event cash` · `!event lava` · `!event galaxy` · `!event snow`
- `!give gooberissimo Galaxy` → te donne un Brainrot (id + mutation : Normal, Gold, Diamond, Frozen, Lava, Rainbow, Galaxy)
- `!cash 1000000` → de l'argent pour tester

Ids : bananito, tazzone, ciabattino, pomodorino, polpo, gattostiera, frigorifero, ranaravioli, pinguinopiano,
cactusso, elicotterino, muccavolante, lampadina, dinodisco, astrolasagna, vulcano, respaghettone, fantasmino,
robottone, squaloombra, gooberissimo, anguriello, squalino, cappuccinja, dragonissimo, angelotto, pianetino, infinitissimo (+ ceux de Noël : snowgoob, gingergus, elfiejingles, rudolfo, presentmimic, santagoober, goldenreindeer).

Pour être admin en ligne, ajoute ton UserId dans `Config.Admins`.

---

## ⚖️ Équilibrage
Tout se règle dans **`src/shared/Config.luau`** (prix du rebirth, durée du verrou, fréquence des événements, chances…) et **`src/shared/Goobers.luau`** (créatures, prix, revenus).
Pour ajouter une créature : ajoute une ligne dans `Goobers.List`, elle est automatiquement générée en 3D.

---

## 🚀 Plan de lancement pour viser 20 000 joueurs

> ⚠️ **Soyons honnêtes** : aucun code ne garantit 20 000 joueurs en même temps. Ça dépend surtout de la **miniature**, des **vidéos** et des **mises à jour**. Le jeu contient déjà les mécaniques qui fonctionnent, voici le plan pour les exploiter.

**Semaine 0 : finitions avant le lancement**
- **Icône et miniatures** : c'est le facteur n°1 du taux de clic. Gros Goober Rainbow, couleurs saturées, une émotion (choc, rire), un texte court du type « STEAL THE SECRET GOOBER! ». Fais 3 versions pour les **A/B tester** (Roblox le permet nativement).
- Ajoute des **sons** (gifle, achat, vol) avec des sons gratuits du Creator Store (cherche « slap », « cash »).
- Remplace les boules par de **vrais modèles 3D** de Goobers (Blender ou Creator Store) : c'est ce qui fait partager.
- Teste à 8 joueurs (Studio → Test → *Local Server*, 4 à 8 joueurs).

**Semaine 1 : le lancement**
- **Publicités Roblox** (Ads Manager) : 50 à 200 € pour amorcer. L'algorithme de Roblox recommande les jeux qui ont une bonne **rétention** et un bon **temps de jeu**, la pub sert seulement à démarrer.
- **TikTok / YouTube Shorts / Reels** : 2 à 3 vidéos par jour (« J'ai volé le Goober SECRET de mon ami », « Il m'a giflé à 1 mètre de ma base »…). C'est **LA** source de joueurs gratuits.
- Groupe Roblox + serveur Discord (codes, annonces des mises à jour).

**Ensuite : mises à jour chaque semaine (indispensable)**
- Nouveaux Goobers chaque **samedi** à heure fixe, avec un compte à rebours dans le jeu (les joueurs se connectent en même temps, ce qui crée des pics de joueurs simultanés).
- Événements à thème (Halloween, Noël, Saint-Valentin…), mutations limitées, codes promo.
- Suis les statistiques dans **Creator Dashboard → Analytics** : rétention D1 (vise plus de 20 %), durée de session, conversion des achats.

**Combien ça rapporte**
- Les Robux gagnés s'échangent contre de l'argent réel via **DevEx** (il faut avoir 13 ans ou plus, au moins 30 000 Robux et un compte vérifié).
- Ordre de grandeur : un jeu à quelques milliers de joueurs simultanés avec une bonne monétisation peut rapporter **plusieurs milliers d'euros par mois**.

---

## 📁 Structure
```
roblox-game/
├── default.project.json      # config Rojo
├── rokit.toml
└── src/
    ├── shared/   Config, Goobers, Util           (ReplicatedStorage)
    ├── server/   Main + services                 (ServerScriptService)
    │   ├── World               map générée en code
    │   ├── DataService         sauvegarde DataStore
    │   ├── BaseService         bases, revenus, collecte, verrou
    │   ├── ConveyorService     tapis roulant + achat
    │   ├── StealService        vol + gifle (Slap)
    │   ├── ProgressService     argent, rebirth, daily, offline, bonus amis
    │   ├── MonetizationService game passes + produits Robux
    │   ├── EventService        chance / événements / tempête de neige
    │   ├── ChristmasService    déco de Noël, cadeaux, calendrier de l'Avent, Festive Pass
    │   └── LeaderboardService  classement mondial
    └── client/   Main.client   HUD, boutique, notifications, effets
```
