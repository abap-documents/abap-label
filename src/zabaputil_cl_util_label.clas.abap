CLASS zabaputil_cl_util_label DEFINITION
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

    "! The kinds of element
    CONSTANTS:
      BEGIN OF cs_kind,
        text    TYPE string VALUE `TEXT`,
        box     TYPE string VALUE `BOX`,
        line    TYPE string VALUE `LINE`,
        barcode TYPE string VALUE `BARCODE`,
      END OF cs_kind.

    "! The orientations of a field: normal, rotated by 90 degrees
    "! clockwise, inverted by 180 degrees, read from the bottom up
    CONSTANTS:
      BEGIN OF cs_orientation,
        normal    TYPE string VALUE `N`,
        rotated   TYPE string VALUE `R`,
        inverted  TYPE string VALUE `I`,
        bottom_up TYPE string VALUE `B`,
      END OF cs_orientation.

    "! The barcodes
    CONSTANTS:
      BEGIN OF cs_barcode,
        code128    TYPE string VALUE `CODE128`,
        gs1_128    TYPE string VALUE `GS1_128`,
        ean13      TYPE string VALUE `EAN13`,
        qr         TYPE string VALUE `QR`,
        datamatrix TYPE string VALUE `DATAMATRIX`,
      END OF cs_barcode.

    "! The resolutions of the printers, in dots per millimetre
    CONSTANTS:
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
        "! of a box its width, of a text the width of its characters
        width       TYPE ty_mm,
        "! of a box its height, of a text the height of its characters,
        "! of a linear barcode the height of its bars
        height      TYPE ty_mm,
        "! the thickness of a frame or a line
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
      END OF ty_s_element.
    TYPES ty_t_element TYPE STANDARD TABLE OF ty_s_element WITH EMPTY KEY.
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
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

    "! A length in dots of the printer, rounded half away from zero
    "! @parameter mm         | the length in millimetres
    "! @parameter resolution | dots per millimetre
    CLASS-METHODS dots
      IMPORTING
        mm            TYPE ty_mm
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! One line of text in the scalable font of the printer. Raises for a
    "! position left of or above the label, for characters lower or
    "! narrower than the printer draws (10 dots) and for an unknown
    "! orientation
    "! @parameter x           | the left edge of the field, in millimetres
    "! @parameter y           | the top edge of the field, in millimetres
    "! @parameter height      | the height of the characters, in millimetres
    "! @parameter text        | the text
    "! @parameter width       | the width of the characters; initial: the height
    "! @parameter orientation | one of cs_orientation, normal by default
    METHODS text
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        height        TYPE ty_mm
        !text         TYPE clike
        width         TYPE ty_mm OPTIONAL
        orientation   TYPE clike DEFAULT cs_orientation-normal
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

    "! A box: a frame of a thickness, filled when the thickness reaches
    "! half of its shorter side; its corners rounded from 0 (none) to 8
    "! (as round as the shorter side allows). Raises for a size that is not
    "! positive and for a rounding outside of 0 to 8
    "! @parameter x         | the left edge, in millimetres
    "! @parameter y         | the top edge, in millimetres
    "! @parameter width     | the width, in millimetres
    "! @parameter height    | the height, in millimetres
    "! @parameter thickness | the thickness of the frame; one dot at least
    "! @parameter rounding  | 0 to 8
    METHODS box
      IMPORTING
        x             TYPE ty_mm
        y             TYPE ty_mm
        width         TYPE ty_mm
        height        TYPE ty_mm
        thickness     TYPE ty_mm OPTIONAL
        rounding      TYPE i DEFAULT 0
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

    "! A line from one point to another. A horizontal line lies below its
    "! points, a vertical one right of them; any other is drawn as a
    "! diagonal in the box of both points
    "! @parameter x1        | the first point, in millimetres
    "! @parameter y1        | the first point, in millimetres
    "! @parameter x2        | the second point, in millimetres
    "! @parameter y2        | the second point, in millimetres
    "! @parameter thickness | the thickness; one dot at least
    METHODS line
      IMPORTING
        x1            TYPE ty_mm
        y1            TYPE ty_mm
        x2            TYPE ty_mm
        y2            TYPE ty_mm
        thickness     TYPE ty_mm OPTIONAL
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

    "! The model of the label
    METHODS get
      RETURNING
        VALUE(result) TYPE ty_s_label.

    "! The label in the printer language, one command per line
    METHODS render
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    DATA ms_label TYPE ty_s_label.

    "! Raises for a position left of or above the label
    METHODS check_position
      IMPORTING
        x TYPE ty_mm
        y TYPE ty_mm.

    "! The orientation in upper case; raises for one not in cs_orientation
    CLASS-METHODS check_orientation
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



CLASS zabaputil_cl_util_label IMPLEMENTATION.

  METHOD create.

    IF width <= 0 OR height <= 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the size { width } x { height } mm is not positive|.
    ENDIF.
    IF resolution <> cs_resolution-dpmm8 AND resolution <> cs_resolution-dpmm12 AND resolution <> cs_resolution-dpmm24.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the resolution { resolution } is none of 8, 12, 24 dots per millimetre|.
    ENDIF.

    result = NEW #( ).
    result->ms_label-width      = width.
    result->ms_label-height     = height.
    result->ms_label-resolution = resolution.

  ENDMETHOD.

  METHOD dots.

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

    INSERT ls_element INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD box.

    check_position( x = x
                    y = y ).
    IF width <= 0 OR height <= 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the size { width } x { height } mm of a box is not positive|.
    ENDIF.
    IF rounding < 0 OR rounding > 8.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the rounding { rounding } of a box is not one of 0 to 8|.
    ENDIF.
    IF thickness < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the thickness { thickness } mm is negative|.
    ENDIF.

    INSERT VALUE #( kind      = cs_kind-box
                    x         = x
                    y         = y
                    width     = width
                    height    = height
                    thickness = thickness
                    rounding  = rounding ) INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD line.

    check_position( x = x1
                    y = y1 ).
    check_position( x = x2
                    y = y2 ).
    IF thickness < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the thickness { thickness } mm is negative|.
    ENDIF.

    INSERT VALUE #( kind      = cs_kind-line
                    x         = x1
                    y         = y1
                    x2        = x2
                    y2        = y2
                    thickness = thickness ) INTO TABLE ms_label-t_element.
    result = me.

  ENDMETHOD.

  METHOD check_position.

    IF x < 0 OR y < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the position { x }, { y } mm is outside of the label|.
    ENDIF.

  ENDMETHOD.

  METHOD check_orientation.

    result = to_upper( val ).
    IF result <> cs_orientation-normal AND result <> cs_orientation-rotated
        AND result <> cs_orientation-inverted AND result <> cs_orientation-bottom_up.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: the orientation "{ val }" is none of N, R, I, B|.
    ENDIF.

  ENDMETHOD.

  METHOD check_dots.

    DATA(lv_dots) = dots( mm         = mm
                          resolution = ms_label-resolution ).
    IF lv_dots < min.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = |Label: { what } is { lv_dots } dots, the printer needs { min } at least|.
    ENDIF.

  ENDMETHOD.

  METHOD get.

    result = ms_label.

  ENDMETHOD.

  METHOD render.

    result = zabaputil_cl_util_label_render=>render( ms_label ).

  ENDMETHOD.

ENDCLASS.
