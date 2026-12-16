CLASS zabaputil_cl_util_label_image DEFINITION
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

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS c_digits TYPE string VALUE `0123456789ABCDEF`.

ENDCLASS.



CLASS zabaputil_cl_util_label_image IMPLEMENTATION.

  METHOD check.

    IF rows IS INITIAL.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = `Image: there are no rows`.
    ENDIF.
    DATA(lv_width) = strlen( rows[ 1 ] ).
    IF lv_width = 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
        EXPORTING
          val = `Image: the rows are empty`.
    ENDIF.
    LOOP AT rows INTO DATA(lv_row).
      IF strlen( lv_row ) <> lv_width.
        RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
          EXPORTING
            val = |Image: row { sy-tabix } has { strlen( lv_row ) } dots, the first { lv_width }|.
      ENDIF.
      IF lv_row CN `01`.
        RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
          EXPORTING
            val = |Image: row { sy-tabix } holds other characters than 0 and 1|.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD bytes_per_row.

    IF rows IS INITIAL.
      RETURN.
    ENDIF.
    result = ( strlen( rows[ 1 ] ) + 7 ) DIV 8.

  ENDMETHOD.

  METHOD hex.

    DATA lv_value TYPE i.

    DATA(lv_dots) = bytes_per_row( rows ) * 8.
    LOOP AT rows INTO DATA(lv_row).
      " white up to whole bytes, then four dots to a digit
      WHILE strlen( lv_row ) < lv_dots.
        lv_row = lv_row && `0`.
      ENDWHILE.
      DO lv_dots DIV 4 TIMES.
        DATA(lv_offset) = ( sy-index - 1 ) * 4.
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

ENDCLASS.
