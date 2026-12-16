CLASS ltcl_render DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS frame FOR TESTING.

ENDCLASS.


CLASS ltcl_render IMPLEMENTATION.

  METHOD frame.

    DATA(ls_label) = VALUE zabaputil_cl_util_label=>ty_s_label( width      = 50
                                                                height     = 25
                                                                resolution = 8 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW400\n^LL200\n^LH0,0\n^XZ\n|
        act = zabaputil_cl_util_label_render=>render( ls_label ) ).

  ENDMETHOD.

ENDCLASS.
