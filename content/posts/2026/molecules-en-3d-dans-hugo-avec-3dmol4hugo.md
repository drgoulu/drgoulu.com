---
title: Molécules en 3D dans Hugo avec 3dmol4hugo
date: 2026-11-29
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
summary: Intégration de représentations 3D interactives de molécules et protéines dans Hugo avec 3Dmol.js et le module 3dmol4hugo.
---

En préparation d'un prochain article, j'avais envie de pouvoir représenter de jolies molécules dans ce blog, comme le menthol dans [cet article](/2010/08/01/molecules-dete-et-divers/){{< figure src="https://drgoulu.com/posts/2010/images/41fc5fd4e31c34907ca2011dbb74ed61.gif" >}}

Mais là j'avais trouvé un gif animé tout fait sur Wikipedia, et s'il existe des sites permettant de visualiser des molécules en 3D (comme [molview](https://app.molview.com)  ou [moldraw](https://www.moldraw.com)) et de les exporter dans divers format image, il n'y avait rien de tout simple et automatique pour l'intégration dans Hugo

J'ai donc "vibe codé" un nouveau module Hugo : 

## [**3dmol4hugo**](https://github.com/drgoulu/3dmol4hugo)

Il permet d'intégrer directement des représentations 3D interactives de [molécules](w:Molécule) et de [protéines](w:Protéine) en s'appuyant sur la bibliothèque [3Dmol.js](https://3dmol.csb.pitt.edu/).

Le shortcode  supporte les identifiants [**PubChem**](w:) (`cid`), les codes de la [**Protein Data Bank**](w:) (`pdb`), ainsi que les fichiers de structures moléculaires locaux ou distants (`.sdf`, `.mol2`, `.xyz`, `.pdb`, `.cif`, `.cube`) avec différents styles de rendu (`stick`, `sphere`, `cartoon`, `line`, `cross`), surfaces, rotation automatique (`spin`) et liens de référence.

### Exemples:

#### 1. PubChem (par identifiant `cid`)

Idéal pour afficher rapidement n'importe quelle petite molécule connue, comme la [caféine](w:) (`cid="2519"`), avec rotation continue sur l'axe vertical par défaut :

{{< 3dmol cid="2519" show_reference="true" >}}

```markdown
{{</* molecule cid="2519" show_reference=true */>}}
```

#### 2. Protein Data Bank (par code `pdb`)

Pratique pour les macromolécules, protéines et acides nucléiques avec un rendu ruban (`cartoon:color=spectrum`) :

{{< 3dmol height="450px" pdb="4N8T" show_reference="true" style="cartoon:color=spectrum" >}}

```markdown
{{</* molecule pdb="4N8T" style="cartoon:color=spectrum" height="450px" show_reference=true */>}}
```

On peut également ajouter une légende personnalisée (`caption`) qui conserve automatiquement le lien vers la fiche RCSB PDB :

{{< 3dmol caption="Dodécamère d'ADN B (PDB: 1BNA)" pdb="1BNA" style="cartoon:color=spectrum;stick:radius=0.12" >}}

```markdown
{{</* molecule pdb="1BNA" style="cartoon:color=spectrum;stick:radius=0.12" caption="Dodécamère d'ADN B (PDB: 1BNA)" */>}}
```

#### 3. Fichier local ou distant (`.sdf`, `.mol2`, `.xyz`, `.pdb`)

Placez votre fichier exporté (par exemple depuis MolDraw ou [Avogadro](<w:Avogadro (logiciel)>)) dans `static/molecules/` ou directement dans le dossier de l'article (_Page Bundle_) :

##### - Benzène (`static/molecules/benzene.sdf`, sans rotation automatique)

{{< 3dmol show_reference="true" spin="false" src="/molecules/benzene.sdf" >}}

```markdown
{{</* molecule src="/molecules/benzene.sdf" spin="false" show_reference=true */>}}
```

##### - Éthanol (`static/molecules/ethanol.xyz`)

{{< 3dmol show_reference="true" src="/molecules/ethanol.xyz" >}}

```markdown
{{</* molecule src="/molecules/ethanol.xyz" show_reference=true */>}}
```

#### 4. Syntaxe raccourcie (paramètres positionnels) et alias `3dmol`

Le shortcode est utilisable indifféremment sous le nom `molecule` ou `3dmol`. Il détecte automatiquement si le premier argument positionnel est un identifiant PubChem (numérique ou `cid:...`), un code PDB (4 caractères alphanumériques ou `pdb:...`), ou un chemin de fichier, et accepte un style optionnel en second paramètre :

##### Aspirine (`{{</* 3dmol "2244" */>}}`)

{{< 3dmol cid="2244" >}}

```markdown
{{</* molecule "2519" */>}}
{{</* 3dmol "2244" */>}}
{{</* 3dmol "4N8T" "cartoon:color=spectrum" */>}}
{{</* molecule "/molecules/benzene.sdf" */>}}
```
