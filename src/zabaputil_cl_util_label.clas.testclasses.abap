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
    METHODS text_plain FOR TESTING.
    METHODS text_rotated FOR TESTING.
    METHODS text_reserved FOR TESTING.
    METHODS text_umlauts FOR TESTING.
    METHODS text_too_small FOR TESTING.
    METHODS text_orientation_unknown FOR TESTING.
    METHODS text_outside FOR TESTING.

    "! The fields of the output: what lies between the frame and its end
    CLASS-METHODS fields
      IMPORTING
        label         TYPE REF TO zabaputil_cl_util_label
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS label_8
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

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

  METHOD fields.

    DATA(lv_all) = label->render( ).
    DATA(lv_start) = find( val = lv_all
                           sub = |^LH0,0\n| ) + 7.
    DATA(lv_end) = find( val = lv_all
                         sub = |^XZ\n| ).
    result = substring( val = lv_all
                        off = lv_start
                        len = lv_end - lv_start ).

  ENDMETHOD.

  METHOD label_8.

    result = zabaputil_cl_util_label=>create( width      = 100
                                              height     = 50
                                              resolution = 8 ).

  ENDMETHOD.

  METHOD text_plain.

    DATA(lo_label) = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = 5
                    text   = `ACME GmbH` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^A0N,40,40^FDACME GmbH^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_rotated.

    DATA(lo_label) = label_8( ).
    lo_label->text( x           = 10
                    y           = 2
                    height      = '2.5'
                    width       = 2
                    text        = `Bin 04`
                    orientation = `r` ).
    lo_label->text( x           = 90
                    y           = 45
                    height      = 3
                    text        = `Example AG`
                    orientation = zabaputil_cl_util_label=>cs_orientation-inverted ).
    lo_label->text( x           = 1
                    y           = 40
                    height      = 2
                    text        = `up`
                    orientation = zabaputil_cl_util_label=>cs_orientation-bottom_up ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO80,16^A0R,20,16^FDBin 04^FS\n| &&
                                              |^FO720,360^A0I,24,24^FDExample AG^FS\n| &&
                                              |^FO8,320^A0B,16,16^FDup^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_reserved.

    " ^ and ~ start a command, \ is the hexadecimal indicator
    DATA(lo_label) = label_8( ).
    lo_label->text( x      = 0
                    y      = 0
                    height = 3
                    text   = `5^2 ~ C:\temp` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^A0N,24,24^FH\\^FD5\\5E2 \\7E C:\\5Ctemp^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_umlauts.

    DATA(lo_label) = label_8( ).
    lo_label->text( x      = 5
                    y      = 12
                    height = 3
                    text   = `Müllerstraße · Øresund` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,96^A0N,24,24^FDMüllerstraße · Øresund^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_too_small.

    " 1 mm are 8 dots, the printer needs 10
    TRY.
        label_8( )->text( x      = 0
                          y      = 0
                          height = 1
                          text   = `small` ).
        cl_abap_unit_assert=>fail( `a text of 8 dots` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*8 dots*10*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD text_orientation_unknown.

    TRY.
        label_8( )->text( x           = 0
                          y           = 0
                          height      = 3
                          text        = `x`
                          orientation = `X` ).
        cl_abap_unit_assert=>fail( `the orientation X` ).
      CATCH zabaputil_cx_util_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD text_outside.

    TRY.
        label_8( )->text( x      = -1
                          y      = 0
                          height = 3
                          text   = `x` ).
        cl_abap_unit_assert=>fail( `a text left of the label` ).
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
