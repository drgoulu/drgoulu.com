---
title: 3D Molecules in Hugo with 3dmol4hugo
date: 2026-11-29
draft: false
tags:
  - Hugo
  - chemistry
  - biology
  - 3d
  - molecule
  - vibe coding
categories:
  - How
slug: ''
coverImage: ''
summary: Embedding interactive 3D representations of molecules and proteins in Hugo using 3Dmol.js and the 3dmol4hugo module.
---

While preparing an upcoming post, I wanted to display nice 3D molecules on this blog, like the menthol molecule in [this article](/2010/08/01/molecules-dete-et-divers/){{< figure src="https://drgoulu.com/posts/2010/images/41fc5fd4e31c34907ca2011dbb74ed61.gif" >}}

Back then I had found a ready-made animated GIF on Wikipedia, and while there are websites for visualizing molecules in 3D (such as [MolView](https://app.molview.com) or [MolDraw](https://www.moldraw.com)) and exporting them in various image formats, there was no simple, automatic solution for embedding them directly into Hugo.

So I "vibe coded" a new Hugo module:

## [**3dmol4hugo**](https://github.com/drgoulu/3dmol4hugo)

It lets you embed interactive 3D representations of [molecules](w:Molecule) and [proteins](w:Protein) powered by the [3Dmol.js](https://3dmol.csb.pitt.edu/) library directly into your posts.

The shortcode supports [**PubChem**](w:PubChem) identifiers (`cid`), [**Protein Data Bank**](w:Protein_Data_Bank) codes (`pdb`), as well as local or remote molecular structure files (`.sdf`, `.mol2`, `.xyz`, `.pdb`, `.cif`, `.cube`) with various rendering styles (`stick`, `sphere`, `cartoon`, `line`, `cross`), surfaces, automatic rotation (`spin`), and reference links.

### Examples:

#### 1. PubChem (by `cid` identifier)

Ideal for quickly displaying any well-known small molecule, such as [caffeine](w:Caffeine) (`cid="2519"`), with continuous rotation around the vertical axis enabled by default:

{{< 3dmol cid="2519" show_reference="true" >}}

```markdown
{{</* molecule cid="2519" show_reference=true */>}}
```

#### 2. Protein Data Bank (by `pdb` code)

Handy for macromolecules, proteins, and nucleic acids using a ribbon (`cartoon:color=spectrum`) representation:

{{< 3dmol height="450px" pdb="4N8T" show_reference="true" style="cartoon:color=spectrum" >}}

```markdown
{{</* molecule pdb="4N8T" style="cartoon:color=spectrum" height="450px" show_reference=true */>}}
```

You can also add a custom `caption`, which automatically preserves the link to the RCSB PDB entry:

{{< 3dmol caption="B-DNA Dodecamer (PDB: 1BNA)" pdb="1BNA" style="cartoon:color=spectrum;stick:radius=0.12" >}}

```markdown
{{</* molecule pdb="1BNA" style="cartoon:color=spectrum;stick:radius=0.12" caption="B-DNA Dodecamer (PDB: 1BNA)" */>}}
```

#### 3. Local or remote file (`.sdf`, `.mol2`, `.xyz`, `.pdb`)

Place your exported file (for example from MolDraw or [Avogadro](<w:Avogadro (software)>)) in `static/molecules/` or directly inside the post's folder (_Page Bundle_):

##### - Benzene (`static/molecules/benzene.sdf`, without automatic rotation)

{{< 3dmol show_reference="true" spin="false" src="/molecules/benzene.sdf" >}}

```markdown
{{</* molecule src="/molecules/benzene.sdf" spin="false" show_reference=true */>}}
```

##### - Ethanol (`static/molecules/ethanol.xyz`)

{{< 3dmol show_reference="true" src="/molecules/ethanol.xyz" >}}

```markdown
{{</* molecule src="/molecules/ethanol.xyz" show_reference=true */>}}
```

#### 4. Shorthand syntax (positional parameters) and `3dmol` alias

The shortcode can be called either as `molecule` or `3dmol`. It automatically detects whether the first positional argument is a PubChem identifier (numeric or `cid:...`), a PDB code (4 alphanumeric characters or `pdb:...`), or a file path, and accepts an optional rendering style as a second positional parameter:

##### Aspirin (`{{</* 3dmol "2244" */>}}`)

{{< 3dmol cid="2244" >}}

```markdown
{{</* molecule "2519" */>}}
{{</* 3dmol "2244" */>}}
{{</* 3dmol "4N8T" "cartoon:color=spectrum" */>}}
{{</* molecule "/molecules/benzene.sdf" */>}}
```
