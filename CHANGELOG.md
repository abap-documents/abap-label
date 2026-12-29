# Changelog

## 0.6.1

- A line feed, a carriage return or another control character in the data of a QR code or a Data Matrix is written as a hexadecimal value. The printer skips a line feed in the data of a field: the symbol of a vCard or a payment code lost its lines, and a QR code held fewer bytes than its length said. Labels without control characters in this data are unchanged.
- `text_block( )` takes a carriage return with a line feed as one line break. The carriage return stayed in the text, and the preview counted it as a character of the line.
- `text( )` prints a line break or a tab as a blank. The printer skips a line feed in the data of a field, so the words of two lines were printed as one. In `text_block( )` a carriage return alone ends a line, and a tab is a blank.
- GS1-128 data with a value GS1 does not allow raises: a wrong check digit in an SSCC or a GTIN, a wrong length, a letter where digits belong, a date that does not exist. Such a barcode was printed, and the receiver refused it. **Check labels that pass a full SSCC with a check digit of their own.**
- A QR code or a Data Matrix without data is left out of the program and the preview. The preview showed a symbol no scanner gets a value from.
- The preview shows a QR code 10 dots below its field origin and keeps the bars at the field origin when their text is printed above, as two independent renderers of the printer language do. The program for the printer is the same.
- `zabapdoc_cl_adoc_label_image=>from_bmp( )` raises `zabapdoc_cx_adoc_label_error` for a broken file whose offset, header size, width or height is larger than an integer or than the file. It ended in a runtime error.
- The text of a GS1-128 barcode (`readable`) shows the identifiers in parentheses on the printed label too. The line of the printer has no parentheses for data given with its code sets; the text is a field of its own now, placed where the preview shows it. The program has one more line for each such barcode.
- GS1-128 data with a character GS1 does not have - a blank, `#`, an accented letter - raises `zabapdoc_cx_adoc_label_error`. A scanner reads such a barcode, the system behind it refuses the value.
- A position, a size or a thickness of more than 32000 dots, and a text block of more than 9999 dots, raise when the element is added. The printer ignores or cuts them, and values far beyond ended in an overflow in `render( )`.
- The preview draws the bitmap fonts `A` to `H` as wide as they are printed: the gap between two characters was missing, so a text looked up to a third shorter and a block had too many characters in a line. The program for the printer is the same.
- GS1-128 data has the separator behind every identifier whose length a reader does not know, as GS1 asks: `(422)276(10)LOT1` was printed without it, and a scanner took the country and the batch for one value. The identifiers of a fixed length outside of `00`-`04`, `11`-`20`, `31`-`36` and `41` are concerned, among them `402`, `422`, `7003` and `8006`.
- GS1-128 knows all identifiers GS1 lists: `427`, `4300`-`4333` (the address of a parcel), `710`-`717` (numbers of a medicine), `7040`, `8026` and about 50 more were refused. The check digits of `253`, `255`, `402`, `8003` and `8006` are checked too.

Fix the character `>` in a Code 128 or GS1-128 barcode. The program for the printer wrote the invocation code `><` for it, which the printer reads as `^`: the printed symbol held `^` where the data and the preview had `>`. It is `>0` now. Labels without `>` in the data of a barcode are unchanged.

## 0.6.0

Export simple mobile text labels for 8-dot/mm printers.

## 0.5.0

ZPL generation and SVG previews with a parameterized GS1-128 shipping example for three resolutions. Physical printing is unverified.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_label. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
