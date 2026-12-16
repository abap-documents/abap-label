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
    METHODS box_frame FOR TESTING.
    METHODS box_filled FOR TESTING.
    METHODS box_rounded FOR TESTING.
    METHODS box_rounding_unknown FOR TESTING.
    METHODS line_horizontal FOR TESTING.
    METHODS line_vertical FOR TESTING.
    METHODS line_right_leaning FOR TESTING.
    METHODS line_left_leaning FOR TESTING.
    METHODS code128 FOR TESTING.
    METHODS code128_rotated FOR TESTING.
    METHODS code128_reserved FOR TESTING.
    METHODS code128_refused FOR TESTING.
    METHODS gs1_128 FOR TESTING.
    METHODS gs1_128_text FOR TESTING.
    METHODS gs1_128_refused FOR TESTING.
    METHODS barcode_module_refused FOR TESTING.
    METHODS ean13 FOR TESTING.
    METHODS ean13_refused FOR TESTING.
    METHODS qr FOR TESTING.
    METHODS qr_umlauts_reserved FOR TESTING.
    METHODS qr_refused FOR TESTING.
    METHODS datamatrix FOR TESTING.
    METHODS datamatrix_reserved FOR TESTING.
    METHODS datamatrix_refused FOR TESTING.
    METHODS readme_example FOR TESTING.
    METHODS barcode_type_unknown FOR TESTING.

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

  METHOD box_frame.

    DATA(lo_label) = label_8( ).
    lo_label->box( x         = 2
                   y         = 2
                   width     = 96
                   height    = 46
                   thickness = '0.5' ).
    " a box without thickness: one dot
    lo_label->box( x      = 10
                   y      = 10
                   width  = 5
                   height = 5 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO16,16^GB768,368,4,B,0^FS\n| &&
                                              |^FO80,80^GB40,40,1,B,0^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD box_filled.

    " the thickness of half the height fills it; a thickness above the
    " width widens the box to it
    DATA(lo_label) = label_8( ).
    lo_label->box( x         = 5
                   y         = 20
                   width     = 30
                   height    = 10
                   thickness = 5 ).
    lo_label->box( x         = 50
                   y         = 20
                   width     = '0.25'
                   height    = 10
                   thickness = 1 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,160^GB240,80,40,B,0^FS\n| &&
                                              |^FO400,160^GB8,80,8,B,0^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD box_rounded.

    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 100
                                                      height     = 50
                                                      resolution = 12 ).
    lo_label->box( x         = 1
                   y         = 1
                   width     = 98
                   height    = 48
                   thickness = '0.3'
                   rounding  = 4 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO12,12^GB1176,576,4,B,4^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD box_rounding_unknown.

    TRY.
        label_8( )->box( x        = 1
                         y        = 1
                         width    = 10
                         height   = 10
                         rounding = 9 ).
        cl_abap_unit_assert=>fail( `a rounding of 9` ).
      CATCH zabaputil_cx_util_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD line_horizontal.

    " from right to left as from left to right
    DATA(lo_label) = label_8( ).
    lo_label->line( x1        = 2
                    y1        = 18
                    x2        = 98
                    y2        = 18
                    thickness = '0.3' ).
    lo_label->line( x1 = 60
                    y1 = 30
                    x2 = 40
                    y2 = 30 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO16,144^GB768,2,2,B,0^FS\n| &&
                                              |^FO320,240^GB160,1,1,B,0^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD line_vertical.

    DATA(lo_label) = label_8( ).
    lo_label->line( x1        = 50
                    y1        = 45
                    x2        = 50
                    y2        = 5
                    thickness = '0.5' ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO400,40^GB4,320,4,B,0^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD line_right_leaning.

    " from bottom left to top right, and the other way round
    DATA(lo_label) = label_8( ).
    lo_label->line( x1        = 10
                    y1        = 40
                    x2        = 30
                    y2        = 10
                    thickness = '0.5' ).
    lo_label->line( x1 = 30
                    y1 = 10
                    x2 = 10
                    y2 = 40 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO80,80^GD160,240,4,B,R^FS\n| &&
                                              |^FO80,80^GD160,240,1,B,R^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD line_left_leaning.

    " a box of 3 dots at least
    DATA(lo_label) = label_8( ).
    lo_label->line( x1 = 10
                    y1 = 10
                    x2 = 30
                    y2 = 40 ).
    lo_label->line( x1 = 10
                    y1 = 10
                    x2 = '10.25'
                    y2 = 20 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO80,80^GD160,240,1,B,L^FS\n| &&
                                              |^FO80,80^GD3,80,1,B,L^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD code128.

    " module 0.25 mm and 10 mm high by default: 2 and 80 dots
    DATA(lo_label) = label_8( ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-code128
                       x    = 5
                       y    = 22
                       data = `4711` ).
    lo_label->barcode( type   = `code128`
                       x      = 5
                       y      = 35
                       data   = `ABC-123`
                       height = 12
                       module = '0.375' ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,176^BY2^BCN,80,N,N,N,N^FD>;4711^FS\n| &&
                                              |^FO40,280^BY3^BCN,96,N,N,N,N^FD>:ABC-123^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD code128_rotated.

    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 100
                                                      height     = 50
                                                      resolution = 12 ).
    lo_label->barcode( type        = zabaputil_cl_util_label=>cs_barcode-code128
                       x           = 80
                       y           = 5
                       data        = `A12345678`
                       height      = 15
                       orientation = zabaputil_cl_util_label=>cs_orientation-rotated ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO960,60^BY3^BCR,180,N,N,N,N^FD>:A>512345678^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD code128_reserved.

    DATA(lo_label) = label_8( ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-code128
                       x    = 0
                       y    = 0
                       data = `A>B^C~D\E` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BY2^BCN,80,N,N,N,N^FH\\^FD>:A><B\\5EC\\7ED\\5CE^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD code128_refused.

    " a tab is no character of Code 128 B; parentheses ask for GS1-128
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-code128
                             x    = 0
                             y    = 0
                             data = |A{ cl_abap_char_utilities=>horizontal_tab }B| ).
        cl_abap_unit_assert=>fail( `a tab in Code 128` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-code128
                             x    = 0
                             y    = 0
                             data = `(00)34012345000000001` ).
        cl_abap_unit_assert=>fail( `GS1 data as Code 128` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*GS1_128*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD gs1_128.

    DATA(lo_label) = label_8( ).
    lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-gs1_128
                       x      = 5
                       y      = 22
                       height = 15
                       data   = `(00)34012345000000001` ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-gs1_128
                       x    = 5
                       y    = 40
                       data = `(02)04012345000009(37)24(10)LOT42` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,176^BY2^BCN,120,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
                                              |^FO40,320^BY2^BCN,80,N,N,N,N^FD>;>802040123450000093724>810>6LOT42^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD gs1_128_text.

    cl_abap_unit_assert=>assert_equals( exp = `(00)340123450000000017`
                                        act = zabaputil_cl_util_label=>gs1_text( `(00)34012345000000001` ) ).

  ENDMETHOD.

  METHOD gs1_128_refused.

    " no parentheses; an identifier GS1 does not know
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-gs1_128
                             x    = 0
                             y    = 0
                             data = `0034012345000000001` ).
        cl_abap_unit_assert=>fail( `GS1-128 without parentheses` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-gs1_128
                             x    = 0
                             y    = 0
                             data = `(23)12345` ).
        cl_abap_unit_assert=>fail( `the identifier 23` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD barcode_module_refused.

    " 0.1 mm is 1 dot at 8 dots per millimetre, 0.05 mm none; 1.5 mm are 12
    TRY.
        label_8( )->barcode( type   = zabaputil_cl_util_label=>cs_barcode-code128
                             x      = 0
                             y      = 0
                             data   = `4711`
                             module = '0.05' ).
        cl_abap_unit_assert=>fail( `a module of no dot` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type   = zabaputil_cl_util_label=>cs_barcode-code128
                             x      = 0
                             y      = 0
                             data   = `4711`
                             module = '1.5' ).
        cl_abap_unit_assert=>fail( `a module of 12 dots` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD barcode_type_unknown.

    TRY.
        label_8( )->barcode( type = `CODE39`
                             x    = 0
                             y    = 0
                             data = `4711` ).
        cl_abap_unit_assert=>fail( `Code 39` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD ean13.

    " 12 digits, or 13 with the right check digit: the printer gets the 12
    DATA(lo_label) = label_8( ).
    lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-ean13
                       x      = 10
                       y      = 10
                       height = 20
                       module = '0.33'
                       data   = `400638133393` ).
    lo_label->barcode( type        = zabaputil_cl_util_label=>cs_barcode-ean13
                       x           = 60
                       y           = 10
                       data        = ` 4006381333931 `
                       orientation = zabaputil_cl_util_label=>cs_orientation-inverted ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO80,80^BY3^BEN,160,N,N^FD400638133393^FS\n| &&
                                              |^FO480,80^BY2^BEI,80,N,N^FD400638133393^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD ean13_refused.

    " a wrong check digit; too few digits
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-ean13
                             x    = 0
                             y    = 0
                             data = `4006381333932` ).
        cl_abap_unit_assert=>fail( `a wrong check digit` ).
      CATCH zabaputil_cx_util_label_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_char_cp( exp = `*check digit*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-ean13
                             x    = 0
                             y    = 0
                             data = `12345` ).
        cl_abap_unit_assert=>fail( `five digits` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD qr.

    " a module of 0.5 mm by default: 4 dots; error correction M
    DATA(lo_label) = label_8( ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-qr
                       x    = 75
                       y    = 22
                       data = `https://example.com/p/4711` ).
    lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-qr
                       x      = 5
                       y      = 5
                       module = 1
                       ecc    = `h`
                       data   = `4711` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO600,176^BQN,2,4^FDMM,B0026https://example.com/p/4711^FS\n| &&
                                              |^FO40,40^BQN,2,8^FDHM,B00044711^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD qr_umlauts_reserved.

    " the length counts the bytes of UTF-8: ü and ß two each
    DATA(lo_label) = label_8( ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-qr
                       x    = 0
                       y    = 0
                       ecc  = `Q`
                       data = `Grüße` ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-qr
                       x    = 0
                       y    = 0
                       ecc  = `L`
                       data = `a^b~c` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BQN,2,4^FDQM,B0007Grüße^FS\n| &&
                                              |^FO0,0^BQN,2,4^FH\\^FDLM,B0005a\\5Eb\\7Ec^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD qr_refused.

    " an error correction X; a QR code turned
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-qr
                             x    = 0
                             y    = 0
                             ecc  = `X`
                             data = `4711` ).
        cl_abap_unit_assert=>fail( `the error correction X` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type        = zabaputil_cl_util_label=>cs_barcode-qr
                             x           = 0
                             y           = 0
                             orientation = zabaputil_cl_util_label=>cs_orientation-rotated
                             data        = `4711` ).
        cl_abap_unit_assert=>fail( `a QR code rotated` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD datamatrix.

    " ABC123 are five codewords in ASCII encodation (12 a pair of digits):
    " the square of 12 x 12 modules holds them
    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 50
                                                      height     = 30
                                                      resolution = 12 ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-datamatrix
                       x    = 5
                       y    = 5
                       data = `ABC123` ).
    lo_label->barcode( type        = zabaputil_cl_util_label=>cs_barcode-datamatrix
                       x           = 30
                       y           = 5
                       module      = 1
                       orientation = zabaputil_cl_util_label=>cs_orientation-bottom_up
                       data        = `Müller` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO60,60^BXN,6,200,12,12,,_^FDABC123^FS\n| &&
                                              |^FO360,60^BXB,12,200,14,14,,_^FDMüller^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD datamatrix_reserved.

    " the underscore is the escape character of the symbol: written twice
    DATA(lo_label) = label_8( ).
    lo_label->barcode( type = zabaputil_cl_util_label=>cs_barcode-datamatrix
                       x    = 0
                       y    = 0
                       data = `LOT_42^7` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BXN,4,200,14,14,,_^FH\\^FDLOT__42\\5E7^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD datamatrix_refused.

    " a character above U+00FF
    TRY.
        label_8( )->barcode( type = zabaputil_cl_util_label=>cs_barcode-datamatrix
                             x    = 0
                             y    = 0
                             data = `Łódź` ).
        cl_abap_unit_assert=>fail( `Ł in a Data Matrix` ).
      CATCH zabaputil_cx_util_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD readme_example.

    " the example of README.md, as it stands there
    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 100
                                                      height     = 50
                                                      resolution = 8 ).

    lo_label->box( x = 2 y = 2 width = 96 height = 46 thickness = '0.5' ).
    lo_label->text( x = 5 y = 5 height = 5 text = `ACME GmbH` ).
    lo_label->text( x = 5 y = 12 height = 3 text = `Bin 04-12-3 · Müllerstraße` ).
    lo_label->line( x1 = 2 y1 = 18 x2 = 98 y2 = 18 thickness = '0.3' ).
    lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-gs1_128
                       x      = 5
                       y      = 22
                       height = 15
                       data   = `(00)34012345000000001` ).
    lo_label->barcode( type   = zabaputil_cl_util_label=>cs_barcode-qr
                       x      = 75
                       y      = 22
                       module = '0.5'
                       data   = `https://example.com/p/4711` ).

    " the program for the printer
    DATA(lv_program) = lo_label->render( ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n| &&
              |^CI28\n| &&
              |^PW800\n| &&
              |^LL400\n| &&
              |^LH0,0\n| &&
              |^FO16,16^GB768,368,4,B,0^FS\n| &&
              |^FO40,40^A0N,40,40^FDACME GmbH^FS\n| &&
              |^FO40,96^A0N,24,24^FDBin 04-12-3 · Müllerstraße^FS\n| &&
              |^FO16,144^GB768,2,2,B,0^FS\n| &&
              |^FO40,176^BY2^BCN,120,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO600,176^BQN,2,4^FDMM,B0026https://example.com/p/4711^FS\n| &&
              |^XZ\n|
        act = lv_program ).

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
