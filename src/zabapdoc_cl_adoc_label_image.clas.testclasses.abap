CLASS ltcl_image DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS hex_frame FOR TESTING.
    METHODS hex_whole_bytes FOR TESTING.
    METHODS bytes_per_row FOR TESTING.
    METHODS refused FOR TESTING.
    METHODS bmp_bottom_up FOR TESTING.
    METHODS bmp_top_down FOR TESTING.
    METHODS bmp_refused FOR TESTING.
    METHODS bmp_numbers_too_large FOR TESTING.
    METHODS compress_forms FOR TESTING.
    METHODS compress_counts FOR TESTING.
    METHODS compress_same_dots FOR TESTING.

    "! The hexadecimal digits of the compressed form, written out again -
    "! as the printer reads it
    CLASS-METHODS decompress
      IMPORTING
        val           TYPE string
        digits        TYPE i
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS ltcl_image IMPLEMENTATION.

  METHOD hex_frame.

    " ten dots wide: two bytes a row, the last six dots white
    DATA temp1 TYPE string_table.
    DATA lt_row LIKE temp1.
    CLEAR temp1.
    INSERT `1111111111` INTO TABLE temp1.
    INSERT `1000000001` INTO TABLE temp1.
    INSERT `1111111111` INTO TABLE temp1.
    lt_row = temp1.

    cl_abap_unit_assert=>assert_equals( exp = `FFC08040FFC0`
                                        act = zabapdoc_cl_adoc_label_image=>hex( lt_row ) ).

  ENDMETHOD.

  METHOD hex_whole_bytes.

    DATA temp3 TYPE string_table.
    DATA lt_row LIKE temp3.
    CLEAR temp3.
    INSERT `0101101000001111` INTO TABLE temp3.
    lt_row = temp3.

    cl_abap_unit_assert=>assert_equals( exp = `5A0F`
                                        act = zabapdoc_cl_adoc_label_image=>hex( lt_row ) ).

  ENDMETHOD.

  METHOD bytes_per_row.

    DATA temp5 TYPE string_table.
    DATA temp7 TYPE string_table.
    DATA temp9 TYPE string_table.
    CLEAR temp5.
    INSERT `1` INTO TABLE temp5.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabapdoc_cl_adoc_label_image=>bytes_per_row( temp5 ) ).
    CLEAR temp7.
    INSERT `11110000` INTO TABLE temp7.
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabapdoc_cl_adoc_label_image=>bytes_per_row( temp7 ) ).
    CLEAR temp9.
    INSERT `111100001` INTO TABLE temp9.
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabapdoc_cl_adoc_label_image=>bytes_per_row( temp9 ) ).

  ENDMETHOD.

  METHOD bmp_bottom_up.

    " 10 x 3 pixels stored from the bottom, black the first colour of the
    " palette: a black pixel is a bit 0
    DATA temp11 TYPE xstring.
    DATA lv_bmp LIKE temp11.
    DATA temp12 TYPE string_table.
    temp11 = `424D4A000000000000003E000000280000000A000000030000000100010000000000` &&
`0C000000130B0000130B0000020000000000000000000000FFFFFF009FC000007F80` &&
`000000000000`.
    lv_bmp = temp11.

    CLEAR temp12.
    INSERT `1111111111` INTO TABLE temp12.
    INSERT `1000000001` INTO TABLE temp12.
    INSERT `0110000000` INTO TABLE temp12.
    cl_abap_unit_assert=>assert_equals( exp = temp12
                                        act = zabapdoc_cl_adoc_label_image=>from_bmp( lv_bmp ) ).

  ENDMETHOD.

  METHOD bmp_top_down.

    " the same pixels stored from the top (a negative height), black the
    " second colour of the palette
    DATA temp14 TYPE xstring.
    DATA lv_bmp LIKE temp14.
    DATA temp15 TYPE string_table.
    temp14 = `424D4A000000000000003E000000280000000A000000FDFFFFFF0100010000000000` &&
`0C000000130B0000130B00000200000000000000FFFFFF0000000000FFC000008040` &&
`000060000000`.
    lv_bmp = temp14.

    CLEAR temp15.
    INSERT `1111111111` INTO TABLE temp15.
    INSERT `1000000001` INTO TABLE temp15.
    INSERT `0110000000` INTO TABLE temp15.
    cl_abap_unit_assert=>assert_equals( exp = temp15
                                        act = zabapdoc_cl_adoc_label_image=>from_bmp( lv_bmp ) ).

  ENDMETHOD.

  METHOD bmp_refused.
        DATA temp17 TYPE xstring.
        DATA temp18 TYPE xstring.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.
        DATA temp19 TYPE xstring.
        DATA temp20 TYPE xstring.

    " no BMP; 24 bits per pixel; an information header of 12 bytes; cut short
    TRY.
        temp17 = `89504E470D0A1A0A`.
        zabapdoc_cl_adoc_label_image=>from_bmp( temp17 ).
        cl_abap_unit_assert=>fail( `a PNG` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        temp18 = `424D4A000000000000003E000000280000000A000000030000000100180000000000` &&
`0C000000130B0000130B0000020000000000000000000000FFFFFF009FC000007F80` &&
`000000000000`.
        zabapdoc_cl_adoc_label_image=>from_bmp(
            temp18 ).
        cl_abap_unit_assert=>fail( `24 bits per pixel` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*24 bits per pixel*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        temp19 = `424D4A000000000000003E0000000C0000000A000000030000000100010000000000` &&
`0C000000130B0000130B0000020000000000000000000000FFFFFF009FC000007F80` &&
`000000000000`.
        zabapdoc_cl_adoc_label_image=>from_bmp(
            temp19 ).
        cl_abap_unit_assert=>fail( `an information header of 12 bytes` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*header of 12 bytes*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        temp20 = `424D4A000000000000003E000000280000000A000000030000000100010000000000` &&
`0C000000130B0000130B0000020000000000000000000000FFFFFF009FC0`.
        zabapdoc_cl_adoc_label_image=>from_bmp(
            temp20 ).
        cl_abap_unit_assert=>fail( `cut short` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD bmp_numbers_too_large.

    " numbers of a broken file that no integer holds: the offset of the
    " pixels, the size of the header, the width, the height
    DATA temp21 TYPE string_table.
    DATA lt_bmp LIKE temp21.
    DATA lv_bmp LIKE LINE OF lt_bmp.
      DATA lv_row LIKE sy-tabix.
          DATA temp23 TYPE xstring.
          DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.
    CLEAR temp21.
    INSERT `424D4A00000000000000FFFFFFFF280000000A0000000300000001000100` INTO TABLE temp21.
    INSERT `424D4A000000000000003E000000FFFFFFFF0A0000000300000001000100` INTO TABLE temp21.
    INSERT `424D4A000000000000003E00000028000000FFFFFFFF0300000001000100` INTO TABLE temp21.
    INSERT `424D4A000000000000003E000000280000000A0000000000008001000100` INTO TABLE temp21.
    INSERT `424D4A000000000000003E00000028000000FFFFFF7FFFFFFF7F01000100` INTO TABLE temp21.
    lt_bmp = temp21.

    LOOP AT lt_bmp INTO lv_bmp.
      lv_row = sy-tabix.
      TRY.
          temp23 = lv_bmp && `000000000C000000130B0000130B00000200000000000000` &&
`00000000FFFFFF009FC000007F80000000000000`.
          zabapdoc_cl_adoc_label_image=>from_bmp(
              temp23 ).
          cl_abap_unit_assert=>fail( |file { lv_row }| ).
        CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
          cl_abap_unit_assert=>assert_char_cp( exp = `Image: *`
                                               act = lx_error->get_text( ) ).
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD decompress.

    DATA lv_count    TYPE i.
    DATA lv_row      TYPE string.
    DATA lv_previous TYPE string.
      DATA lv_char TYPE string.
      DATA lv_unit TYPE i.
      DATA lv_twenty TYPE i.

    DO strlen( val ) TIMES.
      lv_char = substring( val = val
                                 off = sy-index - 1
                                 len = 1 ).
      lv_unit = find( val = `GHIJKLMNOPQRSTUVWXY`
                            sub = lv_char ).
      lv_twenty = find( val = `ghijklmnopqrstuvwxyz`
                              sub = lv_char ).
      IF lv_unit >= 0.
        lv_count = lv_count + lv_unit + 1.
      ELSEIF lv_twenty >= 0.
        lv_count = lv_count + ( lv_twenty + 1 ) * 20.
      ELSEIF lv_char = `:`.
        result = result && lv_previous.
      ELSE.
        CASE lv_char.
          WHEN `,`.
            WHILE strlen( lv_row ) < digits.
              lv_row = lv_row && `0`.
            ENDWHILE.
          WHEN `!`.
            WHILE strlen( lv_row ) < digits.
              lv_row = lv_row && `F`.
            ENDWHILE.
          WHEN OTHERS.
            DO nmax( val1 = lv_count
                     val2 = 1 ) TIMES.
              lv_row = lv_row && lv_char.
            ENDDO.
        ENDCASE.
        lv_count = 0.
        IF strlen( lv_row ) = digits.
          result = result && lv_row.
          lv_previous = lv_row.
          CLEAR lv_row.
        ENDIF.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD compress_forms.

    " a row white to its end, black to its end, all white, a repeated row
    DATA temp24 TYPE string_table.
    DATA lt_row LIKE temp24.
    CLEAR temp24.
    INSERT `1111111111` INTO TABLE temp24.
    INSERT `0000000011111111` INTO TABLE temp24.
    INSERT `0000000000000000` INTO TABLE temp24.
    INSERT `0000000000000000` INTO TABLE temp24.
    INSERT `1111000011110000` INTO TABLE temp24.
    lt_row = temp24.

    cl_abap_unit_assert=>assert_equals( exp = `FFC,00!,:F0F,`
                                        act = zabapdoc_cl_adoc_label_image=>compress( lt_row ) ).

  ENDMETHOD.

  METHOD compress_counts.

    " 800 dots of a pattern 0101: 200 digits 5 - p (200); 327 digits A in
    " a row of 1310 dots: v (320) and M (7), the rest white
    DATA lv_row TYPE string.
    DATA temp26 TYPE string_table.
    DATA temp28 TYPE string_table.
    DATA temp30 TYPE string_table.

    DO 200 TIMES.
      lv_row = lv_row && `0101`.
    ENDDO.
    CLEAR temp26.
    INSERT lv_row INTO TABLE temp26.
    cl_abap_unit_assert=>assert_equals( exp = `p5`
                                        act = zabapdoc_cl_adoc_label_image=>compress( temp26 ) ).

    CLEAR lv_row.
    DO 327 TIMES.
      lv_row = lv_row && `1010`.
    ENDDO.
    lv_row = lv_row && `00`.
    CLEAR temp28.
    INSERT lv_row INTO TABLE temp28.
    cl_abap_unit_assert=>assert_equals( exp = `vMA,`
                                        act = zabapdoc_cl_adoc_label_image=>compress( temp28 ) ).

    " 1000 digits: z twice and 200
    CLEAR lv_row.
    DO 1000 TIMES.
      lv_row = lv_row && `0011`.
    ENDDO.
    CLEAR temp30.
    INSERT lv_row INTO TABLE temp30.
    cl_abap_unit_assert=>assert_equals( exp = `zzp3`
                                        act = zabapdoc_cl_adoc_label_image=>compress( temp30 ) ).

  ENDMETHOD.

  METHOD compress_same_dots.

    " a bitmap of 45 x 30 dots, written out again from its compressed form:
    " the same digits as uncompressed, and fewer of them
    DATA lt_row TYPE string_table.
    DATA lv_row TYPE string.
      DATA lv_y TYPE i.
        DATA lv_x TYPE i.
    DATA lv_hex TYPE string.
    DATA lv_compressed TYPE string.
    DATA temp1 TYPE xsdboolean.

    DO 30 TIMES.
      lv_y = sy-index - 1.
      CLEAR lv_row.
      DO 45 TIMES.
        lv_x = sy-index - 1.
        IF lv_x < 3 OR lv_y < 2 OR lv_x = lv_y OR ( lv_y > 20 AND lv_x > 30 ).
          lv_row = lv_row && `1`.
        ELSE.
          lv_row = lv_row && `0`.
        ENDIF.
      ENDDO.
      INSERT lv_row INTO TABLE lt_row.
    ENDDO.

    lv_hex = zabapdoc_cl_adoc_label_image=>hex( lt_row ).
    lv_compressed = zabapdoc_cl_adoc_label_image=>compress( lt_row ).
    cl_abap_unit_assert=>assert_equals(
        exp = lv_hex
        act = decompress( val    = lv_compressed
                          digits = zabapdoc_cl_adoc_label_image=>bytes_per_row( lt_row ) * 2 ) ).
    temp1 = boolc( strlen( lv_compressed ) < strlen( lv_hex ) ).
    cl_abap_unit_assert=>assert_true( temp1 ).

  ENDMETHOD.

  METHOD refused.
        DATA temp32 TYPE string_table.
        DATA temp33 TYPE string_table.
        DATA temp35 TYPE string_table.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.
        DATA temp37 TYPE string_table.

    " no rows, empty rows, rows of different lengths, another character
    TRY.
        CLEAR temp32.
        zabapdoc_cl_adoc_label_image=>check( temp32 ).
        cl_abap_unit_assert=>fail( `no rows` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        CLEAR temp33.
        INSERT `` INTO TABLE temp33.
        INSERT `` INTO TABLE temp33.
        zabapdoc_cl_adoc_label_image=>check( temp33 ).
        cl_abap_unit_assert=>fail( `empty rows` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        CLEAR temp35.
        INSERT `101` INTO TABLE temp35.
        INSERT `10` INTO TABLE temp35.
        zabapdoc_cl_adoc_label_image=>check( temp35 ).
        cl_abap_unit_assert=>fail( `rows of different lengths` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*row 2*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        CLEAR temp37.
        INSERT `1X1` INTO TABLE temp37.
        zabapdoc_cl_adoc_label_image=>check( temp37 ).
        cl_abap_unit_assert=>fail( `an X` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
