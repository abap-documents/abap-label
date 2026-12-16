# abap-label

Labels for label printers, built purely in ABAP - text, barcodes, boxes, lines and images,
placed in millimetres, printed in the language of the printer and previewed as SVG.

> **Status: being built.** Steps 1 and 2 are there: the label with text, boxes, lines and the
> five barcodes, `render( )` and `preview( )`. The rest of this file is the plan;
> [TODO.md](TODO.md) is the list of tasks it is built by, in their order.

## What it is for

A label printer does not print a PDF. It takes a short program in its own language - where
each field goes, in which font, which barcode with which module width - and builds the picture
itself, with the fonts and the barcode encoders it carries. Shipping labels, pallet labels,
bin labels and product labels are printed this way.

Writing such a program by hand means counting dots: the same label has twice as many dots on
a printer of 12 dots per millimetre as on one of 6, and every position, height and module
width has to be converted. This repository builds the label from millimetres in plain ABAP:
no add-on, no cloud service, no middleware.

The first printer language is ZPL II, the language of Zebra label printers. Both names are
trademarks of their owner; this project is not affiliated with it.

## What it does

- **Build** a label: its size in millimetres, the resolution of the printer (8, 12 or 24 dots
  per millimetre), and its elements - text, barcode, box, line, image. Positions and sizes are
  given in millimetres; the library computes the dots.
- **Render** it: `render( )` returns the label in the printer language as a string. Sending
  it to the printer - spool, socket, print service - is the caller's.
- **Preview** it: `preview( )` returns the same label as SVG, to be shown in a browser without
  a printer.
- **Barcodes**: Code 128, GS1-128, EAN-13, QR and Data Matrix. The printer prints them with
  its own barcode commands; the preview draws the same symbol from its modules.
- **Text**: the fonts built into the printer, the scalable font `0` first; text in UTF-8.
- **Images**: a monochrome bitmap, sent to the printer as a graphic field.

```abap
DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 100
                                                  height     = 50
                                                  resolution = 8 ).

lo_label->box( x = 2 y = 2 width = 96 height = 46 thickness = '0.5' ).
lo_label->text( x = 5 y = 5 height = 5 text = `ACME GmbH` ).
lo_label->text( x = 5 y = 12 height = 3 text = `Bin 04-12-3 · Müllerstraße` ).
lo_label->line( x1 = 2 y1 = 18 x2 = 98 y2 = 18 thickness = '0.3' ).
lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-gs1_128
                   x      = 5
                   y      = 22
                   height = 15
                   data   = `(00)34012345000000001` ).
lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-qr
                   x      = 75
                   y      = 22
                   module = '0.5'
                   data   = `https://example.com/p/4711` ).

" the program for the printer
DATA(lv_program) = lo_label->render( ).

" the same label as a picture
DATA(lv_svg) = lo_label->preview( ).
```

## How it is built

### One model, two outputs

The centre is the label as ABAP data: its size, its resolution and the list of its elements,
all in millimetres. Around it:

| Part | Does |
| --- | --- |
| Facade | `create( )`, one method per element, `render( )`, `preview( )`; the model |
| Render | The model in the printer language: millimetres to dots, one field per element |
| Preview | The model as SVG: the same dots, drawn |
| Barcodes | The modules of every symbol, for the preview - a renamed copy of the barcode class of [abap-pdf](https://github.com/abap-util/abap-pdf) |

The printer encodes the barcodes itself; the preview draws the modules the copy computes. Both
use the same symbol size, so that what the preview shows takes the room the printed symbol
takes.

### No SAP API in the classes

What is system-specific goes through a copy of the context class of
[abap-util/technical-api](https://github.com/abap-util/technical-api), trimmed to what is
needed. abapGit installs this repository alone.

### Releases

`main` runs on ABAP Cloud and on Standard ABAP from 7.50 on; the branch `702` is generated from
it.

## Checked without an SAP system

- abaplint at 7.50, as ABAP Cloud and downported to 7.02; the ABAP Unit tests under the
  transpiler. The tests compare the exact output - the program for the printer and the SVG.
- **Every SVG the tests write is checked in a workflow**: parsed as XML, then drawn by one
  renderer at a pinned version; the pictures are kept as an artifact of the run.

A green run proves that the output is what the tests expect and that the SVG is well-formed
and can be drawn - not that a printer prints the label as the preview shows it.

## What the preview is, and what it is not

- **The fonts are an approximation.** The printer's fonts are its own; the preview writes the
  text in a similar font of the browser (a condensed sans-serif, bold, for the scalable font
  `0`). Widths of text differ, and so may the baseline - leave room.
- **Barcodes**: the symbol has the size the printer prints; the pattern of a QR code may
  differ where the printer chooses another mask.
- The preview is for the layout, not for a proof of print.

## The work of others

| What | Licence | How it is used |
| --- | --- | --- |
| The barcode class of abap-pdf | MIT | A renamed copy, trimmed to the modules of the symbols (`LICENSES-THIRD-PARTY.txt`, with the notices of the tables it holds) |
| The context class of technical-api | MIT | A renamed copy, trimmed to what the classes here need |
| The programming guide of the printer language | - | The commands and their parameters are facts and are taken from the public guide. No text of the guide is copied |

- What is taken over is listed in `LICENSES-THIRD-PARTY.txt` in the same change.
- No external rendering service is called: the preview is checked by a renderer run inside the
  workflow.

## Not in scope

- **Sending the label to the printer**: spool, socket, print service, cloud print.
- **Converting a colour image** into a monochrome bitmap.
- **Printer settings** that are not part of a label: calibration, network, media type.
- **The fonts of the printer as files**: the preview uses fonts of the browser.

## Steps

1. **The label and its output**: model, text, box, line, the five barcodes, `render( )`.
2. **The preview** as SVG for everything of step 1, checked by a renderer in a workflow.
3. **More of a label**: images, more fonts, text blocks, white on black, ellipses, copies.
4. **Templates**: a label with named fields, filled with data.
5. **Several labels in one output**: one label per row of a table of data.
6. **Reading a label back**: the program of a printer into the model, so that it can be
   previewed.
7. **Other printer languages.**
8. **Documentation.**

## Open questions

- **Fonts**: which font of the browser comes closest to the scalable font `0`, and is an
  approximation of its widths worth having (to warn when a text runs out of the label)?
- **QR code**: the printer gets the data in byte mode with its length in bytes of UTF-8 - does
  every printer count the bytes of a UTF-8 text so? To be checked on a printer.
- **Data Matrix**: the symbol size is given to the printer so that it matches the preview.
  Older firmware accepts sizes up to 49 by 49 modules only; is that limit still relevant? And
  does the printer encode a character above U+007F, received in UTF-8, as the preview does
  (Latin-1 with an upper shift)?
- **Interpretation line of GS1-128**: the printer gets GS1-128 with the code sets and FNC1
  given in the data (mode N); whether its interpretation line shows the parentheses of the
  application identifiers, as the preview does, is to be checked on a printer.
- **Text blocks**: a backslash and a line feed of the text are written as hexadecimal values
  of the escapes of the block, so that `^FH` turns them into them first - to be checked on a
  printer.
- **Compressed images**: the graphic field is written in the compression scheme the guide
  describes for downloaded graphics (repeat counts, `,` `!` `:`); its description of the graphic
  field names only the comma. To be checked on a printer.
- **Other printer languages**: which ones, and how far does the model of step 1 hold for them?
- **Templates**: fields as placeholders in the model only, or also as formats stored in the
  printer?

## License

MIT - see [LICENSE](LICENSE).
