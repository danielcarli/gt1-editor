# GT-1 Editor

[Português](README.pt-BR.md) · [English](README.md) · **Français** · [Deutsch](README.de.md) · [Español](README.es.md) · [Italiano](README.it.md)

### L'éditeur que votre BOSS GT-1 méritait : clair, rapide et sur n'importe quel ordinateur.

Construisez vos sons en faisant glisser des blocs, voyez chaque effet dessiné comme la vraie pédale et envoyez au pédalier les sons de **224 morceaux célèbres**, prêts à jouer. Fonctionne sous **Windows, macOS et Linux**. Libre et gratuit.

![Éditeur : chaîne de signal et ampli](docs/screenshots/fr/01-editor.png)

> Projet indépendant et **non officiel**, sans lien avec BOSS ni Roland. Version 0.3, en test : sauvegardez vos patches avant d'écrire dans le pédalier (l'éditeur le fait aussi).

## Pourquoi ce projet existe

GT-1 Editor est né d'un besoin personnel. Je suis designer, guitariste et informaticien, et la GT-1 est un excellent pédalier : compact, avec un vrai son et beaucoup de fonctions. Le logiciel fourni avec lui ne suit pas. D'après mon expérience, il ne tournait que sous Windows, il était lent et son interface était confuse : modifier un son devenait une corvée.

J'ai donc réuni mes trois métiers : le **design** pour une interface claire, la **guitare** pour savoir ce qui compte quand on joue, et l'**informatique** pour que tout fonctionne bien sur n'importe quel système.

Il manquait autre chose : savoir **comment construire le son d'un morceau**. C'est pourquoi l'éditeur inclut une bibliothèque de morceaux qui montre, bloc par bloc, comment régler la chaîne de signal pour s'approcher du son original.

## Points forts

- 🖥️ **Fonctionne sur n'importe quel ordinateur.** Windows, macOS et Linux, avec installateur et paquets prêts à l'emploi.
- 🎛️ **Interface claire et rapide.** La chaîne de signal reste visible : glissez pour changer l'ordre, cliquez pour activer ou couper un bloc. Chaque ampli et chaque pédale est dessiné comme le vrai matériel, avec des potards que l'on tourne à la souris.
- 🎸 **224 sons de morceaux célèbres.** Le top 100 mondial, le top 40 du Brésil, le top 10 de France, d'Allemagne, d'Espagne et d'Italie, et 44 classiques. Chacun avec le matériel d'origine, la chaîne montée sur la GT-1 et des conseils de jeu.
- 🎤 **Setlist pour la scène.** Choisissez jusqu'à 99 morceaux, mettez-les dans l'ordre du concert et écrivez-les tous d'un coup dans le pédalier.
- 🛟 **Sûr.** Chaque emplacement est sauvegardé avant l'écriture et relu ensuite. Tout emplacement peut être restauré.
- 📖 **Aide illustrée.** Les 108 amplis et effets expliqués, avec le vrai matériel dont chacun s'inspire.
- 🌍 **6 langues.** Portugais, anglais, français, allemand, espagnol et italien.
- 🔄 **Mise à jour en un clic.** Cliquez sur la version, en bas à droite, pour trouver et installer la nouvelle.
- 💚 **Libre et gratuit.** Open source (GPL-3.0).

## L'objectif

**Offrir aux guitaristes un éditeur moderne, beau et simple pour les pédaliers BOSS, sur n'importe quel système.**

La GT-1 est la première. L'idée est de prendre en charge d'autres modèles BOSS, mais chaque pédalier doit d'abord être testé sur le vrai matériel, car l'éditeur écrit dans sa mémoire. **Si vous avez un autre pédalier BOSS et voulez aider** (en le prêtant, en testant ou en envoyant des captures MIDI), ouvrez une [issue](https://github.com/danielcarli/gt1-editor/issues).

## Installer

Téléchargez la [dernière version](https://github.com/danielcarli/gt1-editor/releases/latest) ou utilisez les commandes ci-dessous. Les liens fonctionneront dès la publication de la première version. D'ici là, les paquets de chaque commit sont dans les artefacts de la [CI](https://github.com/danielcarli/gt1-editor/actions).

| Système | Installation |
|---|---|
| **Windows** 10/11 | Téléchargez et lancez l'[installateur](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64-setup.exe). Sans installation : [.zip](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-windows-x64.zip). |
| **Ubuntu, Debian, Mint, Pop!_OS** | `wget https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-amd64.deb && sudo apt install ./gt1-editor-linux-amd64.deb` |
| **Fedora** | `sudo dnf install https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **openSUSE** | `sudo zypper install --allow-unsigned-rpm https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-linux-x86_64.rpm` |
| **Arch, Manjaro, Omarchy** | `yay -S gt1-editor` (AUR, une fois publié ; d'ici là : `git clone` de ce dépôt puis `bin/install`) |
| **macOS** | Téléchargez le [.dmg](https://github.com/danielcarli/gt1-editor/releases/latest/download/gt1-editor-macos.dmg) et glissez l'app dans Applications. |

Une fois installé, **GT-1 Editor** apparaît dans le menu des applications. Branchez la GT-1 en USB et ouvrez l'éditeur : il trouve le pédalier tout seul.

- **Windows :** l'installateur n'est pas signé, SmartScreen peut donc afficher un avertissement. Cliquez sur « Informations complémentaires » puis « Exécuter quand même ». Si Windows ne reconnaît pas la GT-1, installez le pilote USB BOSS de la GT-1 (site BOSS, rubrique support).
- **macOS :** l'app n'est pas signée. La première fois, faites un clic droit sur l'app, choisissez « Ouvrir » et confirmez.
- **Linux :** les paquets `.deb` et `.rpm` embarquent leur propre Qt dans `/opt/gt1-editor` et ne dépendent pas du Qt de la distribution. La CI teste l'installation sur Ubuntu 22.04 et 24.04, Debian 12, Fedora 41 et openSUSE Tumbleweed (64 bits).
- **Mettre à jour :** cliquez sur la version en bas à droite de l'app. Sous Windows et avec les paquets `.deb`/`.rpm`, elle se télécharge et s'installe toute seule. Sous macOS, le `.dmg` s'ouvre. Avec l'AUR, mettez à jour via `yay`.

## Utilisation

### 1. Modifier un son

Cliquez sur un bloc de la chaîne pour voir ses réglages. Glissez-le pour changer l'ordre et utilisez le bouton rond pour l'activer ou le couper.
Le panneau de droite affiche en grand la valeur du potard que vous tournez, avec tous les paramètres du bloc.

![Éditeur avec le delay sélectionné](docs/screenshots/fr/02-editor-delay.png)

### 2. Choisir le son d'un morceau

Dans l'onglet **Presets**, filtrez par pays et par genre, ou cherchez par titre, artiste ou guitariste.
Chaque preset montre le matériel d'origine, la chaîne montée sur la GT-1, un conseil de jeu et les sources. « Charger dans l'éditeur » charge le son pour que vous l'ajustiez.

![Presets suggérés](docs/screenshots/fr/03-presets.png)

Les filtres tiennent sur deux lignes : **pays** (International, Brésil, France, Allemagne, Espagne, Italie) et **genre** (Rock, Metal, Alternatif et punk…). Chaque famille de genres s'ouvre sur ses propres genres, et chaque filtre indique combien de presets il contient.
Quand le pédalier n'a pas ce qu'utilisait l'original (guitare acoustique, claviers, deux guitares, Leslie, talk box, accordage différent), le preset simplifie et le conseil explique ce qui a changé.

![Filtre : France et Rock](docs/screenshots/fr/04-presets-filter.png)

### 3. Préparer la setlist et l'écrire dans le pédalier

Dans l'onglet **Setlist**, cochez les morceaux à droite (ou utilisez « Ajouter à la setlist » sur un preset). Glissez par la poignée ⋮⋮ ou utilisez ↑ ↓ pour changer l'ordre.
Chaque morceau va dans un emplacement, à partir de celui choisi dans « Commencer à ». Avec la GT-1 branchée, la liste montre le patch que contient aujourd'hui chaque emplacement.

![Setlist](docs/screenshots/fr/05-setlist.png)

« Écrire dans la GT-1 » montre, emplacement par emplacement, ce qui sort et ce qui entre, et demande une confirmation.
Chaque emplacement est sauvegardé (`.tsl` et `.bin`) avant l'écriture, puis relu pour vérification. Vous pouvez vous arrêter en cours de route, et tout emplacement revient avec « Restaurer une sauvegarde… ».

![Confirmation avant d'écrire la setlist](docs/screenshots/fr/06-setlist-write.png)

### 4. Garder vos propres presets

« Enregistrer dans Mes presets… » (Ctrl+B) conserve le patch en cours d'édition, avec tous ses blocs et valeurs, sous un nom et des notes à vous. L'onglet **Mes presets** les liste, prêts à être ouverts dans l'éditeur ou ajoutés à la setlist.
« Importer… » et « Exporter… » lisent et écrivent des fichiers BOSS TONE STUDIO (`.tsl`), avec un patch ou un live set entier par fichier.

![Mes presets](docs/screenshots/fr/08-my-presets.png)

### 5. Comprendre chaque ampli et effet

L'onglet **Aide** (F1) explique chaque ampli et effet de la GT-1 et montre le vrai matériel dont il s'inspire, avec le même dessin que dans l'éditeur. Le bouton **?** de chaque bloc affiche la même explication sans quitter l'écran.

![Aide](docs/screenshots/fr/07-help.png)

## Raccourcis

| Touche | Action |
|---|---|
| `1` … `0` | Sélectionner un bloc |
| `[` `]` | Bloc précédent / suivant |
| `{` `}` | Déplacer le bloc sélectionné dans la chaîne |
| `T` | Activer/couper le bloc sélectionné |
| `↑` `↓` | Modifier le potard actif (Maj : ×10) |
| `R` | Relire le nom du patch |
| `M` | Afficher/masquer le moniteur MIDI |
| `Ctrl+N` `Ctrl+O` `Ctrl+S` | Nouveau, ouvrir, enregistrer un preset |
| `Ctrl+B` | Enregistrer dans Mes presets |
| `Ctrl+Tab` `Ctrl+Maj+Tab` | Onglet suivant / précédent (aussi `Ctrl+PgSuiv` `Ctrl+PgPréc`) |
| `Ctrl+1` … `Ctrl+9` | Aller à un onglet (9 : le dernier) |
| `Tab` `Entrée` | Contrôle suivant / l'actionner ; les flèches parcourent les listes |
| `Alt+↑` `Alt+↓` `Suppr` | Setlist : déplacer ou retirer le morceau actif |
| `F1` | Onglet d'aide (amplis et effets) |
| `?` | Liste des raccourcis |
| `Q` | Quitter |

Toutes les fonctions s'utilisent au clavier, et les contrôles ont des noms, états et valeurs pour les lecteurs d'écran.

## Pour les développeurs

Écrit en Qt 6 Quick (QML) + C++20, MIDI via RtMidi. Pour compiler : Qt 6 (base, declarative), un compilateur C++20 et, sous Linux, `alsa-lib`.

```bash
bin/build            # qmake6 + make → build/gt1-editor
build/gt1-editor
bin/test             # tests, offscreen
bin/install          # Arch/Omarchy : paquet makepkg depuis cette arborescence
bin/screenshots      # génère les images de ce README dans les 6 langues
bin/measure          # mesure le processeur et la mémoire, pour comparer avant et après un changement
```

`build/gt1-editor --screenshot out.png [--size 1342x714] [--select delay] [--on delay] [--tab editor|presets|setlist|help] [--setlist id1,id2…] [--dialog …] [--language fr] [--offline]` effectue le rendu sans ouvrir de fenêtre.

Les paquets sont produits par la CI (`.github/workflows/build.yml`) : `packaging/linux` (`.deb`/`.rpm` avec nfpm), `packaging/windows` (Inno Setup) et `packaging/aur`. Un tag `v*` publie le tout dans une Release GitHub. La documentation interne (`docs/`) est en portugais.

## Licence

GPL-3.0-or-later. Voir `LICENSE` et, pour les composants tiers, `NOTICE.md`. BOSS et GT-1 sont des marques de Roland Corporation, citées uniquement pour identifier le matériel compatible.
