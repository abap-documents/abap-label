CLASS ltcl_image DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS hex_frame FOR TESTING.
    METHODS hex_whole_bytes FOR TESTING.
    METHODS bytes_per_row FOR TESTING.
    METHODS refused FOR TESTING.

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
