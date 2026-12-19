CLASS ltcl_tmpl DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS fill_pairs FOR TESTING.
    METHODS fill_structure FOR TESTING.
    METHODS braces FOR TESTING.
    METHODS names FOR TESTING.
    METHODS value_missing FOR TESTING.
    METHODS brace_alone FOR TESTING.
    METHODS barcode_checked_when_filled FOR TESTING.
    METHODS template_not_rendered FOR TESTING.
    METHODS same_as_by_hand FOR TESTING.
    METHODS readme_example FOR TESTING.

    "! A label of every kind of element, with the values put in or the
    "! placeholders kept
    CLASS-METHODS every_kind
      IMPORTING
        !label TYPE REF TO zabapdoc_cl_adoc_label
        filled TYPE abap_bool.

    "! A template of a pallet label: a name, an SSCC as GS1-128 and as text
    CLASS-METHODS pallet
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

ENDCLASS.


CLASS ltcl_tmpl IMPLEMENTATION.

  METHOD pallet.

    result = zabapdoc_cl_adoc_label=>template( width      = 100
                                                height     = 50
                                                resolution = 8 ).
    result->text( x = 5 y = 5 height = 5 text = `{name}` ).
    result->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                     x      = 5
                     y      = 15
                     height = 15
                     data   = `(00){sscc}` ).
    result->text( x = 5 y = 32 height = 3 text = `SSCC {SSCC}` ).

  ENDMETHOD.

  METHOD fill_pairs.

    " the placeholders filled, names compared without regard to case; the
    " SSCC one digit short gets its check digit in the barcode
    DATA temp1 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
    DATA temp2 LIKE LINE OF temp1.
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    CLEAR temp1.
    temp2-name = `NAME`.
    temp2-value = `ACME GmbH`.
    INSERT temp2 INTO TABLE temp1.
    temp2-name = `sscc`.
    temp2-value = `34012345000000001`.
    INSERT temp2 INTO TABLE temp1.
    lo_label = zabapdoc_cl_adoc_label_tmpl=>fill(
        template = pallet( )
        t_value  = temp1 ).

    cl_abap_unit_assert=>assert_false( lo_label->is_template( ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW800\n^LL400\n^LH0,0\n| &&
              |^FO40,40^A0N,40,40^FDACME GmbH^FS\n| &&
              |^FO40,120^BY2^BCN,120,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO40,256^A0N,24,24^FDSSCC 34012345000000001^FS\n| &&
              |^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD fill_structure.

    " the components of a structure fill the placeholders of their names
    TYPES:
      BEGIN OF ty_s_pallet,
        name TYPE string,
        sscc TYPE c LENGTH 17,
      END OF ty_s_pallet.

    DATA temp3 TYPE ty_s_pallet.
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA lt_element TYPE zabapdoc_cl_adoc_label=>ty_t_element.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_element.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_element.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp8> LIKE LINE OF lt_element.
    DATA temp9 LIKE sy-tabix.
    CLEAR temp3.
    temp3-name = `Example AG`.
    temp3-sscc = `34012345000000002`.
    lo_label = zabapdoc_cl_adoc_label_tmpl=>fill_structure(
        template = pallet( )
        data     = temp3 ).

    lt_element = lo_label->get( )-t_element.
    temp5 = sy-tabix.
    READ TABLE lt_element INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Example AG`
                                        act = <temp4>-text ).
    temp7 = sy-tabix.
    READ TABLE lt_element INDEX 2 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `(00)34012345000000002`
                                        act = <temp6>-text ).
    temp9 = sy-tabix.
    READ TABLE lt_element INDEX 3 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `SSCC 34012345000000002`
                                        act = <temp8>-text ).

  ENDMETHOD.

  METHOD braces.

    DATA temp10 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
    DATA temp11 LIKE LINE OF temp10.
    CLEAR temp10.
    temp11-name = `LOT`.
    temp11-value = `LOT42`.
    INSERT temp11 INTO TABLE temp10.
    cl_abap_unit_assert=>assert_equals(
        exp = `{lot} is LOT42}`
        act = zabapdoc_cl_adoc_label_tmpl=>replace_placeholders(
                  val     = `{{lot}} is {lot}}}`
                  t_value = temp10 ) ).

  ENDMETHOD.

  METHOD names.

    DATA lo_template TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp12 TYPE string_table.
    lo_template = pallet( ).
    lo_template->text( x = 50 y = 5 height = 3 text = `{{not}} {Lot} {name}` ).

    CLEAR temp12.
    INSERT `NAME` INTO TABLE temp12.
    INSERT `SSCC` INTO TABLE temp12.
    INSERT `LOT` INTO TABLE temp12.
    cl_abap_unit_assert=>assert_equals( exp = temp12
                                        act = zabapdoc_cl_adoc_label_tmpl=>names( lo_template ) ).

  ENDMETHOD.

  METHOD value_missing.
        DATA temp14 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
        DATA temp15 LIKE LINE OF temp14.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.

    TRY.
        CLEAR temp14.
        temp15-name = `NAME`.
        temp15-value = `ACME GmbH`.
        INSERT temp15 INTO TABLE temp14.
        zabapdoc_cl_adoc_label_tmpl=>fill( template = pallet( )
                                            t_value  = temp14 ).
        cl_abap_unit_assert=>fail( `no value for sscc` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*{SSCC}*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD brace_alone.
        DATA temp16 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
        DATA temp17 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.

    TRY.
        CLEAR temp16.
        zabapdoc_cl_adoc_label_tmpl=>replace_placeholders( val     = `a } b`
                                                            t_value = temp16 ).
        cl_abap_unit_assert=>fail( `a brace alone` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        CLEAR temp17.
        zabapdoc_cl_adoc_label_tmpl=>replace_placeholders( val     = `a { b`
                                                            t_value = temp17 ).
        cl_abap_unit_assert=>fail( `a brace not closed` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD barcode_checked_when_filled.

    " the template takes {ean} as the data of an EAN-13; filled with
    " letters, the barcode refuses it
    DATA lo_template TYPE REF TO zabapdoc_cl_adoc_label.
        DATA temp18 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
        DATA temp19 LIKE LINE OF temp18.
    lo_template = zabapdoc_cl_adoc_label=>template( width      = 50
                                                           height     = 30
                                                           resolution = 8 ).
    lo_template->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                          x    = 5
                          y    = 5
                          data = `{ean}` ).
    TRY.
        CLEAR temp18.
        temp19-name = `EAN`.
        temp19-value = `ABC`.
        INSERT temp19 INTO TABLE temp18.
        zabapdoc_cl_adoc_label_tmpl=>fill( template = lo_template
                                            t_value  = temp18 ).
        cl_abap_unit_assert=>fail( `letters as an EAN-13` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD every_kind.
    DATA temp20 TYPE string.
    DATA temp21 TYPE string.
    DATA temp22 TYPE string.
    DATA temp23 TYPE string_table.
    DATA temp25 TYPE string.
    DATA temp26 TYPE string.
    DATA temp27 TYPE string.

    label->box( x = 1 y = 1 width = 98 height = 58 thickness = '0.5' rounding = 2 ).
    IF filled = abap_true.
      temp20 = `ACME GmbH`.
    ELSE.
      temp20 = `{name}`.
    ENDIF.
    label->text( x = 4 y = 4 height = 5
                 text = temp20 ).
    IF filled = abap_true.
      temp21 = `Bin 04-12-3 {not a field}`.
    ELSE.
      temp21 = `Bin {bin} {{not a field}}`.
    ENDIF.
    label->text( x = 4 y = 11 height = '2.25' font = `A`
                 text = temp21 ).
    IF filled = abap_true.
      temp22 = `Example AG, Müllerstraße 1`.
    ELSE.
      temp22 = `{to}`.
    ENDIF.
    label->text_block( x = 60 y = 4 block_width = 35 max_lines = 3 height = 3 align = `R` reverse = abap_true
                       text = temp22 ).
    label->line( x1 = 1 y1 = 16 x2 = 99 y2 = 16 thickness = '0.3' color = `B` ).
    label->ellipse( x = 80 y = 18 width = 15 height = 10 ).
    CLEAR temp23.
    INSERT `1111` INTO TABLE temp23.
    INSERT `1001` INTO TABLE temp23.
    INSERT `1111` INTO TABLE temp23.
    label->image( x = 80 y = 30 rows = temp23 ).
    IF filled = abap_true.
      temp25 = `(00)34012345000000001`.
    ELSE.
      temp25 = `(00){sscc}`.
    ENDIF.
    label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128 x = 4 y = 20 height = 12
                    readable = `B`
                    data = temp25 ).
    IF filled = abap_true.
      temp26 = `https://example.com/p/4711`.
    ELSE.
      temp26 = `https://example.com/p/{item}`.
    ENDIF.
    label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr x = 60 y = 20 ecc = `Q`
                    data = temp26 ).
    IF filled = abap_true.
      temp27 = `4711`.
    ELSE.
      temp27 = `{item}`.
    ENDIF.
    label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix x = 60 y = 40 orientation = `R`
                    data = temp27 ).
    label->copies( 2 ).

  ENDMETHOD.

  METHOD same_as_by_hand.

    " a template of every kind of element, filled, gives what a label built
    " by hand with the same values gives - the program and the preview
    DATA lo_template TYPE REF TO zabapdoc_cl_adoc_label.
    DATA lo_by_hand TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp28 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
    DATA temp29 LIKE LINE OF temp28.
    DATA lo_filled TYPE REF TO zabapdoc_cl_adoc_label.
    lo_template = zabapdoc_cl_adoc_label=>template( width      = 100
                                                           height     = 60
                                                           resolution = 12 ).
    every_kind( label  = lo_template
                filled = abap_false ).
    lo_by_hand = zabapdoc_cl_adoc_label=>create( width      = 100
                                                        height     = 60
                                                        resolution = 12 ).
    every_kind( label  = lo_by_hand
                filled = abap_true ).

    CLEAR temp28.
    temp29-name = `name`.
    temp29-value = `ACME GmbH`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `bin`.
    temp29-value = `04-12-3`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `to`.
    temp29-value = `Example AG, Müllerstraße 1`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `sscc`.
    temp29-value = `34012345000000001`.
    INSERT temp29 INTO TABLE temp28.
    temp29-name = `item`.
    temp29-value = `4711`.
    INSERT temp29 INTO TABLE temp28.
    lo_filled = zabapdoc_cl_adoc_label_tmpl=>fill(
        template = lo_template
        t_value  = temp28 ).

    cl_abap_unit_assert=>assert_equals( exp = lo_by_hand->render( )
                                        act = lo_filled->render( ) ).
    cl_abap_unit_assert=>assert_equals( exp = lo_by_hand->preview( )
                                        act = lo_filled->preview( ) ).
    cl_abap_unit_assert=>assert_equals( exp = lo_by_hand->get( )
                                        act = lo_filled->get( ) ).

  ENDMETHOD.

  METHOD readme_example.

    " the template of README.md, as it stands there
    DATA lo_template TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp30 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
    DATA temp31 LIKE LINE OF temp30.
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_template = zabapdoc_cl_adoc_label=>template( width      = 100
                                                           height     = 50
                                                           resolution = 8 ).
    lo_template->text( x = 5 y = 5 height = 5 text = `{name}` ).
    lo_template->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                          x      = 5
                          y      = 15
                          height = 15
                          data   = `(00){sscc}` ).

    CLEAR temp30.
    temp31-name = `name`.
    temp31-value = `ACME GmbH`.
    INSERT temp31 INTO TABLE temp30.
    temp31-name = `sscc`.
    temp31-value = `34012345000000001`.
    INSERT temp31 INTO TABLE temp30.
    lo_label = zabapdoc_cl_adoc_label_tmpl=>fill(
        template = lo_template
        t_value  = temp30 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW800\n^LL400\n^LH0,0\n| &&
              |^FO40,40^A0N,40,40^FDACME GmbH^FS\n| &&
              |^FO40,120^BY2^BCN,120,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD template_not_rendered.

    TRY.
        pallet( )->render( ).
        cl_abap_unit_assert=>fail( `a template rendered` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        pallet( )->preview( ).
        cl_abap_unit_assert=>fail( `a template previewed` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
