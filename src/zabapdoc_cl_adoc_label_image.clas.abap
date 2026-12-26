CLASS zabapdoc_cl_adoc_label_image DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A monochrome bitmap for the printer: its rows from the top, one
    " character per dot, `1` black and `0` white - packed into bytes for a
    " graphic field, eight dots to a byte, the first dot in the highest bit;
    " a row is filled up to whole bytes with white.

    "! Raises unless the rows are a bitmap: at least one row, all of the
    "! same length, of the characters 0 and 1 only
    "! @parameter rows | the rows from the top
    CLASS-METHODS check
      IMPORTING
        !rows TYPE string_table.

    "! The number of bytes of a row: the width in dots, rounded up to eight
    "! @parameter rows | the rows from the top
    CLASS-METHODS bytes_per_row
      IMPORTING
        !rows         TYPE string_table
      RETURNING
        VALUE(result) TYPE i.

    "! The bitmap as hexadecimal digits, two per byte, row after row
    "! @parameter rows | the rows from the top
    CLASS-METHODS hex
      IMPORTING
        !rows         TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    "! The bitmap as hexadecimal digits in the compressed form of the
    "! printer language: a run of one digit as its count and the digit (G
    "! to Y for 1 to 19, g to z for 20 to 400 in steps of 20, added up), a
    "! comma for white to the end of a row, an exclamation mark for black
    "! to its end, a colon for a row that repeats the one before
    "! @parameter rows | the rows from the top
    CLASS-METHODS compress
      IMPORTING
        !rows         TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    "! The rows of a BMP file of one bit per pixel, uncompressed, stored
    "! bottom up or top down: a pixel of the darker of the two colours of
    "! the palette is black. Raises for anything else - another depth, a
    "! compression, an information header of less than 40 bytes, a file
    "! cut short
    "! @parameter bmp | the bytes of the file
    CLASS-METHODS from_bmp
      IMPORTING
        bmp           TYPE xstring
      RETURNING
        VALUE(result) TYPE string_table.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! 2 to the power of exp - ipow( ) needs 7.40, and the branch 702 is built from this source
    CLASS-METHODS pow2
      IMPORTING
        exp           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    TYPES ty_number TYPE p LENGTH 16 DECIMALS 0.

    CONSTANTS c_digits TYPE string VALUE `0123456789ABCDEF`.

    "! The count of a run as the letters of the compressed form
    CLASS-METHODS run_length
      IMPORTING
        val           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! An unsigned number of the file, little endian
    CLASS-METHODS number
      IMPORTING
        bmp           TYPE xstring
        off           TYPE i
        len           TYPE i
      RETURNING
        VALUE(result) TYPE ty_number.

    "! A byte of the file
    CLASS-METHODS byte
      IMPORTING
        bmp           TYPE xstring
        off           TYPE i
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.



CLASS zabapdoc_cl_adoc_label_image IMPLEMENTATION.

  METHOD compress.

    DATA lv_previous TYPE string.
    DATA lv_fill     TYPE string.
    DATA lv_index    TYPE i.

    DATA lv_digits TYPE i.
    DATA lv_hex TYPE string.
      DATA lv_row TYPE string.
      DATA lv_end LIKE lv_digits.
      DATA lv_last TYPE string.
        DATA lv_digit TYPE string.
        DATA lv_run TYPE i.
    lv_digits = bytes_per_row( rows ) * 2.
    lv_hex = hex( rows ).

    DO lines( rows ) TIMES.
      lv_row = substring( val = lv_hex
                                off = ( sy-index - 1 ) * lv_digits
                                len = lv_digits ).
      IF sy-index > 1 AND lv_row = lv_previous.
        result = result && `:`.
        CONTINUE.
      ENDIF.
      lv_previous = lv_row.

      " white or black to the end of the row: a comma, an exclamation mark
      lv_end = lv_digits.
      CLEAR lv_fill.
      lv_last = substring( val = lv_row
                                 off = lv_digits - 1
                                 len = 1 ).
      IF lv_last = `0` OR lv_last = `F`.
        WHILE lv_end > 0 AND substring( val = lv_row
                                        off = lv_end - 1
                                        len = 1 ) = lv_last.
          lv_end = lv_end - 1.
        ENDWHILE.
        IF lv_last = `0`.
          lv_fill = `,`.
        ELSE.
          lv_fill = `!`.
        ENDIF.
      ENDIF.

      " the rest in runs: a digit alone or twice as it is, more with a count
      lv_index = 0.
      WHILE lv_index < lv_end.
        lv_digit = substring( val = lv_row
                                    off = lv_index
                                    len = 1 ).
        lv_run = 1.
        WHILE lv_index + lv_run < lv_end AND substring( val = lv_row
                                                        off = lv_index + lv_run
                                                        len = 1 ) = lv_digit.
          lv_run = lv_run + 1.
        ENDWHILE.
        IF lv_run <= 2.
          DO lv_run TIMES.
            result = result && lv_digit.
          ENDDO.
        ELSE.
          result = result && run_length( lv_run ) && lv_digit.
        ENDIF.
        lv_index = lv_index + lv_run.
      ENDWHILE.
      result = result && lv_fill.
    ENDDO.

  ENDMETHOD.

  METHOD run_length.

    CONSTANTS lc_units TYPE string VALUE `GHIJKLMNOPQRSTUVWXY`.
    CONSTANTS lc_twenties TYPE string VALUE `ghijklmnopqrstuvwxyz`.

    DATA lv_rest LIKE val.
    lv_rest = val.
    WHILE lv_rest >= 400.
      result = result && `z`.
      lv_rest = lv_rest - 400.
    ENDWHILE.
    IF lv_rest >= 20.
      result = result && substring( val = lc_twenties
                                    off = lv_rest DIV 20 - 1
                                    len = 1 ).
    ENDIF.
    IF lv_rest MOD 20 > 0.
      result = result && substring( val = lc_units
                                    off = lv_rest MOD 20 - 1
                                    len = 1 ).
    ENDIF.

  ENDMETHOD.

  METHOD from_bmp.

    DATA lv_height TYPE ty_number.
    DATA lv_stride TYPE ty_number.
    DATA lv_row    TYPE string.
    DATA lv_stored TYPE i.
    DATA lv_black  TYPE i.
    DATA lv_data TYPE zabapdoc_cl_adoc_label_image=>ty_number.
    DATA lv_header TYPE zabapdoc_cl_adoc_label_image=>ty_number.
    DATA lv_width TYPE zabapdoc_cl_adoc_label_image=>ty_number.
    DATA lv_depth TYPE zabapdoc_cl_adoc_label_image=>ty_number.
    DATA lv_compression TYPE zabapdoc_cl_adoc_label_image=>ty_number.
    DATA lv_top_down TYPE abap_bool.
    DATA temp2 TYPE xsdboolean.
    DATA temp39 TYPE i.
    DATA lv_palette LIKE temp39.
    DATA lv_light0 TYPE i.
    DATA lv_light1 TYPE i.
    DATA temp40 TYPE i.
    DATA lv_rows LIKE temp40.
    DATA temp41 TYPE i.
    DATA lv_columns LIKE temp41.
      DATA lv_y TYPE i.
      DATA temp42 TYPE i.
      DATA lv_start LIKE temp42.
        DATA lv_x TYPE i.
        DATA lv_byte TYPE i.
        DATA lv_bit TYPE i.

    " the file header (14 bytes) and the information header (40 at least)
    IF xstrlen( bmp ) < 62 OR bmp(2) <> '424D'.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Image: this is no BMP file`.
    ENDIF.
    " the numbers stay packed until the file is known to hold what they
    " say: those of a broken one may be larger than an integer
    lv_data = number( bmp = bmp
                            off = 10
                            len = 4 ).
    lv_header = number( bmp = bmp
                              off = 14
                              len = 4 ).
    " a shorter header (the 12 bytes of OS/2) holds the fields elsewhere
    IF lv_header < 40.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Image: the BMP has an information header of { lv_header } bytes - 40 at least is read|.
    ENDIF.
    lv_width = number( bmp = bmp
                             off = 18
                             len = 4 ).
    lv_height = number( bmp = bmp
                        off = 22
                        len = 4 ).
    lv_depth = number( bmp = bmp
                             off = 28
                             len = 2 ).
    lv_compression = number( bmp = bmp
                                   off = 30
                                   len = 4 ).
    IF lv_depth <> 1 OR lv_compression <> 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |Image: the BMP has { lv_depth } bits per pixel, compression { lv_compression } - | &&
                |1 bit per pixel without compression is read|.
    ENDIF.

    " a negative height: the rows are stored from the top
    temp2 = boolc( lv_height >= 2147483648 ).
    lv_top_down = temp2.
    IF lv_top_down = abap_true.
      lv_height = 4294967296 - lv_height.
    ENDIF.
    IF lv_width <= 0 OR lv_height <= 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Image: the BMP has no pixels`.
    ENDIF.

    " the palette behind the headers, blue, green, red and a byte unused:
    " the darker colour is black
    IF xstrlen( bmp ) < 14 + lv_header + 8.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Image: the BMP has no palette`.
    ENDIF.
    temp39 = 14 + lv_header.
    lv_palette = temp39.
    lv_light0 = byte( bmp = bmp off = lv_palette ) + byte( bmp = bmp off = lv_palette + 1 )
                      + byte( bmp = bmp off = lv_palette + 2 ).
    lv_light1 = byte( bmp = bmp off = lv_palette + 4 ) + byte( bmp = bmp off = lv_palette + 5 )
                      + byte( bmp = bmp off = lv_palette + 6 ).
    IF lv_light1 < lv_light0.
      lv_black = 1.
    ENDIF.

    " a stored row has whole groups of four bytes
    lv_stride = ( lv_width + 31 ) DIV 32 * 4.
    IF xstrlen( bmp ) < lv_data + lv_stride * lv_height.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Image: the BMP is cut short`.
    ENDIF.

    temp40 = lv_height.
    lv_rows = temp40.
    temp41 = lv_width.
    lv_columns = temp41.
    DO lv_rows TIMES.
      lv_y = sy-index - 1.
      IF lv_top_down = abap_true.
        lv_stored = lv_y.
      ELSE.
        lv_stored = lv_rows - 1 - lv_y.
      ENDIF.
      temp42 = lv_data + lv_stored * lv_stride.
      lv_start = temp42.
      CLEAR lv_row.
      DO lv_columns TIMES.
        lv_x = sy-index - 1.
        lv_byte = byte( bmp = bmp
                              off = lv_start + lv_x DIV 8 ).
        " the first pixel in the highest bit
        lv_bit = lv_byte DIV pow2( 7 - lv_x MOD 8 ) MOD 2.
        IF lv_bit = lv_black.
          lv_row = lv_row && `1`.
        ELSE.
          lv_row = lv_row && `0`.
        ENDIF.
      ENDDO.
      INSERT lv_row INTO TABLE result.
    ENDDO.

  ENDMETHOD.

  METHOD number.

    DO len TIMES.
      result = result + byte( bmp = bmp
                              off = off + sy-index - 1 ) * pow2( 8 * ( sy-index - 1 ) ).
    ENDDO.

  ENDMETHOD.

  METHOD byte.

    DATA lv_byte TYPE x LENGTH 1.

    lv_byte = bmp+off(1).
    result = lv_byte.

  ENDMETHOD.

  METHOD check.
    DATA lv_width TYPE i.
    FIELD-SYMBOLS <temp1> LIKE LINE OF rows.
    DATA temp2 LIKE sy-tabix.
    DATA lv_row LIKE LINE OF rows.

    IF rows IS INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Image: there are no rows`.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE rows INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_width = strlen( <temp1> ).
    IF lv_width = 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `Image: the rows are empty`.
    ENDIF.
    LOOP AT rows INTO lv_row.
      IF strlen( lv_row ) <> lv_width.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |Image: row { sy-tabix } has { strlen( lv_row ) } dots, the first { lv_width }|.
      ENDIF.
      IF lv_row CN `01`.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |Image: row { sy-tabix } holds other characters than 0 and 1|.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD bytes_per_row.
    FIELD-SYMBOLS <temp43> LIKE LINE OF rows.
    DATA temp44 LIKE sy-tabix.

    IF rows IS INITIAL.
      RETURN.
    ENDIF.
    temp44 = sy-tabix.
    READ TABLE rows INDEX 1 ASSIGNING <temp43>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = ( strlen( <temp43> ) + 7 ) DIV 8.

  ENDMETHOD.

  METHOD hex.

    DATA lv_value TYPE i.

    DATA lv_dots TYPE i.
    DATA lv_row LIKE LINE OF rows.
        DATA lv_offset TYPE i.
    lv_dots = bytes_per_row( rows ) * 8.
    LOOP AT rows INTO lv_row.
      " white up to whole bytes, then four dots to a digit
      WHILE strlen( lv_row ) < lv_dots.
        lv_row = lv_row && `0`.
      ENDWHILE.
      DO lv_dots DIV 4 TIMES.
        lv_offset = ( sy-index - 1 ) * 4.
        lv_value = 0.
        DO 4 TIMES.
          lv_value = lv_value * 2.
          IF substring( val = lv_row
                        off = lv_offset + sy-index - 1
                        len = 1 ) = `1`.
            lv_value = lv_value + 1.
          ENDIF.
        ENDDO.
        result = result && substring( val = c_digits
                                      off = lv_value
                                      len = 1 ).
      ENDDO.
    ENDLOOP.

  ENDMETHOD.

  METHOD pow2.
    result = 1.
    DO exp TIMES.
      result = result * 2.
    ENDDO.
  ENDMETHOD.

ENDCLASS.
