# 🎥 Weazel News - Reporter Job System

Un système de job Reporter/Journaliste complet et optimisé pour FiveM avec ESX, ox_lib, ox_target et ox_inventory.

## ✨ Fonctionnalités

### 🎬 Système de Caméra
- Sortir/ranger une caméra avec animation
- Overlay NUI stylé "Breaking News" avec bannière animée
- Indicateur d'enregistrement en direct
- Ticker de news en bas d'écran
- Système DUI pour effets visuels autour de la tête
- Architecture prête pour diffusion live future

### 🎤 Équipements Reporter
- **Caméra**: Prop attaché correctement avec animations
- **Microphone**: Prop attaché avec animations
- **Carnet**: Pour prendre des notes
- DUI elements around head (interview mode)
- Gestion automatique des props (retrait en véhicule/mort)

### 📰 Système d'Articles
- Éditeur d'articles intégré (NUI)
- Publication d'articles avec titre et contenu
- Notification in-game pour tous les joueurs
- Envoi automatique sur Discord webhook
- Système anti-spam avec cooldown
- Validation et sanitisation des données

### 📦 Récolte et Production
- Récolte de **papier** et **encre**
- Fabrication de **journaux**
- Système de cooldown anti-abus
- Intégration complète avec ox_inventory
- Animations immersives

### 💰 Vente de Journaux
- Vente aux PNJ dans la rue via ox_target
- Détection intelligente du PNJ le plus proche
- Vérification de validité (pas en combat, pas mort, pas en véhicule)
- Prix variable et aléatoire
- Système d'acceptation/refus RP
- Cooldowns individuels et globaux

### 🎯 Menu Radial
- Intégration avec ox_lib radial menu
- Accès rapide à toutes les fonctionnalités
- Keybind F6 par défaut
- Interface intuitive et RP

## 📋 Prérequis

- **ESX Legacy** (dernière version)
- **ox_lib** (dernière version)
- **ox_target** (dernière version)
- **ox_inventory** (dernière version)
- **oxmysql** (pour les futures fonctionnalités)

## 🚀 Installation

### 1. Installation du Resource

1. Téléchargez ou clonez ce repository
2. Placez le dossier `zweazelnews` dans votre répertoire `resources/`
3. Ajoutez à votre `server.cfg`:

```cfg
ensure zweazelnews
```

### 2. Configuration des Items (ox_inventory)

Ajoutez ces items dans `ox_inventory/data/items.lua`:

```lua
['paper'] = {
    label = 'Papier',
    weight = 10,
    stack = true,
    close = true,
    description = 'Papier pour fabriquer des journaux'
},

['ink'] = {
    label = 'Encre',
    weight = 50,
    stack = true,
    close = true,
    description = 'Encre pour fabriquer des journaux'
},

['newspaper'] = {
    label = 'Journal Weazel News',
    weight = 100,
    stack = true,
    close = true,
    description = 'Un journal Weazel News à vendre'
},
```

### 3. Configuration du Job (ESX)

Le job `reporter` doit exister dans votre base de données ESX:

```sql
INSERT INTO `jobs` (`name`, `label`) VALUES
('reporter', 'Weazel News');

INSERT INTO `job_grades` (`job_name`, `grade`, `name`, `label`, `salary`) VALUES
('reporter', 0, 'freelance', 'Journaliste Freelance', 200),
('reporter', 1, 'reporter', 'Reporter', 400),
('reporter', 2, 'senior', 'Reporter Senior', 600),
('reporter', 3, 'chief', 'Rédacteur en Chef', 800),
('reporter', 4, 'boss', 'Directeur', 1000);
```

### 4. Configuration Discord Webhook

1. Créez un webhook dans votre serveur Discord
2. Ouvrez `config.lua`
3. Modifiez:

```lua
Config.DiscordWebhook = 'VOTRE_WEBHOOK_URL_ICI'
Config.DiscordLogo = 'URL_DE_VOTRE_LOGO'
```

### 5. Configuration des Localisations

Dans `config.lua`, ajustez les coordonnées selon votre serveur:

```lua
-- Récolte de papier
Config.HarvestLocations[1].coords = vector3(X, Y, Z)

-- Récolte d'encre
Config.HarvestLocations[2].coords = vector3(X, Y, Z)

-- Fabrication
Config.CraftingLocation.coords = vector3(X, Y, Z)
```

### 6. Personnalisation UI

Pour personnaliser le logo et les visuels:

1. Remplacez `ui/logo.png` par votre logo
2. Modifiez les couleurs dans `ui/style.css`
3. Ajustez les textes dans `locales/fr.lua` ou `locales/en.lua`

## 🎮 Utilisation

### Pour les Joueurs

1. **Obtenir le job**: `/setjob [id] reporter [grade]`
2. **Ouvrir le menu**: Appuyez sur `F6` ou utilisez le radial menu
3. **Récolter**: Allez aux points de récolte (blips sur la map)
4. **Fabriquer**: Allez au point de fabrication Weazel News
5. **Vendre**: Approchez des PNJ dans la rue et utilisez ox_target
6. **Sortir équipement**: Menu radial > Caméra/Micro/Carnet
7. **Publier article**: Menu radial > Publier Article

### Pour les Admins

#### Commandes Debug (si enabled dans config)
```
/testArticle - Tester les notifications d'articles
```

#### Vérifier les logs
- Les logs Discord apparaîtront dans votre channel configuré
- Les logs serveur avec `Config.Performance.enableDebug = true`

## ⚙️ Configuration Avancée

### Modifier les Prix de Vente

Dans `config.lua`:
```lua
Config.SellNewspaper = {
    price = {min = 50, max = 150}, -- Modifier ici
    acceptChance = 80, -- Pourcentage d'acceptation
}
```

### Modifier les Recettes de Craft

Dans `config.lua`:
```lua
Config.CraftingRecipes = {
    {
        name = 'newspaper',
        requires = {
            {item = 'paper', amount = 5}, -- Modifier les quantités
            {item = 'ink', amount = 2}
        },
        produces = {
            item = 'newspaper',
            amount = 1 -- Nombre de journaux produits
        }
    }
}
```

### Modifier les Cooldowns

```lua
Config.SellNewspaper.cooldown = 60000 -- 1 minute
Config.Articles.cooldown = 300000 -- 5 minutes
```

## 🎨 Personnalisation DUI

Pour ajouter des DUI personnalisés autour de la tête:

1. Modifiez `client/camera.lua`
2. Fonction `CreateHeadDUI()`
3. Ajoutez vos URLs d'images/vidéos

## 📊 Optimisation Performance

Le système est conçu pour être optimisé:
- ox_target gère automatiquement les entités proches
- Refresh rate configurable (`Config.Performance.targetRefreshRate`)
- Cleanup automatique des props et DUI
- Pas de boucles intensives

### Monitoring

```lua
Config.Performance = {
    enableDebug = true, -- Activer pour voir les logs
    maxNPCsToCheck = 50,
    maxRenderDistance = 100.0
}
```

## 🔮 Évolutions Futures

Le système est préparé pour:
- ✅ Site web Weazel News
- ✅ Diffusion live via Discord
- ✅ Diffusion live via téléphone in-game
- ✅ Multi-médias (autres chaînes TV)
- ✅ Système d'archives d'articles
- ✅ Système de réputation reporter

## 🐛 Troubleshooting

### Les blips n'apparaissent pas
- Vérifiez que vous avez le job reporter
- Redémarrez le resource: `/restart zweazelnews`

### Les items ne s'ajoutent pas
- Vérifiez que ox_inventory est bien démarré
- Vérifiez que les items sont dans `ox_inventory/data/items.lua`

### La caméra overlay ne s'affiche pas
- Vérifiez la console F8 pour les erreurs
- Vérifiez que NUI est chargé correctement

### Discord webhook ne fonctionne pas
- Vérifiez que l'URL est correcte dans `config.lua`
- Vérifiez que le webhook n'est pas expiré

### ox_target ne fonctionne pas sur les PNJ
- Assurez-vous que ox_target est bien démarré
- Vérifiez les permissions ox_target

## 📝 Credits

- **Développé pour**: ZweazelNews
- **Framework**: ESX Legacy
- **Libraries**: ox_lib, ox_target, ox_inventory
- **UI**: Custom NUI avec animations

## 📜 License

Ce script est fourni "tel quel" sans garantie. Vous êtes libre de le modifier pour votre serveur.

## 🤝 Support

Pour toute question ou problème:
1. Vérifiez d'abord ce README
2. Vérifiez les logs serveur/client (F8)
3. Vérifiez que toutes les dépendances sont à jour

## 🎯 Changelog

### Version 1.0.0 (2026-01-09)
- ✅ Système de récolte (papier, encre)
- ✅ Système de crafting (journaux)
- ✅ Système de vente aux PNJ
- ✅ Props (caméra, micro, carnet)
- ✅ Système de caméra avec overlay
- ✅ Publication d'articles
- ✅ Notifications in-game
- ✅ Discord webhook
- ✅ Radial menu integration
- ✅ Système DUI
- ✅ Multi-langue (FR/EN)
- ✅ Système anti-abus
- ✅ Optimisations performance

---

**🎥 Weazel News - Where The News Comes First! 📰**
