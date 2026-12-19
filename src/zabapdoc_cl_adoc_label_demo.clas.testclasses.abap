CLASS ltcl_demo DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS label FOR TESTING.
    METHODS logo FOR TESTING.

ENDCLASS.


CLASS ltcl_demo IMPLEMENTATION.

  METHOD label.

    " every kind of element; a program and an SVG of one line each
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA ls_label TYPE zabapdoc_cl_adoc_label=>ty_s_label.
    DATA lv_program TYPE string.
    DATA lv_svg TYPE string.
    DATA temp2 TYPE string_table.
    DATA temp1 LIKE temp2.
    DATA lv_kind LIKE LINE OF temp1.
      DATA temp3 TYPE xsdboolean.
      DATA temp4 LIKE sy-subrc.
    lo_label = zabapdoc_cl_adoc_label_demo=>label( ).
    ls_label = lo_label->get( ).
    lv_program = lo_label->render( ).
    lv_svg = lo_label->preview( ).

    cl_abap_unit_assert=>assert_equals( exp = 21
                                        act = lines( ls_label-t_element ) ).
    CLEAR temp2.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-text INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-box INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-line INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-ellipse INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-barcode INTO TABLE temp2.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-image INTO TABLE temp2.
    temp1 = temp2.
    LOOP AT temp1 INTO lv_kind.
      READ TABLE ls_label-t_element WITH KEY kind = lv_kind TRANSPORTING NO FIELDS.
      temp4 = sy-subrc.
      temp3 = boolc( temp4 = 0 ).
      cl_abap_unit_assert=>assert_true( act = temp3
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

    DATA lt_row TYPE string_table.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_row.
    DATA temp3 LIKE sy-tabix.
    lt_row = zabapdoc_cl_adoc_label_demo=>logo( ).

    cl_abap_unit_assert=>assert_equals( exp = 64
                                        act = lines( lt_row ) ).
    zabapdoc_cl_adoc_label_image=>check( lt_row ).
    " the middle row: the ring, the square, the ring
    temp3 = sy-tabix.
    READ TABLE lt_row INDEX 33 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0011111100000000000000001111111111111111100000000000000001111110`
                                        act = <temp2> ).

  ENDMETHOD.

ENDCLASS.
