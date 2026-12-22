CLASS zabapdoc_cl_adoc_label_demo DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A complete sample label to try the classes with: a shipping label of
    " 100 x 150 mm for a printer of 8 dots per millimetre, with every kind
    " of element - its sender and recipient, a logo as an image, the SSCC of
    " the pallet as GS1-128, a QR code, a Data Matrix, an EAN-13, a text in
    " reverse. Its data is made up.

    "! A shipping label with a GS1-128 SSCC. Pass the 17 digits before the check digit.
    CLASS-METHODS shipping
      IMPORTING
        resolution    TYPE i
        recipient     TYPE string
        address       TYPE string
        sscc          TYPE string
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! The sample label
    CLASS-METHODS label
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! The logo of the sample: a bitmap of 64 x 64 dots
    CLASS-METHODS logo
      RETURNING
        VALUE(result) TYPE string_table.

  PROTECTED SECTION.
  PRIVATE SECTION.

ENDCLASS.



CLASS zabapdoc_cl_adoc_label_demo IMPLEMENTATION.

  METHOD shipping.
    DATA lv_code TYPE string.
    DATA temp5 TYPE zabapdoc_cl_adoc_label=>ty_mm.

    IF strlen( sscc ) <> 17 OR sscc CN `0123456789`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error EXPORTING val = `SSCC needs 17 digits before the check digit`.
    ENDIF.
    lv_code = |(00){ sscc }|.
    result = zabapdoc_cl_adoc_label=>create( width = 100 height = 150 resolution = resolution ).
    result->box( x = 2 y = 2 width = 96 height = 146 thickness = '0.5' ).
    result->text( x = 6 y = 8 height = 3 text = `SHIP TO` ).
    result->text_block( x = 6 y = 18 block_width = 88 max_lines = 2 height = 6 text = recipient ).
    result->text_block( x = 6 y = 40 block_width = 88 max_lines = 4 height = 4 text = address ).
    result->line( x1 = 2 y1 = 76 x2 = 98 y2 = 76 thickness = '0.5' ).
    result->text( x = 6 y = 84 height = 4 text = `SSCC` ).
    IF resolution = 24.
      temp5 = '0.417'.
    ELSE.
      temp5 = '0.5'.
    ENDIF.
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128 x = 11 y = 94
                     height = 32 data = lv_code
                     module = temp5 ).
    result->text( x = 12 y = 132 height = 4 text = zabapdoc_cl_adoc_label=>gs1_text( lv_code ) ).

  ENDMETHOD.

  METHOD label.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                              height     = 150
                                              resolution = zabapdoc_cl_adoc_label=>cs_resolution-dpmm8 ).

    " the frame, the sender with its logo
    result->box( x = 2 y = 2 width = 96 height = 146 thickness = '0.5' rounding = 1 ).
    result->image( x = 5 y = 5 rows = logo( ) ).
    result->text( x = 16 y = 5 height = 6 text = `ACME GmbH` ).
    result->text_block( x = 16 y = 12 block_width = 50 max_lines = 2 height = '2.5'
                        text = `Industriestraße 5, 12345 Example City` ).
    result->ellipse( x = 80 y = 5 width = 14 height = 14 thickness = 1 ).
    result->text( x = 83 y = 10 height = 4 text = `A1` ).
    result->line( x1 = 2 y1 = 22 x2 = 98 y2 = 22 thickness = '0.5' ).

    " the recipient
    result->text( x = 5 y = 25 height = 3 text = `TO` ).
    result->text_block( x = 5 y = 30 block_width = 88 max_lines = 3 height = 5
                        text = |Example AG\nMüllerstraße 1\n54321 Sample Town| ).
    result->line( x1 = 2 y1 = 50 x2 = 98 y2 = 50 thickness = '0.5' ).

    " the order: a QR code and the article as EAN-13
    result->text( x = 5 y = 53 height = 3 text = `ORDER` ).
    result->text( x = 5 y = 58 height = 5 text = `4500012345` ).
    result->text( x = 5 y = 65 height = '2.25' font = zabapdoc_cl_adoc_label=>cs_font-a
                  text = `12 x Pump P-200, batch LOT42` ).
    result->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                     x        = 5
                     y        = 70
                     height   = 12
                     module   = '0.33'
                     data     = `400638133393`
                     readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                     x    = 72
                     y    = 53
                     ecc  = `M`
                     data = `https://example.com/o/4500012345` ).
    result->line( x1 = 2 y1 = 90 x2 = 98 y2 = 90 thickness = '0.5' ).

    " the pallet: its SSCC as GS1-128 with its text, a Data Matrix, a note
    " in reverse
    result->text( x = 5 y = 93 height = 3 text = `SSCC` ).
    result->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                     x        = 8
                     y        = 98
                     height   = 25
                     module   = '0.375'
                     data     = `(00)34012345000000001`
                     readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
    result->box( x = 5 y = 132 width = 60 height = 12 thickness = 6 ).
    result->text( x = 8 y = 135 height = 6 text = `KEEP DRY` reverse = abap_true ).
    result->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                     x           = 74
                     y           = 128
                     module      = '0.75'
                     data        = `4500012345/LOT42`
                     orientation = zabapdoc_cl_adoc_label=>cs_orientation-normal ).

  ENDMETHOD.

  METHOD logo.

    DATA lv_row TYPE string.
      DATA lv_y TYPE i.
        DATA lv_x TYPE i.
        DATA lv_distance TYPE i.

    " a ring with a filled square in it
    DO 64 TIMES.
      lv_y = sy-index - 1.
      CLEAR lv_row.
      DO 64 TIMES.
        lv_x = sy-index - 1.
        lv_distance = ( lv_x - 32 ) * ( lv_x - 32 ) + ( lv_y - 32 ) * ( lv_y - 32 ).
        IF ( lv_distance <= 900 AND lv_distance >= 625 ) OR ( lv_x BETWEEN 24 AND 40 AND lv_y BETWEEN 24 AND 40 ).
          lv_row = lv_row && `1`.
        ELSE.
          lv_row = lv_row && `0`.
        ENDIF.
      ENDDO.
      INSERT lv_row INTO TABLE result.
    ENDDO.

  ENDMETHOD.

ENDCLASS.
