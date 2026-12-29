# abap-label

Labels for label printers, built purely in ABAP - text, barcodes, boxes, lines, ellipses and
images, placed in millimetres, printed in the language of the printer and previewed as SVG.

## Label Editor

Position text and barcodes in millimetres, preview the label and export the printer commands.

**[Try it in the browser](https://abap-documents.github.io/app-label-editor/)** without an SAP login.
For installation instructions and source code, see [app-label-editor](https://github.com/abap-documents/app-label-editor).

## What it is for

A label printer does not print a PDF. It takes a short program in its own language - where
each field goes, in which font, which barcode with which module width - and builds the picture
itself, with the fonts and the barcode encoders it carries. Shipping labels, pallet labels,
bin labels and product labels are printed this way.

Writing such a program by hand means counting dots: the same label has twice as many dots on
a printer of 24 dots per millimetre as on one of 12, and every position, height and module
width has to be converted. This repository builds the label from millimetres in plain ABAP:
no add-on, no cloud service, no middleware.

The printer language is ZPL II, the language of Zebra label printers. Both names are
trademarks of their owner; this project is not affiliated with it.

## Installation

Install the repository with [abapGit](https://abapgit.org). `main` runs on ABAP Cloud and on
Standard ABAP from 7.50 on; for 7.02 to 7.40 install the branch `702`, which is generated from
`main`. Nothing else is needed: the classes bring what they use of the system with them.

## A label in a few lines

```abap
DATA(lo_label) = zabapdoc_cl_adoc_label=>create( width      = 100
                                                 height     = 50
                                                 resolution = 8 ).

lo_label->box( x = 2 y = 2 width = 96 height = 46 thickness = '0.5' ).
lo_label->text( x = 5 y = 5 height = 5 text = `ACME GmbH` ).
lo_label->text( x = 5 y = 12 height = 3 text = `Bin 04-12-3 · Café Zoë` ).
lo_label->line( x1 = 2 y1 = 18 x2 = 98 y2 = 18 thickness = '0.3' ).
lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                   x      = 5
                   y      = 22
                   height = 15
                   data   = `(00)34012345000000001` ).
lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-qr
                   x      = 75
                   y      = 22
                   module = '0.5'
                   data   = `https://example.com/p/4711` ).

" the program for the printer
DATA(lv_program) = lo_label->render( ).

" the same label as a picture
DATA(lv_svg) = lo_label->preview( ).
```

`render( )` returns the program as a string, a line for each command of the frame and for each
field:

```
^XA
^CI28
^PW800
^LL400
^LH0,0
^FO16,16^GB768,368,4,B,0^FS
^FO40,40^A0N,40,40^FDACME GmbH^FS
...
^XZ
```

Sending it to the printer - spool, socket, print service - is the caller's. `preview( )`
returns an SVG of the size of the label, to be shown in a browser.
`zabapdoc_cl_adoc_label_demo=>label( )` returns a complete sample label - a shipping label
with every kind of element - to try the classes with.

## The label

`zabapdoc_cl_adoc_label=>create( width height resolution )`: the size in millimetres and the
resolution of the printer - 8, 12 or 24 dots per millimetre (203, 300, 600 dpi). Every position
and size is given in millimetres (two decimals); the library computes the dots, rounded half
away from zero. A position is the top left corner of the element; turned elements turn about
it.

| Method | Prints |
| --- | --- |
| `text( x y height text [width] [orientation] [font] [reverse] )` | One line of text |
| `text_block( x y block_width max_lines height text [width] [align] [spacing] [orientation] [font] [reverse] )` | A text wrapped by the printer into lines of a width, aligned left, centred, right or justified; a line feed starts a new line |
| `box( x y width height [thickness] [rounding] [color] )` | A frame, filled when the thickness reaches half its shorter side; corners rounded 0 to 8 |
| `line( x1 y1 x2 y2 [thickness] [color] )` | A horizontal, vertical or diagonal line |
| `ellipse( x y width height [thickness] [color] )` | An ellipse, a circle when width and height are the same |
| `barcode( type x y data [height] [module] [orientation] [ecc] [reverse] [readable] )` | A barcode, see below |
| `image( x y rows )` | A monochrome bitmap, one character per dot: `1` black, `0` white |
| `copies( n )` | The number of labels the printer prints of this one |

`mobile_text( )` writes a label of plain texts for mobile printers instead, see
[Mobile text labels](#mobile-text-labels).

The methods return the label, so that the next one can be called on the result. What a
method cannot take raises `zabapdoc_cx_adoc_label_error` when the element is added - a
position left of or above the label, a font or a barcode type that does not exist, data a barcode
cannot hold - so that `render( )` and `preview( )` of a label do not raise. An element that
runs out of the label at the right or at the bottom is not refused. `get( )` returns the model:
the size, the resolution and the elements as ABAP data.

- **Orientation** (`cs_orientation`): normal, rotated by 90 degrees, inverted, read from the
  bottom up.
- **Colour** (`cs_color`): black or white - a white line through a black box.
- **Reverse**: a text or a barcode printed white where it lies on black.

### Text

The scalable font `0` of the printer takes any height and width from 10 dots on. The bitmap
fonts `A` to `H` (`cs_font`; `E` is OCR-B, `H` OCR-A) print whole multiples of their size, 1 to
10 times - the multiple nearest to the size asked for. Text is sent in UTF-8; the characters
the printer language reserves are written as hexadecimal values.

### Barcodes

The printer prints a barcode with its own barcode commands. The preview draws the same symbol
from its modules, at the size the printer prints it.

| `cs_barcode` | Data | Module by default |
| --- | --- | --- |
| `code128` | Printable ASCII | 0.25 mm |
| `gs1_128` | GS1 data in parentheses: `(00)34012345000000001`, `(02)04012345000009(37)24(10)LOT42`; a key one digit short gets its check digit | 0.25 mm |
| `ean13` | 12 digits, or 13 with the right check digit | 0.25 mm |
| `qr` | Any text, as UTF-8 bytes; error correction `ecc` L, M, Q, H; upright only | 0.5 mm, 10 dots at most |
| `datamatrix` | Characters up to U+00FF | 0.5 mm |

`height` is the height of the bars of a linear code (10 mm by default), `module` the width of
a module. `readable` (`cs_readable`) has the printer print the text of a linear code below or
above its bars; `gs1_text( )` gives the text of GS1 data with its check digits, to place it
yourself. The text of a GS1-128 barcode is a field of its own next to the bars, with the
identifiers in parentheses as GS1 asks for; the line the printer adds shows the data without them.
It is printed by the printer all the same where there is no room above the bars. The value of an
identifier holds the characters GS1 allows only - no blank, no `#`, no letter with an accent.
Control characters in the data of a QR code or a Data Matrix - the line feeds of a
vCard or of a payment code, the separators of an ISO 15434 message - are written as hexadecimal
values, as the printer skips a line feed in the data of a field.

### Images

`image( )` takes the rows of a bitmap, one character per dot of the printer - no scaling.
`zabapdoc_cl_adoc_label_image=>from_bmp( )` reads a BMP file of 1 bit per pixel into such
rows; the darker colour of its palette is black. The printer gets the bitmap as a compressed
graphic field.

## Templates

A template is a label with named fields: `{name}` in a text or in the data of a barcode.

```abap
DATA(lo_template) = zabapdoc_cl_adoc_label=>template( width      = 100
                                                      height     = 50
                                                      resolution = 8 ).
lo_template->text( x = 5 y = 5 height = 5 text = `{name}` ).
lo_template->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                      x      = 5
                      y      = 15
                      height = 15
                      data   = `(00){sscc}` ).

DATA(lo_label) = zabapdoc_cl_adoc_label_tmpl=>fill(
    template = lo_template
    t_value  = VALUE #( ( name = `name` value = `ACME GmbH` )
                        ( name = `sscc` value = `34012345000000001` ) ) ).
```

`fill_structure( template data )` takes the values from the components of a flat structure.
The filled label is built and checked as a label built by hand; a field without a value raises.
`{{` and `}}` are the braces themselves. A template is filled before it is rendered or
previewed; `names( )` lists its fields.

## What the preview is, and what it is not

- **The fonts are an approximation.** The printer's fonts are its own; the preview writes the
  text in a similar font of the browser - a condensed sans-serif, bold, for the scalable font
  `0`, a monospaced font for the bitmap fonts. Widths of text differ, and so may the baseline
  and the lines a text block is wrapped into - leave room.
- **Barcodes**: the symbol has the size the printer prints; the pattern of a QR code may
  differ where the printer chooses another mask. A QR code is drawn 10 dots below its `y`, and a
  text above the bars lies above `y`, with the bars at `y`: so do two independent renderers of
  the printer language. The program is not changed for it.
- **White on black** is drawn as the difference to what lies below, as the printer prints it.
- The preview is for the layout, not for a proof of print.

## How it is built

| Class | Does |
| --- | --- |
| `zabapdoc_cl_adoc_label` | The facade and the model: `create( )`, `template( )`, the elements, `render( )`, `preview( )` |
| `zabapdoc_cl_adoc_label_render` | The model in the printer language |
| `zabapdoc_cl_adoc_label_svg` | The model as SVG |
| `zabapdoc_cl_adoc_label_bcode` | The modules of every symbol - the facade checks the data with them, the preview draws them - a renamed copy of the barcode class of [abap-pdf](https://github.com/abap-documents/abap-pdf) |
| `zabapdoc_cl_adoc_label_image` | Bitmaps: checked, packed and compressed; BMP files read |
| `zabapdoc_cl_adoc_label_tmpl` | Templates filled with data |
| `zabapdoc_cl_adoc_label_demo` | A sample label |
| `zabapdoc_cl_adoc_label_ctx`, `zabapdoc_cx_adoc_label_error` | Copies of the context class and the exception of [abap-util/technical-api](https://github.com/abap-util/technical-api): everything system-specific goes through them |

The class names can be moved to another namespace as a whole; `npm run rename` checks that
every class still lints after the swap.

## Checked without an SAP system

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler, as `main` ships and after the downport. The tests compare the exact output -
  the program for the printer and the SVG.
- **Every sample label of the tests is checked in a workflow**: its SVG parsed as XML, then
  drawn by one renderer at a pinned version; the pictures are kept as an artifact of the run.

A green run proves that the output is what the tests expect and that the SVG is well-formed
and can be drawn - not that a system activates the classes, and not that a printer prints the
label as the preview shows it.

## Not supported

- **Sending the label to the printer**: spool, socket, print service, cloud print.
- **Converting a colour image** into a monochrome bitmap; image formats other than BMP of
  1 bit per pixel.
- **Printer settings** that are not part of a label: calibration, network, media type,
  darkness, speed.
- **The fonts of the printer as files**, fonts downloaded to the printer, other code pages
  than UTF-8.
- Further barcodes (Code 39, PDF417 and the others the printer knows), a hanging indent in a
  text block, serial numbers counted by the printer, formats stored in the printer.

## Still to come

[TODO.md](TODO.md) is the list of tasks this repository is built by. Still open: several
labels in one output from a table of data, reading a program back into the model so that it
can be previewed, other printer languages.

## Open questions

What the tests cannot answer; each is to be checked on a printer.

- **QR code**: the printer gets the data in byte mode with its length in bytes of UTF-8 - does
  every printer count the bytes of a UTF-8 text so?
- **Position**: is a QR code 10 dots below its field origin on every printer, and does the text
  above the bars leave them at the field origin, as the preview shows both?
- **Data Matrix**: the symbol size is given to the printer so that it matches the preview.
  Older firmware accepts sizes up to 49 by 49 modules only; is that limit still relevant? And
  does the printer encode a character above U+007F, received in UTF-8, as the preview does
  (Latin-1 with an upper shift)?
- **Text blocks**: a backslash and a line feed of the text are written as hexadecimal values
  of the escapes of the block - is the hexadecimal value turned into the character before the
  block reads its escapes?
- **Compressed images**: the graphic field is written in the compression scheme the guide
  describes for downloaded graphics (repeat counts, `,` `!` `:`); its description of the graphic
  field names only the comma.
- **Fonts**: which font of the browser comes closest to the scalable font `0`, and is an
  approximation of its widths worth having to warn when a text runs out of the label?

## The work of others

| What | Licence | How it is used |
| --- | --- | --- |
| The barcode class of abap-pdf | MIT | A renamed copy, trimmed to the modules of the symbols (`LICENSES-THIRD-PARTY.txt`, with the notices of the tables it holds) |
| The context class of technical-api | MIT | A renamed copy, trimmed to what the classes here need |
| The programming guide of the printer language | - | The commands and their parameters are facts and are taken from the public guide. No text of the guide is copied |

- What is taken over is listed in `LICENSES-THIRD-PARTY.txt` in the same change.
- No external rendering service is called: the preview is checked by a renderer run inside the
  workflow.

## License

MIT - see [LICENSE](LICENSE).

## Shipping label for three print heads

```abap
DATA(lo_label) = zabapdoc_cl_adoc_label_demo=>shipping(
    resolution = 12 recipient = `Example AG`
    address = `Sample Road 2, 20095 Hamburg` sscc = `34012345000000002` ).
DATA(lv_zpl) = lo_label->render( ).
DATA(lv_svg) = lo_label->preview( ).
```

The SSCC input has 17 digits. The library adds the check digit. The sample uses a 100 × 150 mm stock and GS1-128 encoding.

| Nominal head | Dots/mm | Size in dots | Module in dots | Physical verification |
| --- | ---: | --- | ---: | --- |
| 203 dpi | 8 | 800 × 1200 | 4 | Pending |
| 300 dpi | 12 | 1200 × 1800 | 6 | Pending |
| 600 dpi | 24 | 2400 × 3600 | 10 | Pending |

The 24 dots/mm example caps the module at ten dots. Confirm the required physical dimensions, quiet zones and scan quality for your application before using the example in production. Record model, firmware, stock, print speed and scanner with each result. The preview checks layout only.

### Handoff to a spool adapter

Pass the ZPL string from the example to your application's raw print queue. A Standard ABAP adapter can convert it to UTF-8 bytes with `cl_abap_codepage=>convert_to( source = lv_zpl )`. Supply the byte length with the data, select a queue configured for raw ZPL and check the spool request ID returned by the adapter. In the spool capture compare the bytes from ^XA through ^XZ, including non-ASCII text, with the original. Avoid line wrapping or a second character conversion. The library never selects a printer or submits a print job.

[Version history, public API and upgrade policy](CHANGELOG.md)

## Mobile text labels

Method `mobile_text` produces a limited CPCL session for printers of 8 dots per millimetre, with the device's fixed font 0 at size 0. Coordinates and label height use the existing millimetre conversion. Font metrics differ from the main preview. Only plain upright text in a restricted Latin character set is allowed. Other elements fail explicitly. See the [printer programming guide](https://www.zebra.com/content/dam/support-dam/en/documentation/unrestricted/guide/software/cpcl-link-os-pg-en.pdf). Test on the intended device before use.
