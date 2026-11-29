---
title: "Molécules en 3D dans Hugo avec 3dmol4hugo"
date: 2026-11-27
draft: false
tags:
  - Hugo
  - chimie
  - biologie
  - 3d
  - molécule
  - vibe coding
categories:
  - Comment
slug: ''
coverImage: ''
summary: "Intégration de représentations 3D interactives de molécules et protéines dans Hugo avec 3Dmol.js et le module 3dmol4hugo."
---

Après [openbook4hugo](https://github.com/drgoulu/openbook4hugo) pour les références de livres et [altmetric4hugo](https://github.com/drgoulu/altmetric4hugo) pour les publications scientifiques (voir ma [migration de WordPress à Hugo](/2026/08/24/migration/)), voici un nouveau module Hugo : [**3dmol4hugo**](https://github.com/drgoulu/3dmol4hugo).

Il permet d'intégrer directement dans vos articles en [Markdown](w:) des représentations 3D interactives de [molécules](w:Molécule) et de [protéines](w:Protéine) en s'appuyant sur la bibliothèque [3Dmol.js](https://3dmol.csb.pitt.edu/), que vous pouvez manipuler (rotation, zoom) à la souris ou au doigt.

Le module supporte les identifiants [**PubChem**](w:) (`cid`), les codes de la [**Protein Data Bank**](w:) (`pdb`), ainsi que les fichiers de structures moléculaires locaux ou distants (`.sdf`, `.mol2`, `.xyz`, `.pdb`, `.cif`, `.cube`) avec différents styles de rendu (`stick`, `sphere`, `cartoon`, `line`, `cross`), surfaces, rotation automatique (`spin`) et liens de référence.

---

## 1. Depuis PubChem (par identifiant `cid`)

Idéal pour afficher rapidement n'importe quelle petite molécule connue, comme la [caféine](w:) (`cid="2519"`), avec rotation continue sur l'axe vertical par défaut :

{{< molecule cid="2519" show_reference=true >}}

```markdown
{{</* molecule cid="2519" show_reference=true */>}}
```

---

## 2. Depuis la Protein Data Bank (par code `pdb`)

Pratique pour les macromolécules, protéines et acides nucléiques avec un rendu ruban (`cartoon:color=spectrum`) :

{{< molecule pdb="4N8T" style="cartoon:color=spectrum" height="450px" show_reference=true >}}

```markdown
{{</* molecule pdb="4N8T" style="cartoon:color=spectrum" height="450px" show_reference=true */>}}
```

On peut également ajouter une légende personnalisée (`caption`) qui conserve automatiquement le lien vers la fiche RCSB PDB :

{{< molecule pdb="1BNA" style="cartoon:color=spectrum;stick:radius=0.12" caption="Dodécamère d'ADN B (PDB: 1BNA)" >}}

```markdown
{{</* molecule pdb="1BNA" style="cartoon:color=spectrum;stick:radius=0.12" caption="Dodécamère d'ADN B (PDB: 1BNA)" */>}}
```

---

## 3. Depuis un fichier local ou distant (`.sdf`, `.mol2`, `.xyz`, `.pdb`)

Placez votre fichier exporté (par exemple depuis MolDraw ou [Avogadro](<w:Avogadro (logiciel)>)) dans `static/molecules/` ou directement dans le dossier de l'article (*Page Bundle*) :

### Benzène (`static/molecules/benzene.sdf`, sans rotation automatique)

{{< molecule src="/molecules/benzene.sdf" spin="false" show_reference=true >}}

```markdown
{{</* molecule src="/molecules/benzene.sdf" spin="false" show_reference=true */>}}
```

### Éthanol (`static/molecules/ethanol.xyz`)

{{< molecule src="/molecules/ethanol.xyz" show_reference=true >}}

```markdown
{{</* molecule src="/molecules/ethanol.xyz" show_reference=true */>}}
```

---

## 4. Syntaxe raccourcie (paramètres positionnels) et alias `3dmol`

Le shortcode est utilisable indifféremment sous le nom `molecule` ou `3dmol`. Il détecte automatiquement si le premier argument positionnel est un identifiant PubChem (numérique ou `cid:...`), un code PDB (4 caractères alphanumériques ou `pdb:...`), ou un chemin de fichier, et accepte un style optionnel en second paramètre :

### Aspirine (`{{</* 3dmol "2244" */>}}`)

{{< 3dmol "2244" >}}

```markdown
{{</* molecule "2519" */>}}
{{</* 3dmol "2244" */>}}
{{</* 3dmol "4N8T" "cartoon:color=spectrum" */>}}
{{</* molecule "/molecules/benzene.sdf" */>}}
```

---

## Installation dans votre site Hugo

### Comme module Hugo (recommandé)

1. Initialisez les modules Hugo dans votre site (si ce n'est pas déjà fait) :
   ```bash
   hugo mod init mon-site
   ```

2. Ajoutez `3dmol4hugo` à la configuration de votre site (`hugo.yaml`, `config.yaml` ou `config/_default/module.yaml`) :
   ```yaml
   module:
     imports:
       - path: github.com/drgoulu/3dmol4hugo
   ```

3. *(Optionnel)* Le shortcode charge automatiquement `3Dmol-min.js` une seule fois par page via `.Page.Scratch`. Si vous utilisez [Hugo Blox](https://hugoblox.com/), les hooks CSS sont enregistrés automatiquement ; sur un thème Hugo standard, vous pouvez inclure la feuille de style dans votre `<head>` :
   ```html
   {{ partial "3dmol/css.html" . }}
   ```

### Configuration globale (`config.yaml` / `hugo.yaml`)

Vous pouvez définir les paramètres par défaut à l'échelle du site sous `params.molecule` :

```yaml
params:
  molecule:
    style: "stick:radius=0.15;sphere:scale=0.3"
    width: "100%"
    height: "350px"
    bg: "0xffffff"
    spin: "true"              # "true" (axis:y;speed:0.5), "false", ou ex. "axis:x;speed:1"
    float: "none"             # Options : "none", "left", "right", "center"
    show_reference: false     # Affiche la référence (ex. PubChem CID: 2519, PDB: 4N8T) sous le viewer
    link_reference: true      # Transforme la référence en lien cliquable vers PubChem, RCSB PDB ou le fichier
```

---

## Référence des paramètres

| Paramètre | Type | Défaut | Description |
|-----------|------|--------|-------------|
| `cid` (ou `0`) | String | `""` | Identifiant PubChem Compound ID (ex. `2519` pour la caféine) |
| `pdb` (ou `0`) | String | `""` | Code Protein Data Bank à 4 caractères (ex. `4N8T`, `1BNA`) |
| `src` / `href` / `url` / `file` (ou `0`) | String | `""` | Chemin ou URL vers un fichier moléculaire (`.sdf`, `.mol2`, `.xyz`, `.pdb`, `.cif`, `.cube`) |
| `type` / `format` | String | `""` | Format explicite du fichier (`sdf`, `pdb`, `mol2`, `xyz`, `cif`, `cube`) |
| `style` (ou `1`) | String | `"stick:radius=0.15;sphere:scale=0.3"` | Spécification de style 3Dmol.js (`stick`, `sphere`, `cartoon:color=spectrum`, `line`, `cross`) |
| `surface` | String | `""` | Spécification de surface 3Dmol.js (ex. `"opacity:0.7;color:white"`) |
| `select` | String | `""` | Sélection d'atomes pour le style |
| `labelres` | String | `""` | Style des étiquettes de résidus |
| `width` | String | `"100%"` | Largeur du conteneur |
| `height` | String | `"350px"` | Hauteur du conteneur |
| `bg` / `background` | String | `"0xffffff"` | Couleur d'arrière-plan (code hexadécimal `0xffffff` ou nom de couleur) |
| `alpha` / `backgroundalpha` | String | `""` | Opacité de l'arrière-plan (`0.0` à `1.0`) |
| `spin` | String / Boolean | `"true"` | Rotation continue (`"true"` applique `axis:y;speed:0.5`, `"false"` désactive, ou chaîne personnalisée ex. `"axis:x;speed:1"`) |
| `ui` | Boolean | `false` | Active l'interface interactive intégrée de 3Dmol.js (`true` / `false`) |
| `float` / `align` | String | `"none"` | Alignement (`none`, `left`, `right`, `center`) |
| `caption` | String | `""` | Légende personnalisée affichée sous le viewer |
| `show_reference` / `ref` | Boolean | `false` | Affiche la référence de l'identifiant sous le viewer |
| `link_reference` / `link` | Boolean | `true` | Transforme la référence/légende en lien externe cliquable |
| `ref_label` / `label` | String | `auto` | Libellé personnalisé pour la référence |
| `ref_url` / `ref_link` | String | `auto` | URL cible personnalisée pour le lien de référence |
| `id` | String | `auto` | Attribut HTML `id` personnalisé du viewer |
| `class` | String | `""` | Classe(s) CSS supplémentaire(s) |
