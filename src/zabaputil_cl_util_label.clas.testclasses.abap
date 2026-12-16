CLASS ltcl_label DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS product FOR TESTING.
    METHODS frame_8 FOR TESTING.
    METHODS frame_12 FOR TESTING.
    METHODS frame_24 FOR TESTING.
    METHODS dots_rounding FOR TESTING.
    METHODS resolution_unknown FOR TESTING.
    METHODS size_not_positive FOR TESTING.
    METHODS get_model FOR TESTING.

ENDCLASS.


CLASS ltcl_label IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-label`
                                        act = zabaputil_cl_util_label=>product ).

  ENDMETHOD.

  METHOD frame_8.

    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 100
                                                      height     = 50
                                                      resolution = 8 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW800\n^LL400\n^LH0,0\n^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD frame_12.

    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = '101.6'
                                                      height     = '152.4'
                                                      resolution = 12 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW1219\n^LL1829\n^LH0,0\n^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD frame_24.

    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 57
                                                      height     = 32
                                                      resolution = 24 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW1368\n^LL768\n^LH0,0\n^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD dots_rounding.

    " 12.48 dots down, 1.52 up, 0.48 to nothing
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = zabaputil_cl_util_label=>dots( mm         = '1.56'
                                                                             resolution = 8 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabaputil_cl_util_label=>dots( mm         = '0.19'
                                                                             resolution = 8 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabaputil_cl_util_label=>dots( mm         = '0.04'
                                                                             resolution = 12 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2400
                                        act = zabaputil_cl_util_label=>dots( mm         = 100
                                                                             resolution = 24 ) ).

  ENDMETHOD.

  METHOD resolution_unknown.

    TRY.
        zabaputil_cl_util_label=>create( width      = 100
                                         height     = 50
                                         resolution = 6 ).
        cl_abap_unit_assert=>fail( `a resolution of 6 dots per millimetre is not supported` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*resolution 6*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD size_not_positive.

    TRY.
        zabaputil_cl_util_label=>create( width      = 0
                                         height     = 50
                                         resolution = 8 ).
        cl_abap_unit_assert=>fail( `a label of no width` ).
      CATCH zabaputil_cx_util_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD get_model.

    DATA(ls_label) = zabaputil_cl_util_label=>create( width      = '62.5'
                                                      height     = 29
                                                      resolution = 12 )->get( ).

    cl_abap_unit_assert=>assert_equals( exp = '62.5'
                                        act = ls_label-width ).
    cl_abap_unit_assert=>assert_equals( exp = 29
                                        act = ls_label-height ).
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = ls_label-resolution ).
    cl_abap_unit_assert=>assert_initial( ls_label-t_element ).

  ENDMETHOD.

ENDCLASS.
