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

ENDCLASS.


CLASS ltcl_image IMPLEMENTATION.

  METHOD hex_frame.

    " ten dots wide: two bytes a row, the last six dots white
    DATA(lt_row) = VALUE string_table( ( `1111111111` )
                                       ( `1000000001` )
                                       ( `1111111111` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `FFC08040FFC0`
                                        act = zabaputil_cl_util_label_image=>hex( lt_row ) ).

  ENDMETHOD.

  METHOD hex_whole_bytes.

    DATA(lt_row) = VALUE string_table( ( `0101101000001111` ) ).

    cl_abap_unit_assert=>assert_equals( exp = `5A0F`
                                        act = zabaputil_cl_util_label_image=>hex( lt_row ) ).

  ENDMETHOD.

  METHOD bytes_per_row.

    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_label_image=>bytes_per_row( VALUE #( ( `1` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = zabaputil_cl_util_label_image=>bytes_per_row( VALUE #( ( `11110000` ) ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_label_image=>bytes_per_row( VALUE #( ( `111100001` ) ) ) ).

  ENDMETHOD.

  METHOD bmp_bottom_up.

    " 10 x 3 pixels stored from the bottom, black the first colour of the
    " palette: a black pixel is a bit 0
    DATA(lv_bmp) = CONV xstring( `424D4A000000000000003E000000280000000A000000030000000100010000000000` &&
                                 `0C000000130B0000130B0000020000000000000000000000FFFFFF009FC000007F80` &&
                                 `000000000000` ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `1111111111` )
                                                                  ( `1000000001` )
                                                                  ( `0110000000` ) )
                                        act = zabaputil_cl_util_label_image=>from_bmp( lv_bmp ) ).

  ENDMETHOD.

  METHOD bmp_top_down.

    " the same pixels stored from the top (a negative height), black the
    " second colour of the palette
    DATA(lv_bmp) = CONV xstring( `424D4A000000000000003E000000280000000A000000FDFFFFFF0100010000000000` &&
                                 `0C000000130B0000130B00000200000000000000FFFFFF0000000000FFC000008040` &&
                                 `000060000000` ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `1111111111` )
                                                                  ( `1000000001` )
                                                                  ( `0110000000` ) )
                                        act = zabaputil_cl_util_label_image=>from_bmp( lv_bmp ) ).

  ENDMETHOD.

  METHOD bmp_refused.

    " no BMP; 24 bits per pixel; cut short
    TRY.
        zabaputil_cl_util_label_image=>from_bmp( CONV xstring( `89504E470D0A1A0A` ) ).
        cl_abap_unit_assert=>fail( `a PNG` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_label_image=>from_bmp(
            CONV xstring( `424D4A000000000000003E000000280000000A000000030000000100180000000000` &&
                          `0C000000130B0000130B0000020000000000000000000000FFFFFF009FC000007F80` &&
                          `000000000000` ) ).
        cl_abap_unit_assert=>fail( `24 bits per pixel` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*24 bits per pixel*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_label_image=>from_bmp(
            CONV xstring( `424D4A000000000000003E000000280000000A000000030000000100010000000000` &&
                          `0C000000130B0000130B0000020000000000000000000000FFFFFF009FC0` ) ).
        cl_abap_unit_assert=>fail( `cut short` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD refused.

    " no rows, rows of different lengths, another character
    TRY.
        zabaputil_cl_util_label_image=>check( VALUE #( ) ).
        cl_abap_unit_assert=>fail( `no rows` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_label_image=>check( VALUE #( ( `101` ) ( `10` ) ) ).
        cl_abap_unit_assert=>fail( `rows of different lengths` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*row 2*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_label_image=>check( VALUE #( ( `1X1` ) ) ).
        cl_abap_unit_assert=>fail( `an X` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
