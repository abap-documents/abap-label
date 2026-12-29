CLASS zabapdoc_cl_adoc_label DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " A label for a label printer: its size in millimetres, the resolution
    " of the printer in dots per millimetre and its elements. Positions and
    " sizes are given in millimetres; render( ) computes the dots and
    " returns the label in the printer language.

    "! The name of the library
    CONSTANTS product TYPE string VALUE `abap-label`.

    "! A length in millimetres
    TYPES ty_mm TYPE p LENGTH 8 DECIMALS 2.

    CONSTANTS:
      "! The kinds of element
      BEGIN OF cs_kind,
        text    TYPE string VALUE `TEXT`,
        box     TYPE string VALUE `BOX`,
        line    TYPE string VALUE `LINE`,
        barcode TYPE string VALUE `BARCODE`,
        image   TYPE string VALUE `IMAGE`,
        ellipse TYPE string VALUE `ELLIPSE`,
      END OF cs_kind.

    CONSTANTS:
      "! The orientations of a field: normal, rotated by 90 degrees
      "! clockwise, inverted by 180 degrees, read from the bottom up
      BEGIN OF cs_orientation,
        normal    TYPE string VALUE `N`,
        rotated   TYPE string VALUE `R`,
        inverted  TYPE string VALUE `I`,
        bottom_up TYPE string VALUE `B`,
      END OF cs_orientation.

    CONSTANTS:
      "! The barcodes
      BEGIN OF cs_barcode,
        code128    TYPE string VALUE `CODE128`,
        gs1_128    TYPE string VALUE `GS1_128`,
        ean13      TYPE string VALUE `EAN13`,
        qr         TYPE string VALUE `QR`,
        datamatrix TYPE string VALUE `DATAMATRIX`,
      END OF cs_barcode.

    CONSTANTS:
      "! The fonts built into the printer: the scalable font 0 and the bitmap
      "! fonts A to H (C and D are the same; E is OCR-B, H OCR-A)
      BEGIN OF cs_font,
        scalable TYPE string VALUE `0`,
        a        TYPE string VALUE `A`,
        b        TYPE string VALUE `B`,
        c        TYPE string VALUE `C`,
        d        TYPE string VALUE `D`,
        e        TYPE string VALUE `E`,
        f        TYPE string VALUE `F`,
        g        TYPE string VALUE `G`,
        h        TYPE string VALUE `H`,
      END OF cs_font.

    CONSTANTS:
      "! The alignments of the lines of a text block
      BEGIN OF cs_align,
        left      TYPE string VALUE `L`,
        center    TYPE string VALUE `C`,
        right     TYPE string VALUE `R`,
        justified TYPE string VALUE `J`,
      END OF cs_align.

    CONSTANTS:
      "! The colours of a box, a line, an ellipse
      BEGIN OF cs_color,
        black TYPE string VALUE `B`,
        white TYPE string VALUE `W`,
      END OF cs_color.

    CONSTANTS:
      "! Where the printer prints the text of a linear barcode: nowhere,
      "! below the bars, above them
      BEGIN OF cs_readable,
        none  TYPE string VALUE `N`,
        below TYPE string VALUE `B`,
        above TYPE string VALUE `A`,
      END OF cs_readable.

    "! The height of the characters of the text of a barcode, in millimetres
    "! (10 dots at least)
    CONSTANTS readable_height TYPE ty_mm VALUE '2.5'.

    CONSTANTS:
      "! The resolutions of the printers, in dots per millimetre
      BEGIN OF cs_resolution,
        dpmm8  TYPE i VALUE 8,
        dpmm12 TYPE i VALUE 12,
        dpmm24 TYPE i VALUE 24,
      END OF cs_resolution.

    TYPES:
      "! An element of the label; which fields count depends on its kind
      BEGIN OF ty_s_element,
        "! one of cs_kind
        kind        TYPE string,
        "! the left edge; of a line its first point
        x           TYPE ty_mm,
        "! the top edge; of a line its first point
        y           TYPE ty_mm,
        "! the second point of a line
        x2          TYPE ty_mm,
        "! the second point of a line
        y2          TYPE ty_mm,
        "! of a box or an ellipse its width, of a text the width of its
        "! characters
        width       TYPE ty_mm,
        "! of a box or an ellipse its height, of a text the height of its
        "! characters, of a linear barcode the height of its bars
        height      TYPE ty_mm,
        "! the thickness of a frame, a line or the ring of an ellipse
        thickness   TYPE ty_mm,
        "! the rounding of the corners of a box, 0 to 8
        rounding    TYPE i,
        "! the text, or the data of a barcode
        text        TYPE string,
        "! one of cs_orientation
        orientation TYPE string,
        "! one of cs_barcode
        barcode     TYPE string,
        "! the width of a module of a barcode
        module      TYPE ty_mm,
        "! the error correction of a QR code: L, M, Q, H
        ecc         TYPE string,
        "! the rows of an image from the top, `1` a black dot
        t_row       TYPE string_table,
        "! the font of a text, one of cs_font; initial: the scalable font
        font        TYPE string,
        "! a text block: the width of its lines, in millimetres
        block_width TYPE ty_mm,
        "! a text block: the number of its lines at most; 0: no block
        max_lines   TYPE i,
        "! a text block: one of cs_align
        align       TYPE string,
        "! a text block: space added between its lines, in millimetres
        spacing     TYPE ty_mm,
        "! a text or a barcode printed in reverse: white where it is on black
        reverse     TYPE abap_bool,
        "! the colour of a box, a line, an ellipse: one of cs_color; initial black
        color       TYPE string,
        "! the text of a linear barcode: one of cs_readable; initial none
        readable    TYPE string,
      END OF ty_s_element.
    TYPES ty_t_element TYPE STANDARD TABLE OF ty_s_element WITH DEFAULT KEY.
    TYPES:
      "! The size of the characters of a text in dots, as the printer gets it
      BEGIN OF ty_s_font_dots,
        height  TYPE i,
        width   TYPE i,
        "! from one character of a bitmap font to the next: its width and the
        "! gap behind it; initial for the scalable font, whose characters
        "! differ in width
        advance TYPE i,
      END OF ty_s_font_dots.

    TYPES:
      "! The label
      BEGIN OF ty_s_label,
        "! the width in millimetres
        width      TYPE ty_mm,
        "! the height in millimetres
        height     TYPE ty_mm,
        "! dots per millimetre, one of cs_resolution
        resolution TYPE i,
        "! the elements, in the order they were added
        t_element  TYPE ty_t_element,
        "! the number of labels to print; initial: one
        copies     TYPE i,
      END OF ty_s_label.

    "! A new label without elements. Raises for a size that is not
    "! positive and for a resolution that is not one of cs_resolution
    "! @parameter width      | the width in millimetres
    "! @parameter height     | the height in millimetres
    "! @parameter resolution | dots per millimetre: 8, 12 or 24
    CLASS-METHODS create
      IMPORTING
        width         TYPE ty_mm
        height        TYPE ty_mm
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! A new template: a label whose texts and barcode data may hold
    "! placeholders {name}, filled by zabapdoc_cl_adoc_label_tmpl=>fill( ).
    "! The data of its barcodes is checked when it is filled, not before;
    "! render( ) and preview( ) of a template raise - fill it first
    "! @parameter width      | the width in millimetres
    "! @parameter height     | the height in millimetres
    "! @parameter resolution | dots per millimetre: 8, 12 or 24
    CLASS-METHODS template
      IMPORTING
        width         TYPE ty_mm
        height        TYPE ty_mm
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! A length in dots of the printer, rounded half away from zero
    "! @parameter mm         | the length in millimetres
    "! @parameter resolution | dots per millimetre
    CLASS-METHODS dots
      IMPORTING
        mm            TYPE ty_mm
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! One line of text in a font of the printer; a line break or a tab in it
    "! is a blank (text_block( ) has lines). The scalable font 0 takes
    "! any size from 10 dots on; a bitmap font prints its characters 1 to 10
    "! times their size - the multiple nearest to the size asked for (see
    "! font_dots( )). Raises for a position left of or above the label, for
    "! characters of the scalable font lower or narrower than 10 dots and
    "! for an unknown font or orientation
    "! @parameter x           | the left edge of the field, in millimetres
    "! @parameter y           | the top edge of the field, in millimetres
    "! @parameter height      | the height of the characters, in millimetres
    "! @parameter text        | the text
    "! @parameter width       | the width of the characters; initial: the height for the scalable font, the multiple of the height for a bitmap font
    "! @parameter orientation | one of cs_orientation, normal by default
    "! @parameter font        | one of cs_font, the scalable font by default
    "! @parameter reverse     | printed in reverse: white on black, black on white
    METHODS text
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        height        TYPE ty_mm
        !text         TYPE clike
        width         TYPE ty_mm OPTIONAL
        orientation   TYPE clike DEFAULT cs_orientation-normal
        font          TYPE clike DEFAULT cs_font-scalable
        reverse       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! A text in a block: its words wrapped into lines of a width, at most
    "! a number of lines - the printer prints what does not fit over the
    "! last line -, aligned left, centred, right or justified. A line feed
    "! in the text (with or without a carriage return) starts a new line.
    "! Otherwise as text( )
    "! @parameter x           | the left edge of the block, in millimetres
    "! @parameter y           | the top edge of the block, in millimetres
    "! @parameter block_width | the width of the lines, in millimetres
    "! @parameter max_lines   | the number of lines at most, 1 to 9999
    "! @parameter height      | the height of the characters, in millimetres
    "! @parameter text        | the text
    "! @parameter width       | the width of the characters, as for text( )
    "! @parameter align       | one of cs_align, left by default
    "! @parameter spacing     | space added between the lines, in millimetres; negative takes it away
    "! @parameter orientation | one of cs_orientation, normal by default
    "! @parameter font        | one of cs_font, the scalable font by default
    "! @parameter reverse     | printed in reverse: white on black, black on white
    METHODS text_block
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        block_width   TYPE ty_mm
        max_lines     TYPE i
        height        TYPE ty_mm
        !text         TYPE clike
        width         TYPE ty_mm OPTIONAL
        align         TYPE clike DEFAULT cs_align-left
        spacing       TYPE ty_mm OPTIONAL
        orientation   TYPE clike DEFAULT cs_orientation-normal
        font          TYPE clike DEFAULT cs_font-scalable
        reverse       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! The size of the characters of a text in dots, as the printer gets
    "! it: for the scalable font the height and width asked for; for a
    "! bitmap font the multiple (1 to 10) of its character matrix nearest to
    "! them - its matrix at this resolution as the guide gives it - the width
    "! the same multiple as the height when none is asked for
    "! @parameter element    | a text
    "! @parameter resolution | dots per millimetre
    CLASS-METHODS font_dots
      IMPORTING
        element       TYPE ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_font_dots.

    "! A box: a frame of a thickness, filled when the thickness reaches
    "! half of its shorter side; its corners rounded from 0 (none) to 8
    "! (as round as the shorter side allows). Raises for a position left of
    "! or above the label, a size that is not positive, a rounding outside
    "! of 0 to 8, a negative thickness and an unknown colour
    "! @parameter x         | the left edge, in millimetres
    "! @parameter y         | the top edge, in millimetres
    "! @parameter width     | the width, in millimetres
    "! @parameter height    | the height, in millimetres
    "! @parameter thickness | the thickness of the frame; one dot at least
    "! @parameter rounding  | 0 to 8
    "! @parameter color     | one of cs_color, black by default
    METHODS box
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        width         TYPE ty_mm
        height        TYPE ty_mm
        thickness     TYPE ty_mm OPTIONAL
        rounding      TYPE i DEFAULT 0
        color         TYPE clike DEFAULT cs_color-black
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! A line from one point to another. A horizontal line lies below its
    "! points, a vertical one right of them; any other is drawn as a
    "! diagonal in the box of both points. Raises for a point left of or
    "! above the label, a negative thickness and an unknown colour
    "! @parameter x1        | the first point, in millimetres
    "! @parameter y1        | the first point, in millimetres
    "! @parameter x2        | the second point, in millimetres
    "! @parameter y2        | the second point, in millimetres
    "! @parameter thickness | the thickness; one dot at least
    "! @parameter color     | one of cs_color, black by default
    METHODS line
      IMPORTING
        x1            TYPE ty_mm
        y1            TYPE ty_mm
        x2            TYPE ty_mm
        y2            TYPE ty_mm
        thickness     TYPE ty_mm OPTIONAL
        color         TYPE clike DEFAULT cs_color-black
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! An ellipse in the box of a width and a height - a circle when both
    "! are the same: a ring of a thickness inside the box, filled when the
    "! thickness reaches half of the shorter side. Raises for a position
    "! left of or above the label, a size of less than 3 or more than 4095
    "! dots, a negative thickness and an unknown colour
    "! @parameter x         | the left edge of its box, in millimetres
    "! @parameter y         | the top edge of its box, in millimetres
    "! @parameter width     | the width, in millimetres
    "! @parameter height    | the height, in millimetres
    "! @parameter thickness | the thickness of the ring; two dots at least
    "! @parameter color     | one of cs_color, black by default
    METHODS ellipse
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        width         TYPE ty_mm
        height        TYPE ty_mm
        thickness     TYPE ty_mm OPTIONAL
        color         TYPE clike DEFAULT cs_color-black
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! A barcode, printed by the barcode commands of the printer. Code 128
    "! takes printable ASCII; GS1-128 GS1 data in parentheses,
    "! (00)34012345000000001 - a key one digit short gets its check digit, a
    "! wrong one raises, as does a value of a wrong length or no date;
    "! EAN-13 12 digits, or 13 with the right check digit; QR any text,
    "! written as UTF-8 bytes, upright only; Data Matrix characters up to
    "! U+00FF. A QR code or a Data Matrix without data is not printed.
    "! The printer puts a QR code 10 dots below y, and preview( ) shows it
    "! there; a text above the bars lies above y.
    "! The printer prints the text of a linear barcode below or above its
    "! bars when readable asks for it, in the scalable font at
    "! readable_height; the text of GS1 data is a field of its own next to
    "! the bars, with the identifiers in parentheses. Else gs1_text( ) is the
    "! text to put below them as an element of its own. Raises for data the symbol
    "! cannot hold, a module of less than 1 or more than 10 dots and an
    "! unknown type or orientation
    "! @parameter type        | one of cs_barcode
    "! @parameter x           | the left edge, in millimetres
    "! @parameter y           | the top edge, in millimetres
    "! @parameter data        | the data
    "! @parameter height      | the height of the bars of a linear code, in millimetres
    "! @parameter module      | the width of a module, in millimetres; initial: 0.25 for a linear code, 0.5 for a matrix code (a QR code 10 dots at most)
    "! @parameter orientation | one of cs_orientation, normal by default
    "! @parameter ecc         | the error correction of a QR code: L, M, Q, H
    "! @parameter reverse     | printed in reverse: white on black, black on white
    "! @parameter readable    | one of cs_readable: the printer prints the text of a linear barcode below or above it
    METHODS barcode
      IMPORTING
        !type         TYPE clike
        x             TYPE ty_mm
        y             TYPE ty_mm
        !data         TYPE clike
        height        TYPE ty_mm DEFAULT 10
        module        TYPE ty_mm OPTIONAL
        orientation   TYPE clike DEFAULT cs_orientation-normal
        ecc           TYPE clike DEFAULT `M`
        reverse       TYPE abap_bool DEFAULT abap_false
        readable      TYPE clike DEFAULT cs_readable-none
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! A monochrome bitmap, one character per dot of the printer: its rows
    "! from the top, `1` black, `0` white. Raises for a position left of or
    "! above the label and unless there is at least one row, all rows of
    "! the same length, not empty, holding 0 and 1 only
    "! @parameter x    | the left edge, in millimetres
    "! @parameter y    | the top edge, in millimetres
    "! @parameter rows | the rows from the top
    METHODS image
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        !rows         TYPE string_table
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! GS1 data as it is printed below its bars, with the check digits the
    "! barcode adds: (00)34012345000000001 is (00)340123450000000017
    "! @parameter data | GS1 data in parentheses
    CLASS-METHODS gs1_text
      IMPORTING
        !data         TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The label as SVG, for a browser: the same dots, drawn. Text is shown
    "! in a similar font of the browser - its widths are an approximation
    METHODS preview
      RETURNING
        VALUE(result) TYPE string.

    "! The number of labels the printer prints of this one. Raises for less
    "! than 1 or more than 99,999,999
    "! @parameter val | the number of labels
    METHODS copies
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! Whether this is a template, made by template( )
    METHODS is_template
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! The model of the label
    METHODS get
      RETURNING
        VALUE(result) TYPE ty_s_label.

    "! The label in the printer language: a line for each command of the
    "! frame and for each field
    METHODS render
      RETURNING
        VALUE(result) TYPE string.

    "! The label in the language of mobile printers: upright one-line texts
    "! in the font of the device, at eight dots per millimetre. The size and
    "! the font of a text are not used. Raises for another resolution, a
    "! label without elements, another kind of element, a text turned, in
    "! reverse or in a block, a text of more than 128 characters or of
    "! others than A to Z, a to z, digits, blank and . , : ( ) / + - _
    METHODS mobile_text
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    DATA ms_label TYPE ty_s_label.
    DATA mv_template TYPE abap_bool.

    "! Raises for a template: it is filled before it is rendered
    METHODS check_filled.

    "! Raises for a position left of or above the label
    METHODS check_position
      IMPORTING
        x TYPE ty_mm
        y TYPE ty_mm.

    "! Raises for data the symbol of a barcode cannot hold and for a QR code
    "! that is turned; the data of an EAN-13 without the blanks around it
    CLASS-METHODS check_barcode_data
      CHANGING
        element TYPE ty_s_element.

    "! Raises for a character GS1 does not allow in the value of an identifier
    CLASS-METHODS check_gs1_characters
      IMPORTING
        ai  TYPE string
        val TYPE string.

    "! The orientation in upper case; raises for one not in cs_orientation
    CLASS-METHODS check_orientation
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The character matrix of a bitmap font at a resolution, in dots
    CLASS-METHODS matrix
      IMPORTING
        font       TYPE string
        resolution TYPE i
      EXPORTING
        height     TYPE i
        width      TYPE i
        gap        TYPE i.

    "! The multiple of a matrix nearest to a size, 1 to 10
    CLASS-METHODS multiple
      IMPORTING
        size          TYPE i
        base          TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! The colour in upper case; raises for one not in cs_color
    CLASS-METHODS check_color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Raises when a length is less than a number of dots
    METHODS check_dots
      IMPORTING
        mm   TYPE ty_mm
        min  TYPE i
        what TYPE clike.

ENDCLASS.



CLASS zabapdoc_cl_adoc_label IMPLEMENTATION.

  METHOD create.

    IF width <= 0 OR height <= 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the size { width } x { height } mm is not positive|.
    ENDIF.
    IF resolution <> cs_resolution-dpmm8 AND resolution <> cs_resolution-dpmm12 AND resolution <> cs_resolution-dpmm24.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the resolution { resolution } is none of 8, 12, 24 dots per millimetre|.
    ENDIF.

    dots( mm         = width
          resolution = resolution ).
    dots( mm         = height
          resolution = resolution ).

    CREATE OBJECT result.
    result->ms_label-width      = width.
    result->ms_label-height     = height.
    result->ms_label-resolution = resolution.

  ENDMETHOD.

  METHOD template.

    result = create( width      = width
                     height     = height
                     resolution = resolution ).
    result->mv_template = abap_true.

  ENDMETHOD.

  METHOD is_template.

    result = mv_template.

  ENDMETHOD.

  METHOD check_filled.

    IF mv_template = abap_true.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Label: this is a template - fill it with zabapdoc_cl_adoc_label_tmpl=>fill( ) first`.
    ENDIF.

  ENDMETHOD.

  METHOD dots.

    " more than the printer language takes - far beyond, more than an integer
    IF abs( mm * resolution ) > 32000.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: { mm } mm are more than the 32000 dots the printer takes|.
    ENDIF.

    " the assignment of a packed number to an integer rounds half away
    " from zero
    result = mm * resolution.

  ENDMETHOD.

  METHOD text.

    DATA ls_element TYPE ty_s_element.

    check_position( x = x
                    y = y ).
    ls_element-kind        = cs_kind-text.
    ls_element-x           = x.
    ls_element-y           = y.
    ls_element-height      = height.
    ls_element-width       = width.
    ls_element-text        = text.
    ls_element-orientation = check_orientation( orientation ).
    ls_element-font        = to_upper( font ).
    ls_element-reverse     = reverse.
    IF ls_element-font = cs_font-scalable.
      IF ls_element-width IS INITIAL.
        ls_element-width = height.
      ENDIF.
      " the scalable font takes heights and widths from 10 dots on
      check_dots( mm   = ls_element-height
                  min  = 10
                  what = `the height of a text` ).
      check_dots( mm   = ls_element-width
                  min  = 10
                  what = `the width of the characters of a text` ).
    ELSEIF strlen( ls_element-font ) <> 1 OR ls_element-font CN `ABCDEFGH`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the font "{ font }" is none of 0, A to H|.
    ENDIF.
    font_dots( element    = ls_element
               resolution = ms_label-resolution ).

    INSERT ls_element INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD box.
    DATA temp17 TYPE zabapdoc_cl_adoc_label=>ty_s_element.

    check_position( x = x
                    y = y ).
    IF width <= 0 OR height <= 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the size { width } x { height } mm of a box is not positive|.
    ENDIF.
    IF rounding < 0 OR rounding > 8.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the rounding { rounding } of a box is not one of 0 to 8|.
    ENDIF.
    dots( mm         = width
          resolution = ms_label-resolution ).
    dots( mm         = height
          resolution = ms_label-resolution ).
    dots( mm         = thickness
          resolution = ms_label-resolution ).
    IF thickness < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the thickness { thickness } mm is negative|.
    ENDIF.

    CLEAR temp17.
    temp17-kind = cs_kind-box.
    temp17-x = x.
    temp17-y = y.
    temp17-width = width.
    temp17-height = height.
    temp17-thickness = thickness.
    temp17-rounding = rounding.
    temp17-color = check_color( color ).
    INSERT temp17 INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD line.
    DATA temp18 TYPE zabapdoc_cl_adoc_label=>ty_s_element.

    check_position( x = x1
                    y = y1 ).
    check_position( x = x2
                    y = y2 ).
    IF thickness < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the thickness { thickness } mm is negative|.
    ENDIF.

    dots( mm         = thickness
          resolution = ms_label-resolution ).
    CLEAR temp18.
    temp18-kind = cs_kind-line.
    temp18-x = x1.
    temp18-y = y1.
    temp18-x2 = x2.
    temp18-y2 = y2.
    temp18-thickness = thickness.
    temp18-color = check_color( color ).
    INSERT temp18 INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD ellipse.
    DATA temp19 TYPE zabapdoc_cl_adoc_label=>ty_s_element.

    check_position( x = x
                    y = y ).
    check_dots( mm   = width
                min  = 3
                what = `the width of an ellipse` ).
    check_dots( mm   = height
                min  = 3
                what = `the height of an ellipse` ).
    IF dots( mm         = width
             resolution = ms_label-resolution ) > 4095 OR dots( mm         = height
                                                                resolution = ms_label-resolution ) > 4095.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Label: an ellipse of more than 4095 dots`.
    ENDIF.
    IF thickness < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the thickness { thickness } mm is negative|.
    ENDIF.

    dots( mm         = thickness
          resolution = ms_label-resolution ).
    CLEAR temp19.
    temp19-kind = cs_kind-ellipse.
    temp19-x = x.
    temp19-y = y.
    temp19-width = width.
    temp19-height = height.
    temp19-thickness = thickness.
    temp19-color = check_color( color ).
    INSERT temp19 INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD barcode.

    DATA ls_element TYPE ty_s_element.

    check_position( x = x
                    y = y ).
    ls_element-kind        = cs_kind-barcode.
    ls_element-barcode     = to_upper( type ).
    ls_element-x           = x.
    ls_element-y           = y.
    ls_element-text        = data.
    ls_element-height      = height.
    ls_element-module      = module.
    ls_element-orientation = check_orientation( orientation ).
    ls_element-reverse     = reverse.
    ls_element-readable    = to_upper( readable ).
    IF ls_element-readable = cs_readable-none.
      CLEAR ls_element-readable.
    ELSEIF ls_element-readable <> cs_readable-below AND ls_element-readable <> cs_readable-above.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the text of a barcode "{ readable }" is none of N, B, A|.
    ELSEIF ls_element-barcode = cs_barcode-qr OR ls_element-barcode = cs_barcode-datamatrix.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Label: the printer prints a text with a linear barcode only`.
    ENDIF.

    IF ls_element-barcode <> cs_barcode-code128 AND ls_element-barcode <> cs_barcode-gs1_128
        AND ls_element-barcode <> cs_barcode-ean13 AND ls_element-barcode <> cs_barcode-qr
        AND ls_element-barcode <> cs_barcode-datamatrix.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the barcode type "{ type }" is none of CODE128, GS1_128, EAN13, QR, DATAMATRIX|.
    ENDIF.
    IF ls_element-barcode = cs_barcode-qr.
      " without blanks, as the copy reads it
      ls_element-ecc = to_upper( condense( ecc ) ).
    ENDIF.

    " the data of a template holds placeholders: checked when it is filled
    IF mv_template = abap_false.
      check_barcode_data( CHANGING element = ls_element ).
    ENDIF.

    " the module: 0.25 mm for the bars of a linear code, 0.5 mm for the
    " squares of a matrix code; 1 to 10 dots but for a Data Matrix, whose
    " modules the printer takes as large as the label
    IF ls_element-module IS INITIAL.
      IF ls_element-barcode = cs_barcode-qr OR ls_element-barcode = cs_barcode-datamatrix.
        ls_element-module = '0.5'.
        " at 24 dots per millimetre that would be 12 dots: 10 for a QR code
        IF ls_element-barcode = cs_barcode-qr AND dots( mm         = ls_element-module
                                                        resolution = ms_label-resolution ) > 10.
          ls_element-module = 10 / ms_label-resolution.
        ENDIF.
      ELSE.
        ls_element-module = '0.25'.
      ENDIF.
    ENDIF.
    check_dots( mm   = ls_element-module
                min  = 1
                what = `the module of a barcode` ).
    IF ls_element-barcode <> cs_barcode-datamatrix AND dots( mm         = ls_element-module
                                                             resolution = ms_label-resolution ) > 10.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the module of a barcode is more than 10 dots|.
    ENDIF.
    check_dots( mm   = ls_element-height
                min  = 1
                what = `the height of a barcode` ).

    INSERT ls_element INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD check_barcode_data.
        DATA temp20 TYPE zabapdoc_cl_adoc_label_ctx=>ty_t_gs1.
        DATA ls_gs1 LIKE LINE OF temp20.

    CASE element-barcode.
      WHEN cs_barcode-code128.
        " the copy reads data in parentheses as GS1 data
        IF strlen( element-text ) > 0 AND element-text(1) = `(`.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |Label: Code 128 data in parentheses is GS1 data - take the type { cs_barcode-gs1_128 }|.
        ENDIF.
        zabapdoc_cl_adoc_label_bcode=>code128( element-text ).
      WHEN cs_barcode-gs1_128.
        IF strlen( element-text ) = 0 OR element-text(1) <> `(`.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |Label: GS1-128 takes GS1 data in parentheses, (00)34012345000000001|.
        ENDIF.
        zabapdoc_cl_adoc_label_bcode=>code128( element-text ).
        " the values as well: their lengths, digits, dates and, with those the
        " barcode adds, their check digits
        temp20 = zabapdoc_cl_adoc_label_ctx=>barcode_gs1_parse( gs1_text( element-text ) ).
        LOOP AT temp20 INTO ls_gs1.
          check_gs1_characters( ai  = ls_gs1-ai
                                val = ls_gs1-value ).
        ENDLOOP.
      WHEN cs_barcode-ean13.
        " 12 digits, or 13 with the right check digit
        element-text = condense( element-text ).
        zabapdoc_cl_adoc_label_bcode=>ean13( element-text ).
      WHEN cs_barcode-qr.
        " the printer draws a QR code always upright
        IF element-orientation <> cs_orientation-normal.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = `Label: a QR code is printed upright only - orientation N`.
        ENDIF.
        zabapdoc_cl_adoc_label_bcode=>qr( val = element-text
                                          ecc = element-ecc ).
      WHEN cs_barcode-datamatrix.
        zabapdoc_cl_adoc_label_bcode=>datamatrix( element-text ).
    ENDCASE.

  ENDMETHOD.

  METHOD check_gs1_characters.

    " the character set of the element strings (set 82): no blank, no # $ @ [ ] ^
    " { | } ~, no letter with an accent
    CONSTANTS lc_set82 TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789!"%&'()*+,-./:;<=>?_`.

    " the identifier of a component or a part takes # as well
    DATA lv_allowed LIKE lc_set82.
      DATA lv_char TYPE string.
    lv_allowed = lc_set82.
    IF ai = `8010`.
      lv_allowed = lv_allowed && `#`.
    ENDIF.
    DO strlen( val ) TIMES.
      lv_char = substring( val = val
                                 off = sy-index - 1
                                 len = 1 ).
      IF find( val = lv_allowed
               sub = lv_char ) < 0.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |Label: GS1 has no character "{ lv_char }" in the value of ({ ai }): { val }|.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD image.
    DATA temp21 TYPE zabapdoc_cl_adoc_label=>ty_s_element.

    check_position( x = x
                    y = y ).
    zabapdoc_cl_adoc_label_image=>check( rows ).

    CLEAR temp21.
    temp21-kind = cs_kind-image.
    temp21-x = x.
    temp21-y = y.
    temp21-t_row = rows.
    INSERT temp21 INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD gs1_text.

    result = zabapdoc_cl_adoc_label_bcode=>gs1_text( data ).

  ENDMETHOD.

  METHOD text_block.
    DATA lv_align TYPE string.
    DATA lv_text TYPE string.
    DATA lv_index TYPE i.
    FIELD-SYMBOLS <ls_element> TYPE zabapdoc_cl_adoc_label=>ty_s_element.

    IF max_lines < 1 OR max_lines > 9999.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: { max_lines } lines - a text block has 1 to 9999|.
    ENDIF.
    lv_align = to_upper( align ).
    IF lv_align <> cs_align-left AND lv_align <> cs_align-center
        AND lv_align <> cs_align-right AND lv_align <> cs_align-justified.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the alignment "{ align }" is none of L, C, R, J|.
    ENDIF.
    check_dots( mm   = block_width
                min  = 1
                what = `the width of a text block` ).
    IF dots( mm         = block_width
             resolution = ms_label-resolution ) > 9999 OR abs( dots( mm         = spacing
                                                                     resolution = ms_label-resolution ) ) > 9999.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Label: a text block is wider or spaced more than 9999 dots`.
    ENDIF.

    " a line break of two characters is one line feed, as is a carriage
    " return alone; a tab is a blank
    lv_text = replace( val  = |{ text }|
                             sub  = |\r\n|
                             with = |\n|
                             occ  = 0 ).
    text( x           = x
          y           = y
          height      = height
          text        = translate( val  = lv_text
                                   from = |\r\t|
                                   to   = |\n | )
          width       = width
          orientation = orientation
          font        = font
          reverse     = reverse ).
    " the text just added becomes a block
    lv_index = lines( ms_label-t_element ).
    READ TABLE ms_label-t_element INDEX lv_index ASSIGNING <ls_element>.
    <ls_element>-block_width = block_width.
    <ls_element>-max_lines   = max_lines.
    <ls_element>-align       = lv_align.
    <ls_element>-spacing     = spacing.
    result = me.

  ENDMETHOD.

  METHOD font_dots.

    DATA lv_height TYPE i.
    DATA lv_width  TYPE i.
    DATA lv_gap    TYPE i.
    DATA lv_times TYPE i.

    result-height = dots( mm         = element-height
                          resolution = resolution ).
    result-width = dots( mm         = element-width
                         resolution = resolution ).
    IF element-font IS INITIAL OR element-font = cs_font-scalable.
      RETURN.
    ENDIF.

    matrix( EXPORTING font       = element-font
                      resolution = resolution
            IMPORTING height     = lv_height
                      width      = lv_width
                      gap        = lv_gap ).
    lv_times = multiple( size = result-height
                               base = lv_height ).
    result-height = lv_times * lv_height.
    IF element-width IS NOT INITIAL.
      lv_times = multiple( size = result-width
                           base = lv_width ).
    ENDIF.
    result-width = lv_times * lv_width.
    result-advance = lv_times * ( lv_width + lv_gap ).

  ENDMETHOD.

  METHOD matrix.

    " height x width in dots and the gap between two characters: the same at
    " every resolution but for E and H
    CASE font.
      WHEN cs_font-a.
        height = 9.
        width = 5.
        gap = 1.
      WHEN cs_font-b.
        height = 11.
        width = 7.
        gap = 2.
      WHEN cs_font-c OR cs_font-d.
        height = 18.
        width = 10.
        gap = 2.
      WHEN cs_font-e.
        IF resolution = cs_resolution-dpmm8.
          height = 28.
          width = 15.
          gap = 5.
        ELSE.
          height = 42.
          width = 20.
          gap = 8.
        ENDIF.
      WHEN cs_font-f.
        height = 26.
        width = 13.
        gap = 3.
      WHEN cs_font-g.
        height = 60.
        width = 40.
        gap = 8.
      WHEN cs_font-h.
        IF resolution = cs_resolution-dpmm8.
          height = 21.
          width = 13.
          gap = 6.
        ELSE.
          height = 34.
          width = 22.
          gap = 8.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD multiple.

    " rounded half up, 1 to 10
    result = ( 2 * size + base ) DIV ( 2 * base ).
    result = nmax( val1 = 1
                   val2 = nmin( val1 = 10
                                val2 = result ) ).

  ENDMETHOD.

  METHOD check_position.

    IF x < 0 OR y < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the position { x }, { y } mm is outside of the label|.
    ENDIF.
    dots( mm         = x
          resolution = ms_label-resolution ).
    dots( mm         = y
          resolution = ms_label-resolution ).

  ENDMETHOD.

  METHOD check_orientation.

    result = to_upper( val ).
    IF result <> cs_orientation-normal AND result <> cs_orientation-rotated
        AND result <> cs_orientation-inverted AND result <> cs_orientation-bottom_up.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the orientation "{ val }" is none of N, R, I, B|.
    ENDIF.

  ENDMETHOD.

  METHOD check_color.

    result = to_upper( val ).
    IF result <> cs_color-black AND result <> cs_color-white.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: the colour "{ val }" is none of B, W|.
    ENDIF.

  ENDMETHOD.

  METHOD check_dots.

    DATA lv_dots TYPE i.
    lv_dots = dots( mm         = mm
                          resolution = ms_label-resolution ).
    IF lv_dots < min.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: { what } is { lv_dots } dots, the printer needs { min } at least|.
    ENDIF.

  ENDMETHOD.

  METHOD copies.

    IF val < 1 OR val > 99999999.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Label: { val } copies - 1 to 99,999,999|.
    ENDIF.
    ms_label-copies = val.
    result = me.

  ENDMETHOD.

  METHOD get.

    result = ms_label.

  ENDMETHOD.

  METHOD render.

    check_filled( ).
    result = zabapdoc_cl_adoc_label_render=>render( ms_label ).

  ENDMETHOD.

  METHOD preview.

    check_filled( ).
    result = zabapdoc_cl_adoc_label_svg=>svg( ms_label ).

  ENDMETHOD.

  METHOD mobile_text.

    CONSTANTS lc_characters TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789 .,:()/+-_`.
    DATA lv_height TYPE i.
    DATA ls_element LIKE LINE OF ms_label-t_element.

    check_filled( ).
    IF ms_label-resolution <> cs_resolution-dpmm8 OR ms_label-t_element IS INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Mobile text needs an 8 dot/mm label with text`.
    ENDIF.

    " the session: offset, resolution, the height of the label, the quantity
    lv_height = dots( mm         = ms_label-height
                            resolution = ms_label-resolution ).
    result = |! 0 200 200 { lv_height } { nmax( val1 = 1
                                                val2 = ms_label-copies ) }\r\n|.
    LOOP AT ms_label-t_element INTO ls_element.
      IF ls_element-kind <> cs_kind-text OR ls_element-orientation <> cs_orientation-normal
          OR ls_element-reverse = abap_true OR ls_element-max_lines > 0
          OR ls_element-text IS INITIAL OR strlen( ls_element-text ) > 128
          OR ls_element-text CN lc_characters.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = `Mobile output requires simple upright Latin text`.
      ENDIF.
      result = result && |TEXT 0 0 { dots( mm         = ls_element-x
                                           resolution = ms_label-resolution ) } | &&
               |{ dots( mm         = ls_element-y
                        resolution = ms_label-resolution ) } { ls_element-text }\r\n|.
    ENDLOOP.
    result = |{ result }FORM\r\nPRINT\r\n|.

  ENDMETHOD.

ENDCLASS.
