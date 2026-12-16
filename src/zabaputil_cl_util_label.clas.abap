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

  METHOD get.

    result = ms_label.

  ENDMETHOD.

  METHOD render.

    result = zabaputil_cl_util_label_render=>render( ms_label ).

  ENDMETHOD.

ENDCLASS.
