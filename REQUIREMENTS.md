# Requirements — `iaria`

| Field | Value |
| :--- | :--- |
| Document | `REQUIREMENTS.md` |
| Project | `IARIA_template/iaria` |
| Status | Initial baseline |
| Last updated | 2026-12-10 |
| Companion document | [ARCHITECTURE.md](ARCHITECTURE.md) |

> This document describes the **problem space**: what the package must achieve and why.
> It deliberately avoids implementation choices, package dependencies, internal macros, and build mechanics.
> Those belong to [ARCHITECTURE.md](ARCHITECTURE.md).

## 1. Purpose

Authors submitting to IARIA conferences and journals must reproduce a specific set of layout and citation rules that differ in small but decisive ways from the IEEE style they resemble. Applying those rules manually is error-prone, especially for citation formatting, author-name truncation, caption placement, and keyword blocks.

The `iaria` package exists to make the compliant result the default: an author writes a paper with a reusable document class, and the class supplies the IARIA-specific formatting and citation behavior without requiring the author to re-implement the rules in every document.

## 2. Stakeholders

| Stakeholder | Interest |
| :--- | :--- |
| Authors | A single, documented way to produce an IARIA-conforming manuscript. |
| IARIA editors and reviewers | Submissions that match the published formatting and citation rules. |
| Maintainers | A stable, testable, and documented package with predictable release artifacts. |
| CTAN users | An installable package with correct metadata, license, documentation, and examples. |
| Readers and indexers | Correct references, readable metadata, working links, and consistent typography. |

## 3. Scope

### In scope

- A document class for IARIA conference and journal submissions.
- The IARIA citation and reference style, including its differences from IEEE style.
- IARIA-specific deviations from IEEE layout and typography.
- Optional author-facing features for subfigures, column balancing, and anonymous review.
- User documentation, ready-to-edit examples, and a CTAN-ready distribution.

### Out of scope

- Official endorsement by IARIA.
- Editorial quality, scientific content, or language correctness of manuscripts.
- The IARIA Word template and other non-LaTeX authoring paths.
- Toolchains and bibliography workflows other than the ones supported by this package; those users are served by `iaria-lite`.
- Conversion of existing documents into the class.

## 4. Functional requirements

Priority: **M** = must, **S** = should, **C** = could.

### FR-01 — IARIA document class (M)

The package must provide a reusable document class for IARIA manuscripts.

**Acceptance criteria**

- A new document can be created by selecting the class and supplying the publication-mode option used by the reference examples.
- The class produces a two-column PDF suitable for IARIA submission.
- The class reports its own name, version, and release date in the document log.

### FR-02 — IARIA citation and reference style (M)

The package must implement the IARIA citation style, not merely the IEEE style.

**Acceptance criteria**

- Multiple citation keys in one citation command render in the IARIA form, without commas or spaces between adjacent numbers.
- Consecutive citations are compressed in the IARIA form.
- Online references separate author and title with the punctuation required by IARIA, not with the IEEE punctuation.
- Access dates are rendered in the IARIA date form.
- The reference list uses the IARIA-required font size and numbering behavior.
- The exact IARIA citation form is provided by the default bibliography
  configuration. Classic BibTeX is offered as a documented best-effort
  fallback whose deviations are stated to the author.

### FR-03 — Author-name handling (M)

Author names must follow IARIA's truncation rules in both citations and the reference list.

**Acceptance criteria**

- A reference with six or more authors lists only the first author followed by "et al." in the reference list.
- Author citations apply the corresponding first-author-plus-"et al." rule.
- The behavior is consistent for references with fewer authors.

### FR-04 — IARIA deviations from IEEE layout (M)

The class must correct the IEEE defaults wherever IARIA specifies a different result.

**Acceptance criteria**

- Figure references are not abbreviated.
- The paper title uses the IARIA-required size and weight.
- The keyword block is labelled "Keywords" with the IARIA separator and typographic treatment.
- Table captions appear above tables, are centred, use the uppercase table label, and use the IARIA label separator and text style.
- Figure captions appear below figures, are centred, and use the required label separator and text style.
- Subfigure labels use the IARIA-required parenthesised form.
- Text and mathematics use a scalable, Times-compatible typeface with extended glyph coverage and a matching mathematical typeface, so that special characters do not fall back to an unrelated font.

### FR-05 — Subfigure support (S)

Authors must be able to use either of the two common subfigure authoring styles, but not both at once.

**Acceptance criteria**

- Selecting one subfigure style loads the corresponding support and applies the IARIA subfigure formatting.
- Selecting the other style does the same for the other authoring style.
- Selecting both styles is rejected or resolved deterministically without producing a broken document.

### FR-06 — Column balancing on the last page (S)

Authors must be able to request balanced columns at the end of the document.

**Acceptance criteria**

- At least one balancing strategy is available.
- The trade-offs of each strategy (compatibility with automated preprint pipelines, interaction with line-numbering packages, behaviour of footnotes on the last page) are documented for authors.
- The feature is opt-in and does not change documents that do not request it.

### FR-07 — Anonymous review support (S)

The class must be able to produce an anonymised manuscript for double-blind review.

**Acceptance criteria**

- When anonymous mode is selected, the author block contains no identifying information.
- Acknowledgements and running headers that could identify authors are suppressed.
- PDF metadata does not reveal author identity.
- Inline content can be marked so that it is replaced in anonymous mode and preserved otherwise.
- The same source compiles to a non-anonymous manuscript when anonymous mode is not selected.

### FR-08 — Compatibility with existing author workflows (M)

The class must not gratuitously break common IEEE-style authoring patterns.

**Acceptance criteria**

- Standard IEEE author-block commands used by existing IARIA templates continue to work.
- Unsupported layout modes are ignored with a clear diagnostic rather than silently producing a wrong layout.
- Class options intended for the underlying style are forwarded rather than swallowed.

### FR-09 — Examples and templates (M)

The package must ship working examples that demonstrate correct use.

**Acceptance criteria**

- A minimal working example exists.
- A complete, submission-like example exists.
- Examples cover shared affiliations and the optional subfigure and balancing features.
- Examples cover the supported engines and both supported bibliography backends.
- Every shipped example compiles without errors using its documented toolchain.

### FR-10 — User documentation (M)

The package must document installation, class options, examples, and known toolchain caveats.

**Acceptance criteria**

- The documentation explains how to install the package from the distributed archive.
- The documentation lists every supported class option and its effect.
- The documentation explains the balancing trade-offs and the subfigure choice.
- The documentation states which toolchains are supported and which are not.

### FR-11 — CTAN-ready distribution (M)

The project must produce an archive that satisfies CTAN packaging expectations.

**Acceptance criteria**

- The archive contains the class source, generated installation files, documentation, license, and examples.
- The archive installs cleanly with the documented installation procedure.
- The archive does not contain build caches or transient compiler output.

### FR-12 — Engine portability (M)

The class must produce a conforming document under pdfLaTeX, XeLaTeX, and LuaLaTeX.

**Acceptance criteria**

- The same document source compiles with all three engines.
- Text and mathematics use a Times-compatible family under every engine.
- Engine-specific encoding and font setup is handled by the class, not by the author.
- The default bibliography backend works under all three engines.

## 5. Non-functional requirements

### NFR-01 — Publisher conformance (M)

The produced PDF must conform to the published IARIA formatting and editorial rules for all aspects the class controls. Conformance is judged against the current official IARIA guides, not against IEEE documentation.

### NFR-02 — Reproducibility (M)

The same source, compiled with the supported toolchain, must produce materially identical output on repeated runs and across supported TeX Live versions, except where a documented dependency requires a newer release.

### NFR-03 — Usability and foolproofing (M)

A user who follows the shipped example must not need to understand the class internals to obtain a conforming document. Common mistakes—wrong citation command shape, wrong subfigure option, wrong balancing option—should be documented or diagnosed rather than silently producing an unconforming result.

### NFR-04 — Documentation quality (M)

Documentation must be complete enough for an author with IEEE-style experience to adopt the class without reading its source, and precise enough for a maintainer to understand the supported option matrix.

### NFR-05 — Maintainability and consistency (M)

Shared layout behavior must remain consistent with `cs-techrep`. This class is also the layout source for the `iaria-lite` wrapper, so its layout must stay suitable for bibliography-neutral use. Intentional divergence must be documented in the architecture.

### NFR-06 — Backward compatibility (S)

Author-facing commands and class options that are documented must remain stable across minor releases. Removals or semantic changes require a documented migration note.

### NFR-07 — Licensing (M)

The package must be distributable under the LaTeX Project Public License, version 1.3c or later, with consistent license metadata across source, documentation, and distribution.

### NFR-08 — Distribution hygiene (S)

Build artifacts, editor backups, and transient compiler files must not leak into the CTAN archive or the repository history.

### NFR-09 — Output accessibility (S)

The PDF should keep working hyperlinks, meaningful document metadata, and selectable/searchable text.

## 6. Constraints

| ID | Constraint |
| :--- | :--- |
| C-01 | The official IARIA formatting guide and editorial rules are authoritative. Where this package and those documents disagree, the IARIA documents win. |
| C-02 | Exact IARIA citation conformance is promised for the default bibliography configuration. The classic BibTeX mode is a documented best-effort fallback, and its formatting deviations must be stated. Other bibliography workflows are served by `iaria-lite`. |
| C-03 | Only the two-column IARIA layout is supported. One-column output is not a supported mode. |
| C-04 | The package is distributed through CTAN and must follow CTAN's metadata, licensing, and archive conventions. |
| C-05 | The package must be maintained in step with its sibling projects; a change to shared behavior is incomplete until the siblings are assessed. |
| C-06 | Authors remain responsible for reading the IARIA guides; the package reduces mechanical effort but does not certify a submission. |

## 7. Assumptions and open questions

- IARIA conferences and journals share the same base formatting, so one class can serve both.
- Anonymous review is offered as a convenience; not every IARIA venue requires it.
- The supported engines and bibliography stacks are expected to remain available on current TeX Live and on common hosted authoring platforms. The preferred citation style requires TeX Live 2025 or newer; older installations use the documented fallback.
- Version reporting across the class, README, documentation, and example copies is kept consistent.

## 8. Verification approach

| Check | Applies to |
| :--- | :--- |
| Compile every shipped example and confirm zero errors. | FR-01, FR-09, NFR-02 |
| Compile the engine × backend example matrix (pdfLaTeX, XeLaTeX, LuaLaTeX with biber and BibTeX). | FR-09, FR-12, NFR-02 |
| Inspect the log for unresolved references, missing glyphs, and package warnings. | FR-01, FR-04, NFR-02 |
| Inspect the embedded fonts of a reference PDF and confirm the Times-compatible text and math families for every engine. | FR-04, FR-12, NFR-09 |
| Compare a reference document against the IARIA formatting checklist. | FR-02, FR-03, FR-04, NFR-01 |
| Compile the same source in anonymous and normal mode and diff the identifying content. | FR-07 |
| Build the distribution archive and install it into a clean TeX tree. | FR-11, NFR-07, NFR-08 |
| Review documentation against the option matrix in the architecture. | FR-10, NFR-04 |

## 9. Traceability

| Requirement group | Architecture section |
| :--- | :--- |
| FR-01, FR-08 | Class component; class options and pass-through |
| FR-02, FR-03 | Bibliography subsystem |
| FR-04, FR-12 | IEEE-deviation layer; caption and float subsystem; engine-dependent font configuration |
| FR-05, FR-06 | Optional feature loading |
| FR-07 | Anonymous-review subsystem |
| FR-09 | Examples component |
| FR-10 | Documentation component |
| FR-11, NFR-07, NFR-08 | Build and release pipeline; distribution layout |
| NFR-05 | Cross-package synchronization |
