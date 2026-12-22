# TODO

The tasks this repository is built by, in their order. [README.md](README.md) says what the
result is; this file says how to get there. It is written so that it can be worked through
without further questions.

## How to work with this list

- **One task, one pull request.** Tick the task in the same change.
- **In the order given.** A task may rely on everything above it.
- **Everything is in English**: code, comments, commit messages, documentation.
- **A task is done when its "Done when" holds and `npm test` is green.** Say which checks ran.
  What runs without an SAP system proves that the code parses, lints and runs under the
  transpiler - not that a system activates it, and not that a printer prints the label.
- **Where a task leaves a choice open**, take the simplest that meets "Done when" and write the
  decision into `AGENTS.md` under "Decisions".
- **Names are fixed here**, see "Names". Do not invent others.
- **Do not widen the scope.** What README lists under "Not supported" stays out.

## Names

| Object | Name | Contents | Phase |
| --- | --- | --- | --- |
| Facade | `zabapdoc_cl_adoc_label` | `create( )`, the elements, `render( )`, `preview( )`, the types of the model | 1 |
| Render | `zabapdoc_cl_adoc_label_render` | The model in the printer language of phase 1 | 1 |
| Barcodes | `zabapdoc_cl_adoc_label_bcode` | Copy of `zabapdoc_cl_adoc_pdf_barcode` of abap-pdf: the modules of the symbols | 1 |
| Preview | `zabapdoc_cl_adoc_label_svg` | The model as SVG | 2 |
| Image | `zabapdoc_cl_adoc_label_image` | A monochrome bitmap: read, packed into a graphic field | 3 |
| Template | `zabapdoc_cl_adoc_label_tmpl` | A label with named fields, filled with data | 4 |
| Reader | `zabapdoc_cl_adoc_label_read` | The program of a printer back into the model | 6 |
| Language | `zabapdoc_if_adoc_label_lang` | What a printer language implements: the model in, the program out | 7 |
| Other languages | `zabapdoc_cl_adoc_label_<lang>` | One class per further language; `<lang>` has at most 6 characters and is neither a trademark nor the name of a maker - fixed by task 7.1 | 7 |
| Sample | `zabapdoc_cl_adoc_label_demo` | A complete sample label to try the classes with | 8 |
| Context | `zabapdoc_cl_adoc_label_ctx` | Copy of the context class of abap-util/technical-api | 0 |
| Exception | `zabapdoc_cx_adoc_label_error` | Copy of the exception of abap-util/technical-api | 0 |
| System calls | `zabapdoc_cl_adoc_label_sys` | Only if a call is missing in the context class (rule 3) | - |

A class name has at most 30 characters, a table name at most 16. The context copy is
`..._label_ctx`, not `..._label_context`: that had 31 characters under the former prefix,
and the rename to `zabapdoc_cl_adoc_` kept the rest of every name. The prefix can be
swapped as a whole later (`npm run rename` checks that every class still lints after the swap)
- so build with these.

Where the code has to name the language, it says "the printer language" (rule 6).

## Rules that hold for every task

1. `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is generated. Never
   commit to `702`, never commit downported source to `main`.
2. No statement that only one of the two language versions knows. Never `RETURNING` together
   with `EXPORTING` or `CHANGING` in one method.
3. **No SAP API in the classes.** Everything system-specific goes through
   `zabapdoc_cl_adoc_label_ctx`. Look the call up in `API.md` of technical-api first. If it is
   really missing, put it into ONE class, `zabapdoc_cl_adoc_label_sys`, one small method per
   missing call, and list each under "Needed in technical-api" in `AGENTS.md` with the
   signature it should get there.
4. **No install dependency.** abapGit installs this repository alone. What is taken over from a
   sibling is a renamed copy, with its notice in `LICENSES-THIRD-PARTY.txt` in the same change.
5. **The printer language comes from its public programming guide**: the commands and their
   parameters are facts. No text of the guide is copied into code or documentation. Where this
   file names a command, check it against the guide before relying on it.
6. **Trademarks**: no name in code - repository, package, class, method, constant, variable -
   names the language or its maker. README names them once, as a fact, with the note that they
   are trademarks and that the project is not affiliated; `AGENTS.md` names the guide the
   commands come from. Nowhere else.
7. **No external rendering service** is called - not from a workflow, not from a test. A
   renderer runs inside the workflow, at a pinned version.
8. String literals use backticks; `xsdbool( )`; `NEW #( )`.
9. Every public method has ABAP Doc and a unit test. The unit tests compare the exact output.
10. No file, comment or commit names who wrote it or how. Sample data is made up
    (`ACME GmbH`, `Example AG`).

## 0 - The repository

- [x] **0.1 Build setup.** Take the setup of
  [abap-documents/abap-pdf](https://github.com/abap-documents/abap-pdf) as the template: `package.json`
  with its scripts (`lint`, `lint:cloud`, `rename`, `auto_transpile`, `unit`, `test`,
  `downport`), `abaplint.jsonc`, `.github/abaplint/` (ABAP Cloud, 7.02, rename), `node/setup/`,
  `.abapgit.xml`, `.gitignore`.
  *Done when:* `npm ci && npm test` is green with one placeholder class under `src/`.
- [x] **0.2 Workflows.** As abap-pdf has them: the lints for Standard ABAP and ABAP Cloud, the
  rename check, the transpiled unit tests as `main` ships and after the downport, the push of
  the downport to the branch `702`, the lint of `702`. Every action pinned to a commit sha with
  the tag as a comment.
  *Done when:* all workflows that run on a pull request are green. `auto_downport` and
  `ABAP_702` run only after a push to `main` (or to `702`) and cannot be checked on a pull
  request.
- [x] **0.3 The context class.** Take over `zabapdoc_cl_adoc_label_ctx` and
  `zabapdoc_cx_adoc_label_error` as copies from abap-util/technical-api, trimmed to the methods
  the classes here name - with `.github/scripts/vendor-context.mjs`, `.github/abap-util.json`
  and the workflow `sync` as in abap-pdf. The copies are never edited here.
  *Done when:* the script reproduces the copies, and the sync check fails for a change made
  only here.
- [x] **0.4 `LICENSES-THIRD-PARTY.txt`.** The notice and licence of technical-api for the copies.
- [x] **0.5 `AGENTS.md` and `CLAUDE.md`.** `AGENTS.md` is the single source of truth: what the
  repository is, the classes, the rules above, build and validation, the decisions taken.
  `CLAUDE.md` only points to it.

## 1 - The label and its output

- [x] **1.1 The model and the frame.** In `zabapdoc_cl_adoc_label`: `create( width height
  resolution )` returns a label; `width` and `height` in millimetres, `resolution` in dots per
  millimetre, one of 8, 12, 24 - any other raises. The model `ty_s_label` (size, resolution,
  the table of elements `ty_t_element`) and `get( )` to read it. `dots( mm resolution )`
  converts a length, rounded half away from zero. `render( )` returns the frame of a label in
  the printer language: start and end of the format, UTF-8 as the character set, print width
  and label length in dots, the label home at 0,0. One command per line.
  *Done when:* tests compare the frame for all three resolutions and the rounding of `dots( )`.
- [x] **1.2 Text.** `text( x y height text [width] [orientation] )`: one line of text in the
  scalable font `0`, its top left corner at `x`, `y`; height and width of the characters in
  millimetres (the width defaults to the height); orientation normal, rotated by 90 degrees,
  inverted, bottom up. Characters that the printer language reserves are written as
  hexadecimal values; everything else as UTF-8. A height below the minimum the guide gives
  raises.
  *Done when:* tests compare the output of a plain text, a rotated one, one with reserved
  characters and one with umlauts.
- [x] **1.3 Box and line.** `box( x y width height [thickness] [rounding] )`: a frame, or a
  filled box when the thickness reaches half the shorter side; rounding 0 to 8 as the guide
  defines it. `line( x1 y1 x2 y2 [thickness] )`: horizontal and vertical lines as a box of the
  thickness, others as a diagonal line in the box of both points. Every length is at least
  one dot.
  *Done when:* tests compare a frame, a filled box, a rounded box, the four kinds of line.
- [x] **1.4 The barcode copy.** `zabapdoc_cl_adoc_label_bcode`: a renamed copy of
  `zabapdoc_cl_adoc_pdf_barcode` of abap-pdf, trimmed to the modules of the symbols (the
  methods that draw on a PDF page go). Its exception and context are the copies of 0.3. The
  notices of abap-pdf and of the tables it holds go into `LICENSES-THIRD-PARTY.txt` in the same
  change. The copy is changed only where the trimming and the renaming ask for it.
  *Done when:* its tests, taken over with it, are green.
- [x] **1.5 Code 128 and GS1-128.** `barcode( type x y data [height] [module] [orientation] )`,
  `type` one of `cs_barcode`. Code 128 is written with the code sets chosen as the copy chooses
  them (C for runs of digits, B for the rest), so that printed symbol and preview have the same
  number of modules. GS1-128 takes the data in parentheses - `(00)34012345000000001` - adds a
  missing check digit as the copy does, and writes FNC1 behind the start and behind every
  value of a variable length that is not the last. The module width in millimetres becomes
  dots, 1 to 10; anything else raises. No interpretation line - text below a barcode is an
  element of its own; `gs1_text( )` of the facade gives it.
  *Done when:* tests compare the output for digits only, letters only, mixed, an odd run of
  digits, reserved characters, GS1 data with fixed and variable lengths - and for every one of
  them the number of symbol characters equals that of the copy's modules.
- [x] **1.6 EAN-13.** 12 digits, or 13 with a correct check digit (else it raises); the printer
  gets the 12.
  *Done when:* tests compare both inputs and the error.
- [x] **1.7 QR and Data Matrix.** QR: error correction L, M, Q, H (default M), the data in byte
  mode with its length, the module size in dots 1 to 10. Data Matrix: ECC 200, the module size
  in dots, and the number of rows and columns of the symbol the copy computes, so that printer
  and preview agree on the size.
  *Done when:* tests compare the output of both, with reserved characters and umlauts.
- [x] **1.8 The README example.** The example of README runs as a unit test and its output is
  compared.

## 2 - The preview

- [x] **2.1 The frame, box and line.** `zabapdoc_cl_adoc_label_svg=>svg( label )` and
  `preview( )` of the facade: an SVG of the size of the label in millimetres, its coordinates in
  dots of the printer, white background; boxes, rounded boxes and lines as the printer draws
  them.
  *Done when:* tests compare the SVG of the elements of 1.3.
- [x] **2.2 Text.** The text in a similar font of the browser: a condensed sans-serif, bold, at
  the height of the field, its width scaled as the field asks; rotated as the field is. Text is
  escaped for XML.
  *Done when:* tests compare the SVG of the texts of 1.2; README says that widths are an
  approximation.
- [x] **2.3 Barcodes.** The modules of `zabapdoc_cl_adoc_label_bcode`, drawn in the dots of the
  printer: the bars of a linear code at its module width and height, the modules of a matrix
  code as squares; rotated as the field is.
  *Done when:* tests compare the SVG of the barcodes of 1.5 to 1.7.
- [x] **2.4 The preview in a workflow.** `.github/scripts/label-preview.mjs <folder>` writes
  the SVG of every sample of the unit tests (`ltcl_samples=>samples( )` of the facade) into a
  folder. A workflow `label_preview` parses every file as XML and draws each with one renderer
  at a pinned version; any error fails it. The pictures are uploaded as an artifact of the
  run. Every run also gives it a broken file and fails unless that one is rejected.
  *Done when:* the workflow is green, and a broken file made it red once.

## 3 - More of a label

- [x] **3.1 Images.** `image( x y rows )`: a monochrome bitmap, its rows from the top, `1` a
  black dot, one character per dot of the printer - sent as a graphic field in ASCII
  hexadecimal; the preview draws its dots. `zabapdoc_cl_adoc_label_image` packs the rows.
- [x] **3.2 A bitmap file.** `zabapdoc_cl_adoc_label_image=>from_bmp( )` reads a BMP of 1 bit
  per pixel into the rows of 3.1. Other formats and colour images stay out (README).
- [x] **3.3 Compression.** The graphic field in the compressed ASCII form the guide describes;
  the output is shorter and prints the same dots (a test decompresses it).
- [x] **3.4 More fonts.** The bitmap fonts built into the printer, each with its size; the
  preview maps each to a font of the browser.
- [x] **3.5 Text blocks.** A text in a block of a width and a number of lines, aligned left,
  right, centred or justified; the preview wraps it with its approximated widths.
- [x] **3.6 White on black.** Reverse printing of a field, and white boxes and lines.
- [x] **3.7 Ellipse and circle.**
- [x] **3.8 Copies.** The number of copies of a label.
- [x] **3.9 Interpretation line.** The text of a barcode printed by the printer below or above
  it, and drawn by the preview.

## 4 - Templates

- [x] **4.1 Named fields.** `zabapdoc_cl_adoc_label_tmpl`: a label whose texts and barcode
  data hold placeholders `{name}`; `fill( )` takes the values as name / value pairs or as a
  structure and returns the filled label. A placeholder without a value raises; `{{` and `}}`
  are the braces themselves.
- [x] **4.2** `render( )` and `preview( )` of a filled template are those of a label built by
  hand with the same values - a test builds both.

## 5 - Several labels in one output

- [ ] **5.1** `render_all( template data )`: one label per row of a table of data, all in one
  output for one print job.
- [ ] **5.2** `preview_all( )`: one SVG per row.

## 6 - Reading a label back

- [ ] **6.1 `zabapdoc_cl_adoc_label_read=>read( program )`** returns the model of a label from
  the program of the printer: every command `render( )` writes. A command it does not know is
  skipped and listed by `skipped( )`.
- [ ] **6.2 Round trip.** Built, rendered, read, rendered again: the same output - for every
  sample of the unit tests.
- [ ] **6.3 Preview of a program from elsewhere.** A program written by another tool is read
  and previewed; what was skipped is listed.

## 7 - Other printer languages

- [ ] **7.1 The choice.** Decide which further languages, from their public guides; fix their
  class names (see "Names") and write them into this file and `AGENTS.md`.
- [ ] **7.2 The interface.** `zabapdoc_if_adoc_label_lang`; `zabapdoc_cl_adoc_label_render`
  implements it, `render( )` of the facade takes the language.
- [ ] **7.3** One task per language: the elements of phase 1 in that language, tests comparing
  the exact output.

## 8 - Documentation

- [x] **8.1 README.** Replace the plan by the documentation of what exists: building a label,
  rendering, the preview and what it approximates, what is not supported.
- [x] **8.2 A sample label.** `zabapdoc_cl_adoc_label_demo=>label( )` returns a complete label
  to try the classes with.

- [x] Export simple mobile text labels for 8-dot/mm printers.
