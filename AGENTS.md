# AGENTS.md

Single source of truth for whoever changes this repository: labels for label printers in plain
ABAP - built in millimetres from text, barcodes, boxes, lines and images, rendered in the
language of the printer and previewed as SVG, without an add-on, a cloud service or
middleware. [README.md](README.md) says what the result is, [TODO.md](TODO.md) lists the tasks
it is built by, in their order. Everything is in English: code, comments, commit messages,
documentation.

## The classes

| Object | Name | Contents |
| --- | --- | --- |
| Facade | `zabapdoc_cl_adoc_label` | `create( )`, the elements, `render( )`, `preview( )`, the types of the model |
| Render | `zabapdoc_cl_adoc_label_render` | The model in the printer language |
| Barcodes | `zabapdoc_cl_adoc_label_bcode` | Copy of the barcode class of abap-pdf: the modules of the symbols |
| Preview | `zabapdoc_cl_adoc_label_svg` | The model as SVG |
| Image | `zabapdoc_cl_adoc_label_image` | A monochrome bitmap: checked, packed into a graphic field |
| Template | `zabapdoc_cl_adoc_label_tmpl` | A label with named fields, filled with data |
| Sample | `zabapdoc_cl_adoc_label_demo` | A complete sample label to try the classes with |
| Context | `zabapdoc_cl_adoc_label_ctx` | Copy of the context class of abap-util/technical-api |
| Exception | `zabapdoc_cx_adoc_label_error` | Copy of the exception of abap-util/technical-api |

The classes of the later phases (image, template, reader, further languages, sample) are named
in TODO.md. The names are fixed there; do not invent others. A class name has at most 30
characters, a table name at most 16. The prefix can be swapped as a whole (`npm run rename`
checks that every class still lints after the swap `zabapdoc_<type>_adoc_` ->
`znamespace_<type>_`).

## The printer language

The first printer language is the one README names. **No name in code - repository, package,
class, method, constant, variable - names the language or its maker**: the code says "the
printer language". README names both once, as a fact, with the note that they are trademarks
of their owner and that this project is not affiliated with it.

The commands and their parameters are facts and are taken from the public programming guide
of the language (the manufacturer's programming guide, volume one, and its online edition at
docs.zebra.com). **No text of the guide is copied** into code or documentation; comments
describe a command in this repository's own words. Every command the classes write is listed
under "Where the commands come from" with the part of the guide it was checked against.

## What it needs: the context class

The classes reach the system only through a context class and raise one exception - both are
technical-api's, and this repository carries copies:

| Here | Master in technical-api |
| --- | --- |
| `zabapdoc_cl_adoc_label_ctx` - trimmed to what the classes here name | `zabaputil_cl_util_util_context` |
| `zabapdoc_cx_adoc_label_error` | `zabaputil_cx_util_util_error` |

- **The copies are never edited here.** A fix or a method the classes need is made in
  technical-api (with its test there) and taken over with
  `npx adoc-vendor-context <technical-api checkout>`: it keeps the members the
  classes here and their tests name (`zabapdoc_cl_adoc_label_ctx=>name`), the
  `class_constructor` and everything those name in turn, under the names of this repository.
  Then move `commit` in `.github/abap-util.json` to the technical-api commit they were taken
  from.
- Before writing a system call, look it up in technical-api's `API.md` (UTF-8, XML escaping,
  numbers, GS1 are there). Run the script again whenever a class here names a new member of
  the context class - the copy holds only what is named.
- The workflow `sync` checks the copies against that commit with technical-api's
  `sync-check` (a change made only here fails) and reports what its `main` has more.
- Nothing else is a dependency: abapGit installs this repository alone.

### Needed in technical-api

What the classes here need and the context class lacks. Until it is added there (with its
test) and taken over, it lives in ONE class of this repository, `zabapdoc_cl_adoc_label_sys`,
one small method per missing call - no system call anywhere else. Each entry names the
signature it should get in technical-api.

- (none yet)

## The barcode copy

`zabapdoc_cl_adoc_label_bcode` is a renamed copy of `zabapdoc_cl_adoc_pdf_barcode` of
[abap-pdf](https://github.com/abap-documents/abap-pdf), taken at commit `41e59886`, with its unit
tests. `modules( type val )` returns the matrix of a symbol independent of PDF: one row for
Code 128 and EAN-13, the rows of a QR code or a Data Matrix; `1` is a dark module.

- **Trimmed**: `draw( )` and `draw_symbol( )` (and their two tests) went - they draw on a PDF
  page. The messages begin with `Barcode:` instead of `PDF:`. Nothing else was changed; a fix
  is made in abap-pdf and taken over again, with the commit moved here.
- Its exception and context are the copies of this repository
  (`zabapdoc_cx_adoc_label_error`, `zabapdoc_cl_adoc_label_ctx`) - the same masters of
  technical-api.
- The tables it holds (the Code 128 patterns, the QR block structure) come from python-barcode
  and segno; their notices are in `LICENSES-THIRD-PARTY.txt`.

## The work of others

`LICENSES-THIRD-PARTY.txt` lists what of the work of others is **in** this repository, with
its notice and its licence. **Whoever takes something over adds it there in the same change.**
What the output is only checked with in a workflow (the SVG renderer, the XML parser) is no
part of the repository and is not listed there.

- **Copies from siblings** (technical-api, abap-pdf) are renamed copies, never install
  dependencies.
- **The programming guide** of the printer language: facts only, no text (see above).
- **No external rendering service** is called - not from a workflow, not from a test.

## Build & Validation

```bash
npm ci
npm run lint                  # Standard ABAP (v750)
npm run lint:cloud            # ABAP Cloud
npm run rename                # the prefix swap: zabapdoc_<type>_adoc_ -> znamespace_<type>_, 0 issues
npm run auto_transpile        # ABAP -> JS
npm run unit                  # the unit tests in Node.js
npm test                      # all of the above
npm run downport              # rewrites src/ to 7.02 syntax - never commit the result
```

`npm run downport` rewrites `src/` in place: run it on a copy, or restore `src/` with git
afterwards.

CI on every pull request and push to `main`: the lints for Standard ABAP and ABAP Cloud
(`ABAP_STANDARD`, `ABAP_CLOUD`), the rename check (`test_rename`), the transpiled unit tests
twice (`test_unit`: as `main` ships and after the downport, linted at v702) and `sync`.
`auto_downport` pushes the downport to the branch `702` on every push to `main`, `ABAP_702`
lints it. Every action is pinned to a commit sha with the tag as a comment.

**The samples.** `ltcl_samples=>samples( )`, a local test class of `zabapdoc_cl_adoc_label`,
holds the sample labels: the example of README, texts, graphics, the five barcodes, barcodes
turned, a small label at 24 dots per millimetre. The unit tests check every one; a new sample
is added there, and nowhere else. `node .github/scripts/label-preview.mjs <folder>` (after
`npm run auto_transpile`) writes each as `<name>.svg` (the preview) and `<name>.txt` (the
program for the printer), with `samples.json`.

**The preview in a workflow.** `label_preview` (pull request and push to `main`) writes the
samples and hands the folder to `.github/preview/svg-check.mjs`: every SVG is parsed by saxes
6.0.0 (a strict XML parser) and drawn by resvg (`@resvg/resvg-js` 2.6.2) into a PNG of one
pixel per dot of the printer. Both are pinned with their integrity in
`.github/preview/package-lock.json` - a tool of the workflow, not a dependency of the classes -
and run inside the workflow; no rendering service is called. Any error fails the run. Every
run first gives the check a broken SVG of its own and fails unless it is rejected. The files
and the pictures are the artifact `label-preview`. To move a tool: change its version in
`.github/preview/package.json`, run `npm install --package-lock-only` there, and say so in the
change.

What runs without an SAP system proves that the code parses, lints and runs under the
transpiler - not that a system activates it, and not that a printer prints the label as the
preview shows it. Say which checks ran; never claim a system test or a printed label.

## Rules

1. **Releases**: `main` is Standard ABAP from 7.50 on and ABAP Cloud; the branch `702` is
   generated - never commit to it, never commit downported source to `main`.
2. **No statement that only one of the two language versions knows. Never `RETURNING`
   together with `EXPORTING` or `CHANGING`** in one method (`mix_returning`): it does not
   compile before 7.40.
3. **No SAP API in the classes** - everything system-specific goes through
   `zabapdoc_cl_adoc_label_ctx`; a method it lacks goes into `zabapdoc_cl_adoc_label_sys`
   and under "Needed in technical-api".
4. **No install dependency** - abapGit installs this repository alone; what is taken over is a
   renamed copy with its notice in `LICENSES-THIRD-PARTY.txt` in the same change.
5. **The printer language comes from its public guide** - facts, no text; see "The printer
   language".
6. **Trademarks** - no name in code names the language or its maker.
7. **No external rendering service.**
8. String literals use backticks; `xsdbool( )`; `NEW #( )`.
9. Every public method has ABAP Doc and a unit test; the tests compare the exact output.
10. **One task, one change**, in the order of TODO.md, the task ticked in the same change.
    Where a task leaves a choice open, take the simplest that meets its "Done when" and write
    the decision under "Decisions".
11. Do not widen the scope: what README lists under "Not supported" stays out.
12. No file, comment or commit names who wrote it or how; sample data is made up
    (`ACME GmbH`, `Example AG`).

## Decisions

Choices TODO.md left open, and what was taken.

- **The name of the context copy (0.3)**: `zabapdoc_cl_adoc_label_ctx`. The name the plan
  first had, `..._label_context`, had 31 characters under the former prefix (one character
  longer than `zabapdoc_cl_adoc_`) - one more than a class name may have. The new prefix is one character shorter; the name
  stays `_ctx`, as the prefix swap changes nothing behind the prefix.
- **The model (1.1)**: one structure `ty_s_label` with a table of elements `ty_s_element`;
  one element type for every kind, with the fields its kind uses (a box has no text, a text no
  rounding). Lengths are `ty_mm`, packed with 2 decimals - a hundredth of a millimetre is finer
  than a dot of any printer. `dots( )` multiplies and assigns to an integer, which rounds half
  away from zero; with 2 decimals and 8, 12 or 24 dots per millimetre a half dot never occurs.
  The facade is `CREATE PRIVATE`: a label is made by `create( )`. The output ends every
  command group with a line feed (`\n`); the printer ignores line feeds between commands.
- **Text (1.2)**: the characters the printer language reserves - `^` and `~`, which start a
  command, and `\`, chosen as the hexadecimal indicator - are written as `\5E`, `\7E`, `\5C`
  behind `^FH\`; a field without them gets no `^FH`. `\` rather than the default `_`, so that
  an underscore - frequent in data - stays as it is. Every other character is written as it
  is, in UTF-8 (`^CI28`). The width of the characters defaults to their height and is always
  written. The facade checks what it can when an element is added - the position (not left of
  or above the label), the orientation, the 10 dots of the scalable font - so that `render( )`
  never raises for a label the facade built.
- **Box and line (1.3)**: a box without a thickness gets one dot; width and height are raised
  to the thickness, as the guide asks. No parameter "filled": a thickness of half the shorter
  side fills the box, as on the printer. Lines are computed in dots: both points are converted,
  then a horizontal line (the same row of dots) is a box as high as the line is thick, lying
  below the points; a vertical one a box as wide, right of them; any other a diagonal line in
  the box of both points, its width and height raised to 3 dots. Right-leaning when one point
  is right of and above the other.
- **Code 128 and GS1-128 (1.5)**: mode N with the code sets given in the data - not the
  automatic mode of the printer, whose choice may differ from the copy's and give a symbol of
  another width than the preview. `zabapdoc_cl_adoc_label_render=>code128_data( )` makes the
  copy's choice (C for four digits at the start or behind FNC1, for a run of six, for four
  at the end; an odd run starts after its first digit) and a test checks for every case that
  it has as many symbol characters as the copy's modules. The GS1 parsing (the pairs, the
  element string through `barcode_gs1_build( )` of the context with the check digit) is
  written again in the render class: the copy keeps it private, and the copy is not changed.
  No interpretation line, no UCC check digit of the printer (`N,N,N,N`): the text below a
  barcode is an element of its own, `gs1_text( )` gives it. Data in parentheses with the
  type CODE128 raises - the copy would read it as GS1 data. Defaults: a module of 0.25 mm
  (2, 3, 6 dots), bars of 10 mm. The facade checks the data with the copy when the barcode
  is added, so that `render( )` does not raise.
- **EAN-13 (1.6)**: the data is condensed and checked by the copy's `ean13( )` (12 digits,
  or 13 with the right check digit); the model keeps what was given, the printer gets the
  first 12 and computes the check digit. No interpretation line, as for Code 128.
- **QR and Data Matrix (1.7)**: the printer is told what the copy computes, so that the
  printed symbol has the size of the preview. QR: byte mode with manual input, as the copy
  encodes (byte mode, UTF-8) - automatic input could choose a numeric or alphanumeric mode and
  a smaller version; the length is the number of bytes of UTF-8 (open question in README: to
  be checked on a printer). Upright only - the guide fixes the field position of `^BQ`; another
  orientation raises. Data Matrix: ECC 200, rows and columns forced to the copy's square size;
  the escape character is given as `_` and an underscore of the data is doubled. Characters
  above U+007F: the copy encodes them as Latin-1 with an upper shift, the printer gets them
  in UTF-8 (`^CI28`) - whether it encodes the same is open (to be checked on a printer). The
  module of a matrix code defaults to 0.5 mm; 1 to 10 dots for QR (the magnification of the
  guide), 1 dot at least for Data Matrix.
- **The preview (2.1)**: `zabapdoc_cl_adoc_label_svg=>svg( label )`, and `preview( )` of the
  facade. The SVG has the size of the label in millimetres (`width="100mm"`) and a `viewBox`
  in dots of the printer, so that every element is drawn from the same integer dots as the
  program for the printer - computed again from the model with the same rules, not parsed
  from the program. A white rectangle as background, everything else black. One element per
  line. A box is a `rect` with a stroke along the middle of its thickness (inside the box, as
  the printer draws the frame), or filled when the thickness reaches half the shorter side;
  its radius is rounding / 8 times half the shorter side, the stroke's half a thickness less.
  Horizontal and vertical lines are filled `rect`s, diagonals a `path` of a band as wide as the
  thickness from corner to corner. Numbers without trailing zeros.
- **Text in the preview (2.2)**: a `text` in a condensed sans-serif of the browser, bold
  (`Arial Narrow, Liberation Sans Narrow, DejaVu Sans Condensed, sans-serif`), at the height of
  the field in dots, its baseline at 0.8 of the height below the top of the field. Characters
  whose width differs from their height are scaled by width / height. The field is turned
  about its top left corner (`translate` and `rotate`); inverted and bottom up, the text is
  anchored at its end, so that it lies in the field without knowing its width - no width of
  the printer's font is approximated. The text is escaped with `c_escape_xml( )` of the
  context, `xml:space="preserve"` keeps its blanks. README says that the widths are an
  approximation.
- **Barcodes in the preview (2.3)**: the modules of the copy - `code128( )` (GS1 data too),
  `ean13( )`, `qr( )` with the error correction of the element, `datamatrix( )` - drawn in the
  dots of the printer: one `path` per symbol, a rectangle per run of dark modules in a row; the
  bars of a linear code as high as the field, the modules of a matrix code square. The field
  is turned about its top left corner with its width and height known (`turn( )`). No quiet
  zone is drawn. A QR code lies 10 dots below the field origin and a text above the bars
  leaves them there: both as zebrash and BinaryKits.Zpl draw the program. A test decoded every path
  back into the copy's modules once; the unit tests compare the exact SVG.
- **The preview in a workflow (2.4)**: the renderer is resvg through its npm package - a pinned
  version with an integrity hash in a lockfile, no download of a binary from a release page;
  the parser saxes, strict about well-formedness, and the root has to be an `svg` element of
  the SVG namespace. A PNG has one pixel per dot (the width of the `viewBox`), so the picture
  shows the dots the printer has. The default module of a QR code is capped at 10 dots - 0.5
  mm are 12 at 24 dots per millimetre, more than the printer's magnification allows; the
  sample at 24 dots per millimetre showed it. Out of band, once: every barcode of the drawn
  samples (`readme`, `barcodes`, `rotated`, `small-24`) was read back with zxing-cpp and gave
  its data.
- **Images (3.1)**: `image( x y rows )` takes the bitmap as rows of `0` and `1`, one character
  per dot of the printer - no scaling, so that what the caller gives is what the printer
  prints. `zabapdoc_cl_adoc_label_image` checks the rows (at least one, of one length, 0 and
  1 only) and packs them: eight dots to a byte, the first dot in the highest bit, a row filled
  with white to whole bytes. The model keeps the rows (`t_row` of the element). The preview
  draws a rectangle per run of black dots in a row.
- **A bitmap file (3.2)**: `zabapdoc_cl_adoc_label_image=>from_bmp( )` reads the BMP format
  of Windows as far as a monochrome image needs it: the file header, an information header of
  40 bytes or more, 1 bit per pixel, no compression, rows bottom up or (a negative height) top
  down, each stored in whole groups of four bytes. Black is the darker of the two colours of
  the palette (the lower sum of red, green and blue), whichever index it has. Any other depth
  or a compression raises; converting a colour image stays out of scope. Pure byte arithmetic
  on the `xstring` - no system call.
- **Compression (3.3)**: the graphic field is always written compressed - never longer than
  the plain hexadecimal. A row equal to the one before is `:`; a run of 0 or F to the end of a
  row is `,` or `!`; any other run of three digits or more is its count and the digit (two
  digits stay as they are - no shorter with a count); counts above 400 repeat `z`. The scheme
  is described for `~DG`; that `^GF` takes all of it (not only the comma its own description
  names) is common practice and listed as an open question in README. A unit test writes the
  compressed form out again, as the printer reads it, and compares it with the plain
  hexadecimal.
- **Fonts (3.4)**: `text( ... font )`, one of `cs_font`; the scalable font `0` stays the
  default. A bitmap font prints whole multiples of its matrix, so the size asked for in
  millimetres is turned into the nearest multiple (1 to 10, rounded half up) by
  `font_dots( )` of the facade - render and preview both take the size from there. A width
  not given is the same multiple as the height (not the height, which would widen the
  characters). The 10-dot minimum holds for the scalable font only. The preview draws a
  bitmap font in a monospaced font of the browser, normal weight, its characters taken as 0.6
  of their height wide and scaled to the way from one character to the next: the width of the
  matrix and the gap behind it (`advance` of `font_dots( )`; the guide lists the gap of each
  font apart from its matrix).
- **Text blocks (3.5)**: `text_block( )` is a text with four more fields in the model
  (`block_width`, `max_lines`, `align`, `spacing`; `max_lines` 0 means no block - the name
  `lines` would hide the built-in function in the method). In the field data of a block the
  backslash has a meaning of its own, so a backslash of the text is written as `\\` and a line
  feed as `\&` - both as the hexadecimal value `\5C` of the indicator, because `^FH` is
  applied before the block reads its escapes (as the guide says of `^BX`; for `^FB` an open
  question). No hanging indent. The preview wraps the words greedily into lines of as many
  characters as the block width holds - a character of the scalable font taken as 0.55 of
  its width, of a bitmap font as wide as its matrix and the gap -, cuts a word longer than a line, draws
  lines beyond the last over the last one, centres or right-aligns with `text-anchor`, and
  stretches the lines of a justified block (all but the last of a paragraph) with
  `textLength`. One `text` element with a `tspan` per line.
- **White on black (3.6)**: `reverse` on `text( )`, `text_block( )` and `barcode( )` writes
  `^FR` behind the field origin of the field - in one place, the loop of `render( )`. `color`
  on `box( )` and `line( )` (`cs_color`, black by default) is the colour parameter of the
  graphic commands. The preview draws a white element in white and a reversed field white
  with `mix-blend-mode:difference` - the difference of white and what lies below is the
  reverse of it, as the printer does; the background is white, so the reversed field is black
  where nothing lies below.
- **Ellipse and circle (3.7)**: one method `ellipse( )`; a width equal to the height (in dots)
  is written as the graphic circle, any other as the graphic ellipse. The thickness is two
  dots at least (the least the guide accepts), the size 3 to 4095 dots (else it raises). The
  preview draws the ring inside the box like the frame of a box - a stroke along the middle
  of the thickness -, or a filled ellipse when the thickness reaches half the shorter side.
- **Copies (3.8)**: `copies( n )` of the facade, `copies` of the model; `^PQn` before the
  end of the format, only when n is more than one (one is the default of the printer). The
  preview shows one label.
- **Interpretation line (3.9)**: `readable` of `barcode( )` - `cs_readable` none, below,
  above - for the linear codes only (a matrix code raises). The font of the line is written
  before the barcode: the scalable font at `readable_height` (2.5 mm, 10 dots at least), so
  that printer and preview agree on its size instead of relying on the printer's default font.
  The preview centres the text below or above the bars with a gap of two dots, the bars at the
  field origin - an approximation of where the printer puts it -,
  in one `g` with the bars. The text drawn is the data, GS1 data in parentheses with its check
  digits (`gs1_text( )`), the 13 digits of an EAN-13. For GS1-128 the printer has no line with
  the parentheses in mode N, so `gs1_128( )` of the render class writes the text as a field of
  its own: a block of one line (`^FB`), centred along the bars, where the preview has it, wider
  than the bars where the text may be. With no room above the bars (a position below 0) the line
  of the printer stays.
- **Limits**: a position, a length or a height of characters of more than 32000 dots and a text
  block wider than 9999 raise when the element is added - `render( )` and `preview( )` do not
  raise, and far beyond the dots are more than an integer holds.
- **Characters of GS1 data**: the parser of the context takes any character; `check_barcode_data( )`
  refuses those outside the character set of the element strings (set 82), `#` allowed in (8010).
- **Templates (4.1)**: a template is a label of the facade made by `template( )` instead of
  `create( )` - the same methods build it, and the model is the same. In a template the data
  of a barcode is not checked when it is added (it holds placeholders; the type is), and
  `render( )` and `preview( )` raise. `zabapdoc_cl_adoc_label_tmpl=>fill( template t_value )`
  builds a new label element by element through the facade with the placeholders of texts
  and barcode data filled - so a filled template is checked exactly as a label built by hand.
  `fill( )` takes name / value pairs; a second method `fill_structure( )` takes a flat
  structure (its components by `rtti_get_t_attri_by_any( )` of the context, a value as a
  string template writes it) - two methods rather than one of a generic type, which would
  have to guess between a table of pairs and a structure. Names are compared in upper case;
  `{{` and `}}` are the braces; a placeholder without a value, an unclosed `{` and a lone `}`
  raise. `names( )` lists the placeholders. Images have no placeholders.
- **A filled template is a label (4.2)**: a unit test fills a template of every kind of
  element (texts, a block in reverse, a bitmap font, box, line, ellipse, image, GS1-128 with
  its text, QR, Data Matrix turned, copies) and compares program, preview and model with
  those of the same label built by hand. The sample `template` is a filled pallet label.
- **README (8.1)**: the plan is replaced by the documentation of what exists - installation,
  the label and its methods, barcodes, fonts, images, templates, what the preview
  approximates, the classes, what is checked, what is not supported, what is still to come,
  the questions only a printer can answer. Both examples of README run as unit tests
  (`readme_example` of the facade and of the template class).
- **The sample label (8.2)**: `zabapdoc_cl_adoc_label_demo=>label( )` is a shipping label
  of 100 x 150 mm at 8 dots per millimetre with every kind of element; its logo, a bitmap built
  in the class, is `logo( )`. It is also the sample `demo` of `ltcl_samples`, so the workflow
  `label_preview` draws it.
- **Control characters of a matrix code**: `U+0001` to `U+001F` in the data of a QR code or a
  Data Matrix are written as hexadecimal values behind `^FH\` - the printer skips line feeds in
  field data and knows some control characters as short forms of its commands. In the length of
  a QR code each counts as one byte. A linear code refuses them; in the program and the preview of a
  text a line break or a tab is a blank (only a block has lines; the model keeps the text), and
  `text_block( )` takes CR LF and CR as one line feed.
- **Data of a barcode**: GS1 data is read back with `barcode_gs1_parse( )` when it is added, so a
  wrong check digit, length or date raises. A QR code or a Data Matrix without data is left
  out of the program and the preview, as abap-pdf leaves it out. A field past the right or the
  bottom edge is not refused: the preview shows it cut off.
- **Mobile text**: `mobile_text( )` writes upright one-line texts in the language of mobile
  printers, in the font of the device at size 0, at 8 dots per millimetre only; everything else
  raises. The size and the font of a text are not used.
- **The lint**: `abaplint.jsonc` has every rule on but those listed there with their reason.
  The copies are excluded from the rules they do not meet, as they are not edited here.
- **Placeholder of task 0.1**: the facade itself, with a constant `product` (a constant called
  `name` does not transpile - it clashes with the `name` of a JavaScript class).

## Where the commands come from

Each command the classes write, and where in the programming guide it was checked.

- **The frame** (1.1): `^XA` and `^XZ` (start and end of a format), `^CI28` (UTF-8 - the
  online edition of the guide; the printed volume one of 2005 predates it), `^PW` (print width
  in dots), `^LL` (label length in dots, before the first field), `^LH0,0` (label home).
- **Text** (1.2): `^FO` (field origin, the top left corner, in dots), `^A0o,h,w` (font `0`,
  orientation N R I B, character height and width in dots, 10 to 32000 for the scalable font),
  `^FH` (field hexadecimal indicator, given as `\`), `^FD` ... `^FS` (field data, field
  separator).
- **Box and line** (1.3): `^GBw,h,t,c,r` (graphic box: width and height from the thickness
  on, thickness from 1 dot, colour B, rounding 0 to 8 - the guide gives the radius as
  rounding / 8 times half the shorter side), `^GDw,h,t,c,o` (graphic diagonal line: width and
  height from 3 dots, orientation R right-leaning `/` or L left-leaning `\`).
- **Code 128 and GS1-128** (1.5): `^BYw` (bar code field default: the module width in dots,
  1 to 10), `^BCo,h,f,g,e,m` (Code 128: orientation, height in dots, interpretation line,
  line above, UCC check digit, mode - written `N,N,N,N`), and the invocation codes of the
  table of Code 128 in the guide: `>;` start in C, `>:` start in B, `>5` change to C, `>6`
  change to B (in C), `>8` FNC1, `>0` the character `>` (`><` is `^`). The guide's own example of an SSCC
  in mode N begins `>;>8`.
- **EAN-13** (1.6): `^BEo,h,f,g` (orientation, height in dots, interpretation line, line
  above); the field data is the 12 digits - the guide says the printer pads or truncates to
  12 and computes the check digit itself.
- **QR and Data Matrix** (1.7): `^BQa,b,c` (QR: field position fixed normal, model 2,
  magnification 1 to 10 - the module in dots) with the field data `<ecc>M,B<nnnn><data>`
  (error correction H Q M L, manual input, byte mode with the number of data characters in
  four digits); `^BXo,h,s,c,r,f,g` (Data Matrix: orientation, the module in dots, quality
  200, columns and rows - even for ECC 200 -, format not used with 200, the escape character;
  in quality 200 the escape character written twice is the character itself).
- **Images** (3.1): `^GFa,b,c,d,data` (graphic field: `A` for ASCII hexadecimal, the byte
  count - for the ASCII form the same as the next -, the graphic field count, the bytes per
  row, then two hexadecimal digits per byte).
- **Compression** (3.3): the alternative data compression scheme of the guide (chapter on
  advanced techniques, written for `~DG` and `~DB`): G to Y the counts 1 to 19, g to z the
  counts 20 to 400 in steps of 20, several added up (`vMB` are 327 digits B); `,` fills a
  row with 0, `!` with 1 (F), `:` repeats the row before. The description of `^GF` itself
  names the comma for its ASCII data.
- **Fonts** (3.4): `^Afo,h,w` with the bitmap fonts A to H; their character matrices per
  resolution from the table "Font Matrices" of the guide (8 dots per millimetre: A 9 x 5,
  B 11 x 7, C and D 18 x 10, E 28 x 15, F 26 x 13, G 60 x 40, H 21 x 13; 12 and 24: E 42 x
  20, H 34 x 22, the rest the same); a bitmap font is magnified by whole multiples (the
  guide: 2 to 10 times the standard size, and 1 the size itself).
- **Text blocks** (3.5): `^FBa,b,c,d,e` (field block: the width of the lines in dots, the
  number of lines at most - text beyond it is printed over the last line -, dots added or
  taken away between the lines, the justification L C R J - with J the last line left -, the
  hanging indent); in the field data of a block `\&` is a line break and `\\` a backslash.
- **White on black** (3.6): `^FR` (field reverse print: the field in the reverse of its
  background, for one field only) and the colour W (white) of `^GB` and `^GD`.
- **Ellipse and circle** (3.7): `^GEw,h,t,c` (graphic ellipse: width and height 3 to 4095
  dots, thickness 2 to 4095, colour) and `^GCd,t,c` (graphic circle: diameter 3 to 4095,
  thickness extending inward from the outline, colour).
- **Copies** (3.8): `^PQq` (print quantity: the total number of labels, 1 to 99,999,999; the
  pause, replicate and override parameters left at their defaults).
- **Interpretation line** (3.9): the parameters f (print interpretation line) and g (above the
  code) of `^BC` and `^BE`; the guide: the line can be printed in any font by placing the font
  command before the bar code command.
- **Mobile text**: `! <offset> 200 200 <height> <quantity>` (start of the session: offset,
  horizontal and vertical resolution, height of the label in dots, number of labels),
  `TEXT <font> <size> <x> <y> <data>`, `FORM` (feed to the next label), `PRINT`; every line ends
  with CR LF - from the programming guide of that language, linked in README.
