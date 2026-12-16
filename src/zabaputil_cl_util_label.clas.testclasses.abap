CLASS ltcl_label DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS product FOR TESTING.

ENDCLASS.


CLASS ltcl_label IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-label`
                                        act = zabaputil_cl_util_label=>product ).

  ENDMETHOD.

ENDCLASS.
