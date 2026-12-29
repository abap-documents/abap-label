CLASS ltcl_demo DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS label FOR TESTING.
    METHODS shipping FOR TESTING.
    METHODS logo FOR TESTING.

ENDCLASS.


CLASS ltcl_demo IMPLEMENTATION.

  METHOD shipping.

    TYPES ty_t_resolution TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
    DATA temp2 TYPE ty_t_resolution.
    DATA temp1 LIKE temp2.
    DATA lv_resolution LIKE LINE OF temp1.
      DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
      DATA lv_zpl TYPE string.
      DATA temp3 TYPE xsdboolean.
    CLEAR temp2.
    INSERT 8 INTO TABLE temp2.
    INSERT 12 INTO TABLE temp2.
    INSERT 24 INTO TABLE temp2.
    temp1 = temp2.
    LOOP AT temp1 INTO lv_resolution.
      lo_label = zabapdoc_cl_adoc_label_demo=>shipping(
          resolution = lv_resolution recipient = `Example AG`
          address = `Sample Road 2, 20095 Hamburg` sscc = `34012345000000002` ).
      lv_zpl = lo_label->render( ).
      temp3 = boolc( lv_zpl CS |^PW{ lv_resolution * 100 }|
AND lv_zpl CS |^LL{ lv_resolution * 150 }| AND lv_zpl CS `^BC` ).
      cl_abap_unit_assert=>assert_true( temp3 ).
      cl_abap_unit_assert=>assert_not_initial( lo_label->preview( ) ).
    ENDLOOP.

  ENDMETHOD.

  METHOD label.

    " every kind of element; a program and an SVG of one line each
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA ls_label TYPE zabapdoc_cl_adoc_label=>ty_s_label.
    DATA lv_program TYPE string.
    DATA lv_svg TYPE string.
    DATA temp4 TYPE string_table.
    DATA temp2 LIKE temp4.
    DATA lv_kind LIKE LINE OF temp2.
      DATA temp5 TYPE xsdboolean.
      DATA temp1 LIKE sy-subrc.
    lo_label = zabapdoc_cl_adoc_label_demo=>label( ).
    ls_label = lo_label->get( ).
    lv_program = lo_label->render( ).
    lv_svg = lo_label->preview( ).

    cl_abap_unit_assert=>assert_equals( exp = 21
                                        act = lines( ls_label-t_element ) ).
    CLEAR temp4.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-text INTO TABLE temp4.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-box INTO TABLE temp4.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-line INTO TABLE temp4.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-ellipse INTO TABLE temp4.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-barcode INTO TABLE temp4.
    INSERT zabapdoc_cl_adoc_label=>cs_kind-image INTO TABLE temp4.
    temp2 = temp4.
    LOOP AT temp2 INTO lv_kind.
      READ TABLE ls_label-t_element WITH KEY kind = lv_kind TRANSPORTING NO FIELDS.
      temp1 = sy-subrc.
      temp5 = boolc( temp1 = 0 ).
      cl_abap_unit_assert=>assert_true( act = temp5
                                        msg = lv_kind ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = |^XA\n^CI28\n^PW800\n^LL1200\n^LH0,0\n|
                                        act = substring( val = lv_program
                                                         len = 32 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5 + 22 + 1
                                        act = count( val = lv_program
                                                     sub = |\n| ) ).
    cl_abap_unit_assert=>assert_equals( exp = 21 + 3
                                        act = count( val = lv_svg
                                                     sub = |\n| ) ).
    " the SSCC with its check digit, at a module of 3 dots, and its text
    cl_abap_unit_assert=>assert_char_cp( exp = |*^FO64,784^BY3^BCN,200,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
                                               |^FO64,986^A0N,20,20^FB468,1,0,C,0^FD(00)340123450000000017^FS*|
                                         act = lv_program ).

  ENDMETHOD.

  METHOD logo.

    DATA lt_row TYPE string_table.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_row.
    DATA temp4 LIKE sy-tabix.
    lt_row = zabapdoc_cl_adoc_label_demo=>logo( ).

    cl_abap_unit_assert=>assert_equals( exp = 64
                                        act = lines( lt_row ) ).
    zabapdoc_cl_adoc_label_image=>check( lt_row ).
    " the middle row: the ring, the square, the ring
    temp4 = sy-tabix.
    READ TABLE lt_row INDEX 33 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0011111100000000000000001111111111111111100000000000000001111110`
                                        act = <temp3> ).

  ENDMETHOD.

ENDCLASS.
