# Architecture — `iaria`

| Field | Value |
| :--- | :--- |
| Document | `ARCHITECTURE.md` |
| Project | `IARIA_template/iaria` |
| Status | Initial baseline |
| Last updated | 2026-12-08 |
| Companion document | [REQUIREMENTS.md](REQUIREMENTS.md) |

> This document describes the **solution space**: how the package is built and why.
> Requirements and publisher rules live in [REQUIREMENTS.md](REQUIREMENTS.md).

## 1. System context

`iaria` is a thin, opinionated layer over `IEEEtran`. It adds the IARIA citation style, the IARIA deviations from IEEE layout, optional author features, and a CTAN-oriented build.

```text
                         +-----------------------------------+
                         |            IARIA rules            |
                         |  formatting guide / editorial     |
                         +-----------------+-----------------+
                                           | constrains
                                           v
  Author  ----- writes ----->  +-------------------------+  ---- compiles ---->  PDF
                               |   iaria document class  |
                               |  + examples + docs      |
                               +-----+-------------+-----+
                                     |             |
                        builds on    |             |  packaged as
                                     v             v
                              +-------------+  +-----------+
                              |  IEEEtran   |  |   CTAN    |
                              |  base class |  |  archive  |
                              +-------------+  +-----------+

  TeX toolchain: pdfTeX-family engine + biber-backed bibliography processing
  (hard requirement of this package; see REQUIREMENTS C-02)
```

### External actors and systems

| Actor / system | Relationship |
| :--- | :--- |
| Author | Provides manuscript source and selects class options. |
| IARIA | Publishes the authoritative formatting and editorial rules. |
| IEEEtran | Supplies the base class, author-block machinery, and IEEE layout defaults. |
| TeX distribution | Supplies engine, fonts, and third-party packages. |
| Bibliography processor | Resolves the author's bibliography database into the reference list. |
| CTAN | Distributes the packaged archive. |
| arXiv / preprint pipelines | Optional downstream consumer; affects the choice of column-balancing strategy. |

## 2. Repository layout

```text
iaria/
├── src/iaria.cls                     # the class (single source of truth)
├── doc/iaria.tex                     # user documentation source (ltxdoc)
├── static/                           # copied verbatim into the CTAN archive
│   ├── README
│   ├── docstrip.cfg
│   └── iaria-example-ctan.zip        # shipped example bundle
├── patch/msg.txt                     # appended to the generated .ins file
├── dependencies/makedtx-1_2.zip      # build tool, vendored
├── examples/                         # development and acceptance examples
├── tools/                            # local helper scripts
├── Makefile                          # compile / dist / clean pipeline
├── dist/iaria.zip                    # release artifact (generated)
└── build/                            # intermediate artifacts (generated)
```

| Path | Responsibility |
| :--- | :--- |
| `src/iaria.cls` | Class implementation: option handling, base class, formatting overrides, bibliography configuration, optional features. |
| `doc/iaria.tex` | Human documentation in `ltxdoc` form; converted to `.dtx` by the build. |
| `static/` | Files that must appear unchanged in the CTAN archive. |
| `patch/msg.txt` | Post-processing message inserted into the generated installation file. |
| `dependencies/` | Vendored `makedtx`, so the build does not depend on a system installation. |
| `examples/` | Executable specification of supported usage; each directory carries a copy of the class. |
| `Makefile` | Canonical build interface; also invoked from Docker. |
| `_cpn_*.cmd` | Windows convenience wrappers around Docker and the class-copy step. |

## 3. Components

### 3.1 Class component (`src/iaria.cls`)

The class is organized into sequential blocks:

| Block | Responsibility |
| :--- | :--- |
| Option markers | Global counters record which optional features were requested (`subfig`, `subcaption`, `pbalance`, `flushend`, `double-blind`). |
| Option declarations | Declares package-specific options, aliases anonymous options, ignores `onecolumn`, and forwards unknown options to `IEEEtran`. |
| Base class | Loads `IEEEtran`; the required `conference` option is supplied by the author. |
| Fonts and encoding | Times plus UTF-8 input and T1 output encoding. |
| Graphics and links | `graphicx`, `xcolor`, `url`, `orcidlink`, `hyperref` with hidden links and Unicode. |
| Bibliography | `biblatex` with IEEE style, IARIA cite compression, biber backend, name truncation, ISO access dates, redundant-language handling, and a custom `online` driver. |
| IEEE deviations | Title size, keyword label and separator, keyword italics, figure-reference wording, author-block sizing, caption separator patch. |
| Captions and floats | `caption` + `floatrow` configuration for table captions above and figure captions below. |
| Optional features | Conditionally loads `subfig` or `subcaption`, and `pbalance` or `flushend`. |
| Anonymous review | Replaces the author block, suppresses thanks and running headers, strips PDF metadata, and defines `\anonymize`. |
| Final utilities | `extdash` for breakable hyphenated words. |

### 3.2 Documentation component (`doc/iaria.tex`)

Authored as `ltxdoc`, converted into `iaria.dtx` by `makedtx`, and finally typeset to `iaria.pdf`. The `.dtx` is therefore both the documented source and the input to the generated installation file.

### 3.3 Examples component (`examples/`)

| Example | Purpose |
| :--- | :--- |
| `iaria-example-ctan` | Submission-like example shipped to CTAN. |
| `iaria-example-doubleblind` | Demonstrates anonymous review with the `double-blind` option. |
| `iaria-example-imrad` | Fast acceptance check for the common IMRAD structure. |
| `iaria-example-mwe` | Minimal working example. |
| `iaria-example-mwe-sharedaffiliation` | Shared-affiliation author block. |
| `iaria-example-formatting-subfig-babel` | Subfig authoring with language support. |
| `iaria-example-formatting-subfig-nobabel` | Subfig authoring without language support. |
| `iaria-example-formatting-subcaption-babel` | Subcaption authoring with language support. |
| `iaria-example-formatting-subcaption-nobabel` | Subcaption authoring without language support. |

Each example carries its own copy of `iaria.cls`. The canonical class lives in `src/`; examples are synchronized with `src/_cpn_copyIntoExamplesFolder_cls.cmd` (or the equivalent `_cpn_copyIntoExamplesFolder_cls.cmd` wrapper at the project root). Never edit an example copy as the source of truth.

### 3.4 Packaging component

`Makefile`, `static/`, `patch/`, and `dependencies/` together turn source into a CTAN archive. The pipeline is described in section 6.

## 4. Dependency inventory

Dependencies are grouped by role. Versions are intentionally not pinned; the class targets a current TeX Live installation.

| Layer | Package | Role |
| :--- | :--- | :--- |
| Base class | `IEEEtran` | Layout, author block, IEEE defaults, option plumbing. |
| Typography | `times` | Times-like text font required by the IARIA/IEEE look. |
| Encoding | `inputenc` (`utf8`) | UTF-8 source input for the pdfTeX toolchain. |
| Encoding | `fontenc` (`T1`) | T1 output encoding; loaded after font packages. |
| Graphics | `graphicx` | Figure inclusion. |
| Colour | `xcolor` | Colour support. |
| Links | `url` | URL typesetting. |
| Links | `hyperref` | PDF links and metadata; loaded before bibliography-dependent patches. |
| Identity | `orcidlink` | ORCID icons in author metadata. |
| Bibliography | `biblatex` | Citation and reference formatting; `style=ieee`, `citestyle=ieee-comp`, `backend=biber`. |
| Patching | `xpatch` | Patch IEEEtran's keyword separator. |
| Patching | `etoolbox` | Patch the caption separator. |
| Captions | `caption` | Caption look and feel. |
| Floats | `floatrow` | Caption placement (table above, figure below). |
| Optional | `subfig` | Subfigure authoring style A. |
| Optional | `subcaption` | Subfigure authoring style B. |
| Optional | `pbalance` | Column balancing; not compatible with the arXiv automated process. |
| Optional | `flushend` | Column balancing; arXiv-compatible, but conflicts with `lineno`. |
| Hyphenation | `extdash` | Breakable dashes via `\-/`. |

### 4.1 Bibliography configuration

The bibliography block is the main source of IARIA conformance:

- `style=ieee`, `citestyle=ieee-comp`, `backend=biber` are fixed at load time because the cite style cannot be changed reliably afterwards.
- `defernumbers=true`, `hyperref`, `maxnames=5`, `minnames=1`, `maxcitenames=2`, `mincitenames=1` implement the IARIA author-name rules.
- `urldate=iso` with `seconds=true` produces the required access-date form. `iso8601` is deprecated.
- `\let\blx@rerun@biber\relax` works around citation numbers becoming `0` in arXiv builds when `defernumbers=true`.
- `\multicitedelim` is emptied for `ieee-comp`, giving the IARIA `[1][5][7]` shape; the `numeric-comp` variant would need `][` and a range delimiter.
- `\DeclareRedundantLanguages{en}{...}` neutralizes incorrect `en` language fields produced by reference managers.
- A custom `online` driver changes author/title punctuation to the IARIA form.
- `\bibfont` is set to `\small`.

## 5. Interfaces

### 5.1 Class options

| Option | Effect |
| :--- | :--- |
| `conference` | Passed to `IEEEtran`; required by IARIA and by the examples. Suppresses page numbers. |
| `a4paper` | Passed to `IEEEtran`. |
| `subfig` | Loads `subfig` with `caption=false,font=footnotesize`; use `\subfloat`. |
| `subcaption` | Loads `subcaption`; subfigure labels become parenthesised and footnotesize; use `\subfigure`. |
| `pbalance` | Loads `pbalance`; incompatible with the arXiv automated process. |
| `flushend` | Loads `flushend`; arXiv-compatible but conflicts with `lineno` (and packages that load it, such as `mindflow`). |
| `double-blind`, `doubleblind`, `anonymous` | Enable anonymous review. |
| `onecolumn` | Ignored with `\OptionNotUsed`. |
| anything else | Forwarded to `IEEEtran` via `\PassOptionsToClass`. |

`subfig` and `subcaption` are mutually exclusive in practice. The class does not hard-error if both are requested; the author is responsible for choosing one. This is documented in the user guide.

### 5.2 Author-facing commands

| Command | Interface |
| :--- | :--- |
| `\title{...}` | Redefined to apply the IARIA title size and weight. |
| `\author{...}` | IEEEtran author block; use `\IEEEauthorblockN` and `\IEEEauthorblockA` inside. |
| `\IEEEauthorblockN{...}` | Author names; redefined to `\large`. |
| `\IEEEauthorblockA{...}` | Affiliation block; IEEEtran semantics. |
| `\IEEEkeywords{...}` | Keyword block; label and typography adjusted by the class. |
| `\anonymize[replacement]{content}` | In anonymous mode, emits `replacement` (default: "Omitted for double-blind review"); otherwise emits `content`. |
| `\orcidlink{...}` | ORCID icon; provided by `orcidlink`. |
| `\cite`, `\textcite`, `\citeauthor`, ... | Biblatex commands; formatting governed by the bibliography configuration. |
| `\printbibliography[notcategory=...]` | Standard biblatex interface. |

### 5.3 Private interface

The option markers are counters named `iaria@subfigtracker`, `iaria@subcaptiontracker`, `iaria@pbalancetracker`, `iaria@flushendtracker`, and `iaria@doubleblindtracker`. They are internal and may change without notice. The `\ifdoubleblind` conditional is the stable internal predicate for anonymous mode.

## 6. Build and release pipeline

```text
src/iaria.cls ─┐
doc/iaria.tex ─┼─> makedtx ─> build/obj/iaria.dtx
LICENSE ───────┘              build/obj/iaria.ins  (patched with patch/msg.txt)
                                     │
                                     v
                               latexmk (pdf)
                                     │
                                     v
                              build/doc/iaria.pdf

static/* ──> build/dist/iaria/  (README, docstrip.cfg)
                   │
                   ├─ unzip iaria-example-ctan.zip -> template/
                   ├─ add iaria.ins, iaria.dtx, iaria.pdf
                   └─ zip -> dist/iaria.zip
```

### 6.1 Commands

| Command | Result |
| :--- | :--- |
| `make` / `make compile` | Builds `.ins`, `.dtx`, and the documentation PDF. |
| `make dist` | Builds the CTAN archive `dist/iaria.zip`. |
| `make clean` | Removes `build/` and `dist/`. |

### 6.2 Toolchain

- GNU make, a TeX distribution with `latexmk`, Perl, and standard Unix text/file utilities.
- `makedtx` is unpacked from the vendored archive into `build/tools/`.
- The Makefile invokes `texliveonfly --compiler=latexmk --arguments='-shell-escape -pdf'`; a plain `latexmk` line is present but commented out.
- The CTAN build can be reproduced in the `cyberlytics/ctan-prep:latest` Docker image; the `_cpn_docker-run_make-*.cmd` wrappers encode the expected invocation.

### 6.3 CTAN archive layout

```text
iaria.zip
└── iaria/
    ├── README
    ├── COPYING
    ├── docstrip.cfg
    ├── iaria.ins
    ├── iaria.dtx
    ├── iaria.pdf
    └── template/            # extracted iaria-example-ctan.zip
```

The `make dist` recipe copies `static/*`, extracts the bundled example archive, removes the bundle, adds the generated and documented artifacts, normalizes permissions, and zips the result.

## 7. Key decisions

### ADR-001 — Inherit from `IEEEtran` rather than implement a standalone class

**Decision.** Load `IEEEtran` and override the specific IARIA deviations.

**Rationale.** IARIA style is derived from IEEE style. Inheriting gives the author block, column model, and typographic base for free, and keeps the diff small and reviewable. A standalone class would duplicate a large, mature layout engine.

**Consequence.** IEEEtran bugs and option semantics are inherited. The class must patch rather than reimplement. `\OptionNotUsed` and `\PassOptionsToClass` define the compatibility boundary.

### ADR-002 — Hard-code the bibliography stack for foolproof conformance

**Decision.** Load and configure `biblatex` with `backend=biber` inside the class, and pin `style=ieee` / `citestyle=ieee-comp` at load time.

**Rationale.** The IARIA citation style is only fully expressible when the bibliography package is configured at load time. Leaving this to authors caused non-conforming output. The class is deliberately opinionated.

**Consequence.** The package is not engine- or backend-agnostic. That is why `iaria-lite` exists. See REQUIREMENTS C-02. `ieee-comp` is comparatively new; on older TeX Live installations the fallback is `numeric-comp`, at the cost of exact IARIA compression formatting.

### ADR-003 — Forward unknown class options to the base class

**Decision.** Declare only package-specific options; forward everything else to `IEEEtran`.

**Rationale.** The author may need base-class options such as `a4paper`. Hard-coding `conference` would remove legitimate future flexibility.

**Consequence.** The class relies on the author (and the examples) to pass `conference`. `onecolumn` is explicitly neutralized because one-column output is not an IARIA mode.

### ADR-004 — Load optional features through marker counters

**Decision.** Record requested features in global counters, process options, then conditionally require the corresponding packages after the base configuration.

**Rationale.** `subfig` and `subcaption` must be loaded late, and only when requested. The `pbalance`/`flushend` choice is also author-controlled.

**Consequence.** Option handling is split into a declaration phase and a loading phase. Internal counters are not part of the public API.

### ADR-005 — Make column balancing opt-in, with documented trade-offs

**Decision.** Support both `flushend` and `pbalance`, but load neither by default.

**Rationale.** No strategy is universally correct. `flushend` works with automated preprint pipelines but conflicts with `lineno`; `pbalance` is broadly compatible but has no effect in the arXiv automated process and behaves poorly with last-page footnotes.

**Consequence.** Authors must choose. The documentation explains the trade-off instead of pretending there is one correct answer.

### ADR-006 — Patch IEEEtran at the class layer

**Decision.** Use targeted patches (`xpatch`, `etoolbox`) and redefinitions for title, keyword label/separator, figure wording, author-block size, and caption separator.

**Rationale.** The deviations are small and localized. Patching preserves the rest of the IEEE behavior and keeps the class readable.

**Consequence.** Patches are sensitive to upstream IEEEtran changes. Each patch should have a compile-time acceptance check in the examples.

### ADR-007 — Anonymous review is a class option, not a separate class

**Decision.** Add `double-blind` (aliases `doubleblind`, `anonymous`) to the same class.

**Rationale.** The manuscript source should be identical between anonymous and camera-ready submission; only the option changes.

**Consequence.** The author block, thanks, running headers, and PDF metadata are replaced when enabled. `\anonymize` provides inline conditional content. The option and command are documented in `doc/iaria.tex`, and the feature is covered by the 0.11.0 version metadata.

### ADR-008 — Single-source code and documentation through `makedtx`

**Decision.** Keep the class in `src/`, keep prose documentation in `doc/iaria.tex`, and generate `.dtx`/`.ins` at build time.

**Rationale.** The CTAN convention expects documented source. Generating it avoids maintaining two versions of the class.

**Consequence.** The build depends on Perl and the vendored `makedtx`. The `.dtx` and `.ins` in `build/` are derived artifacts and must not be edited by hand.

### ADR-009 — Examples carry a copy of the class

**Decision.** Every example directory contains `iaria.cls`.

**Rationale.** Examples must compile standalone, including when extracted from the CTAN archive, without relying on a system-installed package.

**Consequence.** Class edits must be propagated to every example. The copy script is mandatory, and CI/acceptance must catch drift.

## 8. Cross-package synchronization

The three packages are separate repositories with duplicated (not shared) source. Synchronization is manual and must be assessed for every shared change.

| Concern | `iaria` | `iaria-lite` | `cs-techrep` |
| :--- | :--- | :--- | :--- |
| Base class | `IEEEtran` | `IEEEtran` | `IEEEtran` |
| IARIA layout deviations | Yes | Yes | Partly (shared caption/float patterns) |
| IARIA citation style | Yes | No | No |
| Bibliography backend | Fixed `biblatex`/biber | Author's choice | `biblatex`/biber |
| Caption/float configuration | Yes | Yes | Yes |
| Optional subfigure/balancing | Yes | Yes | Yes |
| Anonymous review | Yes | Yes | Yes |
| Metadata variable layer | No | No | Yes |
| License/citation footer | No | No | Yes |

**Shared-change rule.** A change to option parsing, base-class interaction, caption/float configuration, subfigure handling, or balancing support must be evaluated in all three packages. The architecture and requirements of the siblings must be updated in the same change.

## 9. Known gaps and risks

| Item | Detail | Impact |
| :--- | :--- | :--- |
| `ieee-comp` availability | The preferred cite style requires TeX Live 2025 or newer. | Now documented, including the `numeric-comp` fallback for older installations. Keep the fallback note synchronized with the class default. |
| `pbalance` and arXiv | `pbalance` has no effect in the arXiv automated build. | Authors may see different column balancing between submission and preprint. Documented, not fixable in the class. |
| `flushend` and `lineno` | `flushend` conflicts with line-numbering packages. | Some authors cannot use the recommended strategy. Documented, opt-in. |
| Example drift | Examples hold copies of the class. | A forgotten copy step ships stale examples. The root copy script now works, and the acceptance build is the guard. |

### Resolved in 0.11.0

| Item | Resolution |
| :--- | :--- |
| Version metadata divergence | `src/iaria.cls`, the root `iaria.cls`, every example copy, `static/README`, and `doc/iaria.tex` now report `0.11.0`. |
| Anonymous review undocumented | `doc/iaria.tex` documents the `double-blind` option (aliases `doubleblind` and `anonymous`) and the `\anonymize` command. |
| `\usepackage` inside the class | `etoolbox` is now loaded with `\RequirePackage`. |
| Corrupt root copy script | The root `_cpn_copyIntoExamplesFolder_cls.cmd` now contains the working `src/` script. |
| Stale root class copy | The root `iaria.cls` now matches `src/iaria.cls`. |
| Repository hygiene | The stray `iaria.log` was removed from the repository root. |

## 10. Verification

Minimum acceptance sequence for a class change:

```bash
# 1. Build the package artifacts.
make compile

# 2. Build the CTAN archive.
make dist

# 3. Compile the fast acceptance example.
cd examples/iaria-example-imrad
pdflatex -interaction=nonstopmode -halt-on-error iaria-example-imrad.tex
biber iaria-example-imrad
pdflatex -interaction=nonstopmode -halt-on-error iaria-example-imrad.tex
pdflatex -interaction=nonstopmode -halt-on-error iaria-example-imrad.tex
```

Also compile the formatting variants that exercise changed options, and inspect each `.log` for unresolved references, missing glyphs, and package warnings. The Windows wrappers under `examples/` and the project root provide the same sequence for local use.
