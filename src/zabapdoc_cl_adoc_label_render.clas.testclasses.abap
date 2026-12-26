CLASS ltcl_render DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS frame FOR TESTING.
    METHODS code128_digits FOR TESTING.
    METHODS code128_letters FOR TESTING.
    METHODS code128_mixed FOR TESTING.
    METHODS code128_odd_run FOR TESTING.
    METHODS code128_reserved FOR TESTING.
    METHODS gs1_fixed FOR TESTING.
    METHODS gs1_variable FOR TESTING.

    "! Asserts the field data and that it has as many symbol characters as
    "! the modules of the copy: the start, the data, the check character
    "! of 11 modules each, the stop of 13
    CLASS-METHODS assert_code128
      IMPORTING
        val TYPE string
        exp TYPE string.

    "! The number of symbol characters of field data in invocation codes,
    "! the start among them
    CLASS-METHODS symbol_count
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

ENDCLASS.


CLASS ltcl_render IMPLEMENTATION.

  METHOD frame.

    DATA temp1 TYPE zabapdoc_cl_adoc_label=>ty_s_label.
    DATA ls_label LIKE temp1.
    CLEAR temp1.
    temp1-width = 50.
    temp1-height = 25.
    temp1-resolution = 8.
    ls_label = temp1.

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW400\n^LL200\n^LH0,0\n^XZ\n|
        act = zabapdoc_cl_adoc_label_render=>render( ls_label ) ).

  ENDMETHOD.

  METHOD assert_code128.

    DATA lv_data TYPE string.
    DATA lv_modules TYPE i.
    lv_data = zabapdoc_cl_adoc_label_render=>code128_data( val ).
    cl_abap_unit_assert=>assert_equals( exp = exp
                                        act = lv_data ).
    lv_modules = strlen( zabapdoc_cl_adoc_label_bcode=>code128( val ) ).
    cl_abap_unit_assert=>assert_equals( exp = ( lv_modules - 13 ) / 11 - 1
                                        act = symbol_count( lv_data )
                                        msg = |symbol characters of { val }| ).

  ENDMETHOD.

  METHOD symbol_count.

    DATA lv_set   TYPE string.
    DATA lv_index TYPE i.
      DATA lv_char TYPE string.
        DATA lv_code TYPE string.

    lv_set = `B`.
    WHILE lv_index < strlen( val ).
      lv_char = substring( val = val
                                 off = lv_index
                                 len = 1 ).
      IF lv_char = `>`.
        lv_code = substring( val = val
                                   off = lv_index + 1
                                   len = 1 ).
        CASE lv_code.
          WHEN `;` OR `5`.
            lv_set = `C`.
          WHEN `:` OR `6`.
            lv_set = `B`.
        ENDCASE.
        lv_index = lv_index + 2.
      ELSEIF lv_set = `C`.
        lv_index = lv_index + 2.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
      result = result + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD code128_digits.

    " four digits and more start in C; two digits alone too
    assert_code128( val = `4711`
                    exp = `>;4711` ).
    assert_code128( val = `12`
                    exp = `>;12` ).
    " an odd number: the last digit in B
    assert_code128( val = `12345`
                    exp = `>;1234>65` ).

  ENDMETHOD.

  METHOD code128_letters.

    assert_code128( val = `ABC-123`
                    exp = `>:ABC-123` ).
    assert_code128( val = `Bin 04`
                    exp = `>:Bin 04` ).

  ENDMETHOD.

  METHOD code128_mixed.

    " a run of six digits inside the data is worth C; four at its end too;
    " back to B behind the run
    assert_code128( val = `A12345678`
                    exp = `>:A>512345678` ).
    assert_code128( val = `LOT1234`
                    exp = `>:LOT>51234` ).
    assert_code128( val = `123456AB`
                    exp = `>;123456>6AB` ).
    assert_code128( val = `AB1234CD`
                    exp = `>:AB1234CD` ).

  ENDMETHOD.

  METHOD code128_odd_run.

    " seven digits: the first in B, the six behind it in C
    assert_code128( val = `A1234567`
                    exp = `>:A1>5234567` ).

  ENDMETHOD.

  METHOD code128_reserved.

    " > is written >0 (>< would be ^); ^ ~ \ are left to the hexadecimal escapes of the field
    assert_code128( val = `A>B^C`
                    exp = `>:A>0B^C` ).

  ENDMETHOD.

  METHOD gs1_fixed.

    " the SSCC one digit short: its check digit 7 is added
    assert_code128( val = `(00)34012345000000001`
                    exp = `>;>800340123450000000017` ).

  ENDMETHOD.

  METHOD gs1_variable.

    " FNC1 behind the count (37), which has a variable length and is
    " followed by another; none behind the batch (10), the last
    assert_code128( val = `(02)04012345000009(37)24(10)LOT42`
                    exp = `>;>802040123450000093724>810>6LOT42` ).

  ENDMETHOD.

ENDCLASS.
