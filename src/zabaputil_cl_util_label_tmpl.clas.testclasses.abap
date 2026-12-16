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

    "! A template of a pallet label: a name, an SSCC as GS1-128 and as text
    CLASS-METHODS pallet
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

ENDCLASS.


CLASS ltcl_tmpl IMPLEMENTATION.

  METHOD pallet.

    result = zabaputil_cl_util_label=>template( width      = 100
                                                height     = 50
                                                resolution = 8 ).
    result->text( x = 5 y = 5 height = 5 text = `{name}` ).
    result->barcode( type   = zabaputil_cl_util_label=>cs_barcode-gs1_128
                     x      = 5
                     y      = 15
                     height = 15
                     data   = `(00){sscc}` ).
    result->text( x = 5 y = 32 height = 3 text = `SSCC {SSCC}` ).

  ENDMETHOD.

  METHOD fill_pairs.

    " the placeholders filled, names compared without regard to case; the
    " SSCC one digit short gets its check digit in the barcode
    DATA(lo_label) = zabaputil_cl_util_label_tmpl=>fill(
        template = pallet( )
        t_value  = VALUE #( ( name = `NAME` value = `ACME GmbH` )
                            ( name = `sscc` value = `34012345000000001` ) ) ).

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

    DATA(lo_label) = zabaputil_cl_util_label_tmpl=>fill_structure(
        template = pallet( )
        data     = VALUE ty_s_pallet( name = `Example AG`
                                      sscc = `34012345000000002` ) ).

    DATA(lt_element) = lo_label->get( )-t_element.
    cl_abap_unit_assert=>assert_equals( exp = `Example AG`
                                        act = lt_element[ 1 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `(00)34012345000000002`
                                        act = lt_element[ 2 ]-text ).
    cl_abap_unit_assert=>assert_equals( exp = `SSCC 34012345000000002`
                                        act = lt_element[ 3 ]-text ).

  ENDMETHOD.

  METHOD braces.

    cl_abap_unit_assert=>assert_equals(
        exp = `{lot} is LOT42}`
        act = zabaputil_cl_util_label_tmpl=>replace_placeholders(
                  val     = `{{lot}} is {lot}}}`
                  t_value = VALUE #( ( name = `LOT` value = `LOT42` ) ) ) ).

  ENDMETHOD.

  METHOD names.

    DATA(lo_template) = pallet( ).
    lo_template->text( x = 50 y = 5 height = 3 text = `{{not}} {Lot} {name}` ).

    cl_abap_unit_assert=>assert_equals( exp = VALUE string_table( ( `NAME` ) ( `SSCC` ) ( `LOT` ) )
                                        act = zabaputil_cl_util_label_tmpl=>names( lo_template ) ).

  ENDMETHOD.

  METHOD value_missing.

    TRY.
        zabaputil_cl_util_label_tmpl=>fill( template = pallet( )
                                            t_value  = VALUE #( ( name = `NAME` value = `ACME GmbH` ) ) ).
        cl_abap_unit_assert=>fail( `no value for sscc` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*{SSCC}*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD brace_alone.

    TRY.
        zabaputil_cl_util_label_tmpl=>replace_placeholders( val     = `a } b`
                                                            t_value = VALUE #( ) ).
        cl_abap_unit_assert=>fail( `a brace alone` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabaputil_cl_util_label_tmpl=>replace_placeholders( val     = `a { b`
                                                            t_value = VALUE #( ) ).
        cl_abap_unit_assert=>fail( `a brace not closed` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD barcode_checked_when_filled.

    " the template takes {ean} as the data of an EAN-13; filled with
    " letters, the barcode refuses it
    DATA(lo_template) = zabaputil_cl_util_label=>template( width      = 50
                                                           height     = 30
                                                           resolution = 8 ).
    lo_template->barcode( type = zabaputil_cl_util_label=>cs_barcode-ean13
                          x    = 5
                          y    = 5
                          data = `{ean}` ).
    TRY.
        zabaputil_cl_util_label_tmpl=>fill( template = lo_template
                                            t_value  = VALUE #( ( name = `EAN` value = `ABC` ) ) ).
        cl_abap_unit_assert=>fail( `letters as an EAN-13` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD template_not_rendered.

    TRY.
        pallet( )->render( ).
        cl_abap_unit_assert=>fail( `a template rendered` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        pallet( )->preview( ).
        cl_abap_unit_assert=>fail( `a template previewed` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
