CLASS ltcl_demo DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS label FOR TESTING.
    METHODS logo FOR TESTING.

ENDCLASS.


CLASS ltcl_demo IMPLEMENTATION.

  METHOD label.

    " every kind of element; a program and an SVG of one line each
    DATA(lo_label) = zabaputil_cl_util_label_demo=>label( ).
    DATA(ls_label) = lo_label->get( ).
    DATA(lv_program) = lo_label->render( ).
    DATA(lv_svg) = lo_label->preview( ).

    cl_abap_unit_assert=>assert_equals( exp = 21
                                        act = lines( ls_label-t_element ) ).
    LOOP AT VALUE string_table( ( zabaputil_cl_util_label=>cs_kind-text )
                                ( zabaputil_cl_util_label=>cs_kind-box )
                                ( zabaputil_cl_util_label=>cs_kind-line )
                                ( zabaputil_cl_util_label=>cs_kind-ellipse )
                                ( zabaputil_cl_util_label=>cs_kind-barcode )
                                ( zabaputil_cl_util_label=>cs_kind-image ) ) INTO DATA(lv_kind).
      cl_abap_unit_assert=>assert_true( act = xsdbool( line_exists( ls_label-t_element[ kind = lv_kind ] ) )
                                        msg = lv_kind ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = |^XA\n^CI28\n^PW800\n^LL1200\n^LH0,0\n|
                                        act = substring( val = lv_program
                                                         len = 32 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5 + 21 + 1
                                        act = count( val = lv_program
                                                     sub = |\n| ) ).
    cl_abap_unit_assert=>assert_equals( exp = 21 + 3
                                        act = count( val = lv_svg
                                                     sub = |\n| ) ).
    " the SSCC with its check digit, at a module of 3 dots
    cl_abap_unit_assert=>assert_char_cp( exp = |*^FO64,784^A0N,20,20^BY3^BCN,200,Y,N,N,N^FD>;>800340123450000000017^FS*|
                                         act = lv_program ).

  ENDMETHOD.

  METHOD logo.

    DATA(lt_row) = zabaputil_cl_util_label_demo=>logo( ).

    cl_abap_unit_assert=>assert_equals( exp = 64
                                        act = lines( lt_row ) ).
    zabaputil_cl_util_label_image=>check( lt_row ).
    " the middle row: the ring, the square, the ring
    cl_abap_unit_assert=>assert_equals( exp = `0011111100000000000000001111111111111111100000000000000001111110`
                                        act = lt_row[ 33 ] ).

  ENDMETHOD.

ENDCLASS.
