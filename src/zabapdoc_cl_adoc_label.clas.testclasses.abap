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
    METHODS text_line_feed FOR TESTING.
    METHODS text_rotated FOR TESTING.
    METHODS text_reserved FOR TESTING.
    METHODS text_umlauts FOR TESTING.
    METHODS text_too_small FOR TESTING.
    METHODS text_orientation_unknown FOR TESTING.
    METHODS text_outside FOR TESTING.
    METHODS font_bitmap FOR TESTING.
    METHODS font_resolution FOR TESTING.
    METHODS font_unknown FOR TESTING.
    METHODS text_block FOR TESTING.
    METHODS text_block_escapes FOR TESTING.
    METHODS text_block_cr_lf FOR TESTING.
    METHODS text_block_white_space FOR TESTING.
    METHODS text_block_refused FOR TESTING.
    METHODS white_on_black FOR TESTING.
    METHODS color_unknown FOR TESTING.
    METHODS ellipse FOR TESTING.
    METHODS ellipse_refused FOR TESTING.
    METHODS copies FOR TESTING.
    METHODS copies_refused FOR TESTING.
    METHODS readable FOR TESTING.
    METHODS readable_gs1_128 FOR TESTING.
    METHODS readable_refused FOR TESTING.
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
    METHODS gs1_128_separator FOR TESTING.
    METHODS gs1_128_refused FOR TESTING.
    METHODS gs1_128_values FOR TESTING.
    METHODS gs1_128_characters FOR TESTING.
    METHODS beyond_the_printer FOR TESTING.
    METHODS barcode_module_refused FOR TESTING.
    METHODS ean13 FOR TESTING.
    METHODS ean13_refused FOR TESTING.
    METHODS qr FOR TESTING.
    METHODS qr_umlauts_reserved FOR TESTING.
    METHODS qr_line_feed FOR TESTING.
    METHODS qr_refused FOR TESTING.
    METHODS matrix_empty FOR TESTING.
    METHODS qr_module_24 FOR TESTING.
    METHODS datamatrix FOR TESTING.
    METHODS datamatrix_reserved FOR TESTING.
    METHODS datamatrix_controls FOR TESTING.
    METHODS datamatrix_refused FOR TESTING.
    METHODS readme_example FOR TESTING.
    METHODS image FOR TESTING.
    METHODS image_refused FOR TESTING.
    METHODS barcode_type_unknown FOR TESTING.

    "! The fields of the output: what lies between the frame and its end
    CLASS-METHODS fields
      IMPORTING
        label         TYPE REF TO zabapdoc_cl_adoc_label
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS label_8
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

ENDCLASS.


CLASS ltcl_label IMPLEMENTATION.

  METHOD product.

    cl_abap_unit_assert=>assert_equals( exp = `abap-label`
                                        act = zabapdoc_cl_adoc_label=>product ).

  ENDMETHOD.

  METHOD frame_8.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 100
                                                     height     = 50
                                                     resolution = 8 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW800\n^LL400\n^LH0,0\n^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD frame_12.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = '101.6'
                                                     height     = '152.4'
                                                     resolution = 12 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW1219\n^LL1829\n^LH0,0\n^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD frame_24.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 57
                                                     height     = 32
                                                     resolution = 24 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW1368\n^LL768\n^LH0,0\n^XZ\n|
        act = lo_label->render( ) ).

  ENDMETHOD.

  METHOD dots_rounding.

    " 12.48 dots down, 1.52 up, 0.48 to nothing
    cl_abap_unit_assert=>assert_equals( exp = 12
                                        act = zabapdoc_cl_adoc_label=>dots( mm         = '1.56'
                                                                            resolution = 8 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = zabapdoc_cl_adoc_label=>dots( mm         = '0.19'
                                                                            resolution = 8 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 0
                                        act = zabapdoc_cl_adoc_label=>dots( mm         = '0.04'
                                                                            resolution = 12 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2400
                                        act = zabapdoc_cl_adoc_label=>dots( mm         = 100
                                                                            resolution = 24 ) ).

  ENDMETHOD.

  METHOD resolution_unknown.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.

    TRY.
        zabapdoc_cl_adoc_label=>create( width      = 100
                                        height     = 50
                                        resolution = 6 ).
        cl_abap_unit_assert=>fail( `a resolution of 6 dots per millimetre is not supported` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*resolution 6*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD size_not_positive.

    TRY.
        zabapdoc_cl_adoc_label=>create( width      = 0
                                        height     = 50
                                        resolution = 8 ).
        cl_abap_unit_assert=>fail( `a label of no width` ).
      CATCH zabapdoc_cx_adoc_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD fields.

    DATA lv_all TYPE string.
    DATA lv_start TYPE i.
    DATA lv_end TYPE i.
    lv_all = label->render( ).
    lv_start = find( val = lv_all
                           sub = |^LH0,0\n| ) + 7.
    lv_end = find( val = lv_all
                         sub = |^XZ\n| ).
    result = substring( val = lv_all
                        off = lv_start
                        len = lv_end - lv_start ).

  ENDMETHOD.

  METHOD label_8.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 50
                                             resolution = 8 ).

  ENDMETHOD.

  METHOD text_plain.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = 5
                    text   = `ACME GmbH` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^A0N,40,40^FDACME GmbH^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_line_feed.

    " the printer skips a line feed in the data of a field: the words of
    " two lines would be printed as one
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = 5
                    text   = |ACME\nGmbH\r\nBerlin\tMitte| ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^A0N,40,40^FDACME GmbH Berlin Mitte^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_rotated.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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
                    orientation = zabapdoc_cl_adoc_label=>cs_orientation-inverted ).
    lo_label->text( x           = 1
                    y           = 40
                    height      = 2
                    text        = `up`
                    orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO80,16^A0R,20,16^FDBin 04^FS\n| &&
                                              |^FO720,360^A0I,24,24^FDExample AG^FS\n| &&
                                              |^FO8,320^A0B,16,16^FDup^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_reserved.

    " ^ and ~ start a command, \ is the hexadecimal indicator
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 0
                    y      = 0
                    height = 3
                    text   = `5^2 ~ C:\temp` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^A0N,24,24^FH\\^FD5\\5E2 \\7E C:\\5Ctemp^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_umlauts.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 12
                    height = 3
                    text   = `Café Zoë · Øresund` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,96^A0N,24,24^FDCafé Zoë · Øresund^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_too_small.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.

    " 1 mm are 8 dots, the printer needs 10
    TRY.
        label_8( )->text( x      = 0
                          y      = 0
                          height = 1
                          text   = `small` ).
        cl_abap_unit_assert=>fail( `a text of 8 dots` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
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
      CATCH zabapdoc_cx_adoc_label_error.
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
      CATCH zabapdoc_cx_adoc_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD font_bitmap.

    " A is 9 x 5 dots: 2.25 mm are 18 dots, twice the matrix, the width the
    " same multiple; G is 60 x 40: 7.5 mm once, a width of 10 mm twice
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = '2.25'
                    text   = `Bin 04`
                    font   = zabapdoc_cl_adoc_label=>cs_font-a ).
    lo_label->text( x      = 5
                    y      = 10
                    height = '7.5'
                    width  = 10
                    text   = `XL`
                    font   = `g` ).
    " a size below the matrix prints it once
    lo_label->text( x      = 5
                    y      = 20
                    height = '0.5'
                    text   = `tiny`
                    font   = zabapdoc_cl_adoc_label=>cs_font-d ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^AAN,18,10^FDBin 04^FS\n| &&
                                              |^FO40,80^AGN,60,80^FDXL^FS\n| &&
                                              |^FO40,160^ADN,18,10^FDtiny^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD font_resolution.

    " E and H have other matrices from 12 dots per millimetre on: 42 x 20
    " and 34 x 22
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 100
                                                     height     = 50
                                                     resolution = 12 ).
    lo_label->text( x      = 1
                    y      = 1
                    height = '3.5'
                    text   = `OCR-B`
                    font   = zabapdoc_cl_adoc_label=>cs_font-e ).
    lo_label->text( x           = 1
                    y           = 10
                    height      = 6
                    text        = `OCR-A`
                    font        = zabapdoc_cl_adoc_label=>cs_font-h
                    orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO12,12^AEN,42,20^FDOCR-B^FS\n| &&
                                              |^FO12,120^AHR,68,44^FDOCR-A^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD font_unknown.

    TRY.
        label_8( )->text( x      = 0
                          y      = 0
                          height = 3
                          text   = `x`
                          font   = `Z` ).
        cl_abap_unit_assert=>fail( `the font Z` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD text_block.

    " 30 mm wide, three lines, centred; 1 mm between the lines, justified
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text_block( x           = 5
                          y           = 5
                          block_width = 30
                          max_lines   = 3
                          height      = 3
                          align       = zabapdoc_cl_adoc_label=>cs_align-center
                          text        = `ACME GmbH, 1 Main Street, 12345 Example City` ).
    lo_label->text_block( x           = 50
                          y           = 5
                          block_width = 40
                          max_lines   = 4
                          height      = 3
                          spacing     = 1
                          align       = `j`
                          font        = zabapdoc_cl_adoc_label=>cs_font-d
                          text        = `Keep dry.` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^A0N,24,24^FB240,3,0,C,0| &&
                                              |^FDACME GmbH, 1 Main Street, 12345 Example City^FS\n| &&
                                              |^FO400,40^ADN,18,10^FB320,4,8,J,0^FDKeep dry.^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_block_escapes.

    " in a block a backslash is written twice and a line feed as \& - both
    " as hexadecimal values of the backslash
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text_block( x           = 0
                          y           = 0
                          block_width = 50
                          max_lines   = 2
                          height      = 3
                          text        = |C:\\temp\n^ok| ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^A0N,24,24^FB400,2,0,L,0^FH\\^FDC:\\5C\\5Ctemp\\5C&\\5Eok^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_block_cr_lf.

    " a line break of two characters is one, for the printer, the preview
    " and the model
    DATA lo_feed TYPE REF TO zabapdoc_cl_adoc_label.
    DATA lo_return TYPE REF TO zabapdoc_cl_adoc_label.
    lo_feed = label_8( )->text_block( x           = 0
                                            y           = 0
                                            block_width = 50
                                            max_lines   = 2
                                            height      = 3
                                            text        = |ACME\nGmbH| ).
    lo_return = label_8( )->text_block( x           = 0
                                              y           = 0
                                              block_width = 50
                                              max_lines   = 2
                                              height      = 3
                                              text        = |ACME\r\nGmbH| ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^A0N,24,24^FB400,2,0,L,0^FH\\^FDACME\\5C&GmbH^FS\n|
                                        act = fields( lo_return ) ).
    cl_abap_unit_assert=>assert_equals( exp = lo_feed->preview( )
                                        act = lo_return->preview( ) ).

  ENDMETHOD.

  METHOD text_block_white_space.

    " a carriage return alone ends a line as well, a tab is a blank
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text_block( x           = 0
                          y           = 0
                          block_width = 50
                          max_lines   = 2
                          height      = 5
                          text        = |ACME\tGmbH\rBerlin| ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^A0N,40,40^FB400,2,0,L,0^FH\\^FDACME GmbH\\5C&Berlin^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD text_block_refused.

    " no lines; an alignment X
    TRY.
        label_8( )->text_block( x           = 0
                                y           = 0
                                block_width = 50
                                max_lines   = 0
                                height      = 3
                                text        = `x` ).
        cl_abap_unit_assert=>fail( `a block of no lines` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->text_block( x           = 0
                                y           = 0
                                block_width = 50
                                max_lines   = 2
                                height      = 3
                                align       = `X`
                                text        = `x` ).
        cl_abap_unit_assert=>fail( `the alignment X` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD gs1_128_characters.

    " a blank, a hash or a letter with an accent in a lot number: GS1 has
    " no such characters
    DATA temp2 TYPE string_table.
    DATA temp1 LIKE temp2.
    DATA lv_data LIKE LINE OF temp1.
    CLEAR temp2.
    INSERT `(10)LOT 42` INTO TABLE temp2.
    INSERT `(21)A#1` INTO TABLE temp2.
    INSERT `(91)M^2` INTO TABLE temp2.
    INSERT `(91)M~2` INTO TABLE temp2.
    temp1 = temp2.
    LOOP AT temp1 INTO lv_data.
      TRY.
          label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                               x    = 0
                               y    = 0
                               data = lv_data ).
        CATCH zabapdoc_cx_adoc_label_error.
          CONTINUE.
      ENDTRY.
      cl_abap_unit_assert=>fail( lv_data ).
    ENDLOOP.

    " all of the others, and # in the identifier of a component
    label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                         x    = 0
                         y    = 0
                         data = `(10)A!"%&'*+,-.(21)/:;<=>?_z(8010)4012345#1` ).

  ENDMETHOD.

  METHOD beyond_the_printer.

    " more than 32000 dots, and more than an integer holds
    TRY.
        zabapdoc_cl_adoc_label=>create( width      = 100
                                        height     = '4000.1'
                                        resolution = 8 ).
        cl_abap_unit_assert=>fail( `a label of 4 metres` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->text( x      = 5
                          y      = '999999999999'
                          height = 3
                          text   = `x` ).
        cl_abap_unit_assert=>fail( `a text a million kilometres below` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->box( x      = 5
                         y      = 5
                         width  = '999999999999'
                         height = 5 ).
        cl_abap_unit_assert=>fail( `a box of that width` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->text_block( x           = 0
                                y           = 0
                                block_width = 1300
                                max_lines   = 2
                                height      = 3
                                text        = `x` ).
        cl_abap_unit_assert=>fail( `a block of more than 9999 dots` ).
      CATCH zabapdoc_cx_adoc_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD white_on_black.

    " a black box, a text printed in reverse on it, a white line through it;
    " a white box, a barcode printed in reverse
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->box( x = 5 y = 5 width = 40 height = 10 thickness = 5 ).
    lo_label->text( x = 6 y = 6 height = 4 text = `SALE` reverse = abap_true ).
    lo_label->line( x1 = 5 y1 = 12 x2 = 45 y2 = 12 thickness = '0.5' color = `w` ).
    lo_label->box( x = 30 y = 30 width = 10 height = 10 thickness = 1
                   color = zabapdoc_cl_adoc_label=>cs_color-white ).
    lo_label->barcode( type    = zabapdoc_cl_adoc_label=>cs_barcode-code128
                       x       = 5
                       y       = 30
                       data    = `4711`
                       reverse = abap_true ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^GB320,80,40,B,0^FS\n| &&
                                              |^FO48,48^FR^A0N,32,32^FDSALE^FS\n| &&
                                              |^FO40,96^GB320,4,4,W,0^FS\n| &&
                                              |^FO240,240^GB80,80,8,W,0^FS\n| &&
                                              |^FO40,240^FR^BY2^BCN,80,N,N,N,N^FD>;4711^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD color_unknown.

    TRY.
        label_8( )->box( x = 0 y = 0 width = 5 height = 5 color = `R` ).
        cl_abap_unit_assert=>fail( `the colour R` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD ellipse.

    " an ellipse, a circle (the same width and height), a thin ring of two
    " dots, a white disc
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->ellipse( x = 5 y = 5 width = 30 height = 15 thickness = '0.5' ).
    lo_label->ellipse( x = 40 y = 5 width = 15 height = 15 thickness = 1 ).
    lo_label->ellipse( x = 60 y = 5 width = 10 height = 5 ).
    lo_label->ellipse( x = 75 y = 5 width = 10 height = 10 thickness = 5 color = `W` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^GE240,120,4,B^FS\n| &&
                                              |^FO320,40^GC120,8,B^FS\n| &&
                                              |^FO480,40^GE80,40,2,B^FS\n| &&
                                              |^FO600,40^GC80,40,W^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD ellipse_refused.

    " less than 3 dots
    TRY.
        label_8( )->ellipse( x = 0 y = 0 width = '0.25' height = 5 ).
        cl_abap_unit_assert=>fail( `an ellipse of 2 dots` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD copies.

    " three labels: the print quantity before the end of the format; one is
    " the printer's default and is not written
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x = 5 y = 5 height = 5 text = `ACME GmbH` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW800\n^LL400\n^LH0,0\n^FO40,40^A0N,40,40^FDACME GmbH^FS\n^PQ3\n^XZ\n|
        act = lo_label->copies( 3 )->render( ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n^CI28\n^PW800\n^LL400\n^LH0,0\n^FO40,40^A0N,40,40^FDACME GmbH^FS\n^XZ\n|
        act = lo_label->copies( 1 )->render( ) ).

  ENDMETHOD.

  METHOD copies_refused.

    TRY.
        label_8( )->copies( 0 ).
        cl_abap_unit_assert=>fail( `no copies` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD readable.

    " the text below and above the bars, in the scalable font at 2.5 mm
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-code128
                       x        = 5
                       y        = 5
                       data     = `4711`
                       readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
    lo_label->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                       x        = 50
                       y        = 5
                       data     = `400638133393`
                       readable = `a` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^A0N,20,20^BY2^BCN,80,Y,N,N,N^FD>;4711^FS\n| &&
                                              |^FO400,40^A0N,20,20^BY2^BEN,80,Y,Y^FD400638133393^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD readable_gs1_128.

    " the text with the parentheses of the identifiers: a field of its own,
    " centred along the 156 modules of the symbol; above the bars, left of
    " the turned ones, in reverse both
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x        = 5
                       y        = 5
                       data     = `(00)34012345000000001`
                       readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
    lo_label->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x        = 5
                       y        = 20
                       data     = `(00)34012345000000001`
                       reverse  = abap_true
                       readable = zabapdoc_cl_adoc_label=>cs_readable-above ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x           = 60
                       y           = 5
                       data        = `(00)34012345000000001`
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated
                       readable    = zabapdoc_cl_adoc_label=>cs_readable-below ).
    " no room above the bars: the line of the printer
    lo_label->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x        = 5
                       y        = 1
                       data     = `(00)34012345000000001`
                       readable = zabapdoc_cl_adoc_label=>cs_readable-above ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^FO40,40^BY2^BCN,80,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO40,122^A0N,20,20^FB312,1,0,C,0^FD(00)340123450000000017^FS\n| &&
              |^FO40,160^FR^BY2^BCN,80,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO40,138^FR^A0N,20,20^FB312,1,0,C,0^FD(00)340123450000000017^FS\n| &&
              |^FO502,40^BY2^BCR,80,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO480,40^A0R,20,20^FB312,1,0,C,0^FD(00)340123450000000017^FS\n| &&
              |^FO40,8^A0N,20,20^BY2^BCN,80,Y,Y,N,N^FD>;>800340123450000000017^FS\n|
        act = fields( lo_label ) ).

    " a text wider than its bars has a wider block about the same middle
    lo_label = label_8( ).
    lo_label->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x        = 50
                       y        = 5
                       data     = `(00)34012345000000001`
                       module   = '0.13'
                       readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
    cl_abap_unit_assert=>assert_equals(
        exp = |^FO400,40^BY1^BCN,80,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO346,122^A0N,20,20^FB265,1,0,C,0^FD(00)340123450000000017^FS\n|
        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD readable_refused.

    " no text with a matrix code
    TRY.
        label_8( )->barcode( type     = zabapdoc_cl_adoc_label=>cs_barcode-qr
                             x        = 0
                             y        = 0
                             data     = `4711`
                             readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
        cl_abap_unit_assert=>fail( `a text with a QR code` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD box_frame.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 100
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
      CATCH zabapdoc_cx_adoc_label_error.
        RETURN.
    ENDTRY.

  ENDMETHOD.

  METHOD line_horizontal.

    " from right to left as from left to right
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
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
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128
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

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 100
                                                     height     = 50
                                                     resolution = 12 ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-code128
                       x           = 80
                       y           = 5
                       data        = `A12345678`
                       height      = 15
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO960,60^BY3^BCR,180,N,N,N,N^FD>:A>512345678^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD code128_reserved.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128
                       x    = 0
                       y    = 0
                       data = `A>B^C~D\E` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BY2^BCN,80,N,N,N,N^FH\\^FD>:A>0B\\5EC\\7ED\\5CE^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD code128_refused.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.

    " a tab is no character of Code 128 B; parentheses ask for GS1-128
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128
                             x    = 0
                             y    = 0
                             data = |A{ cl_abap_char_utilities=>horizontal_tab }B| ).
        cl_abap_unit_assert=>fail( `a tab in Code 128` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128
                             x    = 0
                             y    = 0
                             data = `(00)34012345000000001` ).
        cl_abap_unit_assert=>fail( `GS1 data as Code 128` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*GS1_128*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.

  ENDMETHOD.

  METHOD gs1_128.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x      = 5
                       y      = 22
                       height = 15
                       data   = `(00)34012345000000001` ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x    = 5
                       y    = 40
                       data = `(02)04012345000009(37)24(10)LOT42` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,176^BY2^BCN,120,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
                                              |^FO40,320^BY2^BCN,80,N,N,N,N^FD>;>802040123450000093724>810>6LOT42^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD gs1_128_separator.

    " FNC1 (>8) behind the country, whose length a scanner does not know, and
    " none behind the location number
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       data   = `(422)276(414)4012345000009(710)12345678`
                       x      = 5
                       y      = 5
                       height = 10 ).
    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^BY2^BCN,80,N,N,N,N^FD>;>8422276>841440123450000097101234567>68^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD gs1_128_text.

    cl_abap_unit_assert=>assert_equals( exp = `(00)340123450000000017`
                                        act = zabapdoc_cl_adoc_label=>gs1_text( `(00)34012345000000001` ) ).

  ENDMETHOD.

  METHOD gs1_128_refused.

    " no parentheses; an identifier GS1 does not know
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                             x    = 0
                             y    = 0
                             data = `0034012345000000001` ).
        cl_abap_unit_assert=>fail( `GS1-128 without parentheses` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                             x    = 0
                             y    = 0
                             data = `(23)12345` ).
        cl_abap_unit_assert=>fail( `the identifier 23` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD gs1_128_values.

    " a value GS1 does not allow makes a barcode the receiver rejects: a
    " wrong check digit, too few digits, a letter, a day that does not exist
    DATA temp4 TYPE string_table.
    DATA temp2 LIKE temp4.
    DATA lv_data LIKE LINE OF temp2.
    CLEAR temp4.
    INSERT `(00)340123450000000018` INTO TABLE temp4.
    INSERT `(00)12345` INTO TABLE temp4.
    INSERT `(01)0950600013435X` INTO TABLE temp4.
    INSERT `(17)260230` INTO TABLE temp4.
    INSERT `(10)123456789012345678901` INTO TABLE temp4.
    temp2 = temp4.
    LOOP AT temp2 INTO lv_data.
      TRY.
          label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                               x    = 0
                               y    = 0
                               data = lv_data ).
        CATCH zabapdoc_cx_adoc_label_error.
          CONTINUE.
      ENDTRY.
      cl_abap_unit_assert=>fail( lv_data ).
    ENDLOOP.

    " right ones are taken, with and without the check digit
    label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                         x    = 0
                         y    = 0
                         data = `(00)340123450000000017` ).
    label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                         x    = 0
                         y    = 0
                         data = `(02)0401234500000(37)24(17)260200(10)LOT42` ).

  ENDMETHOD.

  METHOD barcode_module_refused.

    " 0.1 mm is 1 dot at 8 dots per millimetre, 0.05 mm none; 1.5 mm are 12
    TRY.
        label_8( )->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-code128
                             x      = 0
                             y      = 0
                             data   = `4711`
                             module = '0.05' ).
        cl_abap_unit_assert=>fail( `a module of no dot` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-code128
                             x      = 0
                             y      = 0
                             data   = `4711`
                             module = '1.5' ).
        cl_abap_unit_assert=>fail( `a module of 12 dots` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD barcode_type_unknown.

    TRY.
        label_8( )->barcode( type = `CODE39`
                             x    = 0
                             y    = 0
                             data = `4711` ).
        cl_abap_unit_assert=>fail( `Code 39` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD ean13.

    " 12 digits, or 13 with the right check digit: the printer gets the 12
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                       x      = 10
                       y      = 10
                       height = 20
                       module = '0.33'
                       data   = `400638133393` ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                       x           = 60
                       y           = 10
                       data        = ` 4006381333931 `
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-inverted ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO80,80^BY3^BEN,160,N,N^FD400638133393^FS\n| &&
                                              |^FO480,80^BY2^BEI,80,N,N^FD400638133393^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD ean13_refused.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_label_error.

    " a wrong check digit; too few digits
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                             x    = 0
                             y    = 0
                             data = `4006381333932` ).
        cl_abap_unit_assert=>fail( `a wrong check digit` ).
      CATCH zabapdoc_cx_adoc_label_error INTO lx_error.
        cl_abap_unit_assert=>assert_char_cp( exp = `*check digit*`
                                             act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                             x    = 0
                             y    = 0
                             data = `12345` ).
        cl_abap_unit_assert=>fail( `five digits` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD qr.

    " a module of 0.5 mm by default: 4 dots; error correction M
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 75
                       y    = 22
                       data = `https://example.com/p/4711` ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x      = 5
                       y      = 5
                       module = 1
                       ecc    = `h`
                       data   = `4711` ).
    " the error correction without blanks, as the copy reads it
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 5
                       y    = 5
                       ecc  = ` q `
                       data = `4711` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO600,176^BQN,2,4^FDMM,B0026https://example.com/p/4711^FS\n| &&
                                              |^FO40,40^BQN,2,8^FDHM,B00044711^FS\n| &&
                                              |^FO40,40^BQN,2,4^FDQM,B00044711^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD qr_umlauts_reserved.

    " the length counts the bytes of UTF-8: é and ë two each
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 0
                       y    = 0
                       ecc  = `Q`
                       data = `Café Zoë` ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 0
                       y    = 0
                       ecc  = `L`
                       data = `a^b~c` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BQN,2,4^FDQM,B0010Café Zoë^FS\n| &&
                                              |^FO0,0^BQN,2,4^FH\\^FDLM,B0005a\\5Eb\\7Ec^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD qr_line_feed.

    " the printer skips line feeds in the data of a field: as they are, the
    " symbol would lose them and hold fewer bytes than its length says
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 0
                       y    = 0
                       data = |BCD\n002\r\nC:\\| ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BQN,2,4^FH\\^FDMM,B0012BCD\\0A002\\0D\\0AC:\\5C^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD matrix_empty.

    " a matrix code without data is no symbol a scanner reads: the label is
    " printed without it, in reverse too
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp1 TYPE xsdboolean.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 0
                       y    = 0
                       data = `` ).
    lo_label->barcode( type    = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                       x       = 0
                       y       = 0
                       data    = ``
                       reverse = abap_true ).

    cl_abap_unit_assert=>assert_initial( fields( lo_label ) ).
    temp1 = boolc( lo_label->preview( ) CS `<path` ).
    cl_abap_unit_assert=>assert_false( temp1 ).

  ENDMETHOD.

  METHOD qr_refused.

    " an error correction X; a QR code turned
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                             x    = 0
                             y    = 0
                             ecc  = `X`
                             data = `4711` ).
        cl_abap_unit_assert=>fail( `the error correction X` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        label_8( )->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-qr
                             x           = 0
                             y           = 0
                             orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated
                             data        = `4711` ).
        cl_abap_unit_assert=>fail( `a QR code rotated` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD qr_module_24.

    " 0.5 mm would be 12 dots - the default is 10, the most the printer takes
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 40
                                                     height     = 20
                                                     resolution = 24 ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x    = 1
                       y    = 1
                       data = `4711` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO24,24^BQN,2,10^FDMM,B00044711^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD datamatrix.

    " ABC123 are five codewords in ASCII encodation (12 a pair of digits):
    " the square of 12 x 12 modules holds them
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 50
                                                     height     = 30
                                                     resolution = 12 ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                       x    = 5
                       y    = 5
                       data = `ABC123` ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                       x           = 30
                       y           = 5
                       module      = 1
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up
                       data        = `Élysée` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO60,60^BXN,6,200,12,12,,_^FDABC123^FS\n| &&
                                              |^FO360,60^BXB,12,200,14,14,,_^FDÉlysée^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD datamatrix_reserved.

    " the underscore is the escape character of the symbol: written twice
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                       x    = 0
                       y    = 0
                       data = `LOT_42^7` ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BXN,4,200,14,14,,_^FH\\^FDLOT__42\\5E7^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD datamatrix_controls.

    " the separators of an ISO 15434 message, a group separator and a tab
    DATA temp3 TYPE xstring.
    DATA lv_group TYPE string.
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    temp3 = `1D`.
    lv_group = zabapdoc_cl_adoc_label_ctx=>conv_get_string_by_xstring( temp3 ).
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                       x    = 0
                       y    = 0
                       data = |1T{ lv_group }A\tB| ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO0,0^BXN,4,200,14,14,,_^FH\\^FD1T\\1DA\\09B^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD datamatrix_refused.

    " a character above U+00FF
    TRY.
        label_8( )->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                             x    = 0
                             y    = 0
                             data = `Łódź` ).
        cl_abap_unit_assert=>fail( `Ł in a Data Matrix` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD image.

    " ten dots wide: two bytes a row, six bytes in all - FFC0 8040 FFC0,
    " compressed: white to the end of a row a comma, a repeated row a colon
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp4 TYPE string_table.
    lo_label = label_8( ).
    CLEAR temp4.
    INSERT `1111111111` INTO TABLE temp4.
    INSERT `1000000001` INTO TABLE temp4.
    INSERT `1111111111` INTO TABLE temp4.
    lo_label->image( x    = 5
                     y    = 5
                     rows = temp4 ).

    cl_abap_unit_assert=>assert_equals( exp = |^FO40,40^GFA,6,6,2,FFC,804,FFC,^FS\n|
                                        act = fields( lo_label ) ).

  ENDMETHOD.

  METHOD image_refused.
        DATA temp6 TYPE string_table.

    TRY.
        CLEAR temp6.
        INSERT `11` INTO TABLE temp6.
        INSERT `1` INTO TABLE temp6.
        label_8( )->image( x    = 0
                           y    = 0
                           rows = temp6 ).
        cl_abap_unit_assert=>fail( `rows of different lengths` ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD readme_example.

    " the example of README.md, as it stands there
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA lv_program TYPE string.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 100
                                                     height     = 50
                                                     resolution = 8 ).

    lo_label->box( x = 2 y = 2 width = 96 height = 46 thickness = '0.5' ).
    lo_label->text( x = 5 y = 5 height = 5 text = `ACME GmbH` ).
    lo_label->text( x = 5 y = 12 height = 3 text = `Bin 04-12-3 · Café Zoë` ).
    lo_label->line( x1 = 2 y1 = 18 x2 = 98 y2 = 18 thickness = '0.3' ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x      = 5
                       y      = 22
                       height = 15
                       data   = `(00)34012345000000001` ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x      = 75
                       y      = 22
                       module = '0.5'
                       data   = `https://example.com/p/4711` ).

    " the program for the printer
    lv_program = lo_label->render( ).

    cl_abap_unit_assert=>assert_equals(
        exp = |^XA\n| &&
              |^CI28\n| &&
              |^PW800\n| &&
              |^LL400\n| &&
              |^LH0,0\n| &&
              |^FO16,16^GB768,368,4,B,0^FS\n| &&
              |^FO40,40^A0N,40,40^FDACME GmbH^FS\n| &&
              |^FO40,96^A0N,24,24^FDBin 04-12-3 · Café Zoë^FS\n| &&
              |^FO16,144^GB768,2,2,B,0^FS\n| &&
              |^FO40,176^BY2^BCN,120,N,N,N,N^FD>;>800340123450000000017^FS\n| &&
              |^FO600,176^BQN,2,4^FDMM,B0026https://example.com/p/4711^FS\n| &&
              |^XZ\n|
        act = lv_program ).

  ENDMETHOD.

  METHOD get_model.

    DATA ls_label TYPE zabapdoc_cl_adoc_label=>ty_s_label.
    ls_label = zabapdoc_cl_adoc_label=>create( width      = '62.5'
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

"! The sample labels: the unit tests check them, and
"! .github/scripts/label-preview.mjs writes their SVG for the workflow
"! label_preview, which parses and draws every one. A new sample is added
"! here, and nowhere else.
CLASS ltcl_samples DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.

    TYPES:
      BEGIN OF ty_s_sample,
        name  TYPE string,
        label TYPE REF TO zabapdoc_cl_adoc_label,
      END OF ty_s_sample.
    TYPES ty_t_sample TYPE STANDARD TABLE OF ty_s_sample WITH DEFAULT KEY.

    CLASS-METHODS samples
      RETURNING
        VALUE(result) TYPE ty_t_sample.

  PRIVATE SECTION.

    METHODS every_sample FOR TESTING.
    METHODS readme_preview FOR TESTING.

    CLASS-METHODS readme
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS texts
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS graphics
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS barcodes
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS rotated
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS small_24
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS image
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS blocks
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS filled
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

ENDCLASS.


CLASS ltcl_samples IMPLEMENTATION.

  METHOD samples.

    DATA temp8 TYPE ltcl_samples=>ty_t_sample.
    DATA temp9 LIKE LINE OF temp8.
    CLEAR temp8.
    temp9-name = `readme`.
    temp9-label = readme( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `texts`.
    temp9-label = texts( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `graphics`.
    temp9-label = graphics( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `barcodes`.
    temp9-label = barcodes( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `rotated`.
    temp9-label = rotated( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `small-24`.
    temp9-label = small_24( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `image`.
    temp9-label = image( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `blocks`.
    temp9-label = blocks( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `template`.
    temp9-label = filled( ).
    INSERT temp9 INTO TABLE temp8.
    temp9-name = `demo`.
    temp9-label = zabapdoc_cl_adoc_label_demo=>label( ).
    INSERT temp9 INTO TABLE temp8.
    result = temp8.

  ENDMETHOD.

  METHOD every_sample.

    " a program and an SVG for every sample, each closed
    DATA temp10 TYPE ltcl_samples=>ty_t_sample.
    DATA ls_sample LIKE LINE OF temp10.
      DATA lv_program TYPE string.
      DATA lv_svg TYPE string.
    temp10 = samples( ).
    LOOP AT temp10 INTO ls_sample.
      lv_program = ls_sample-label->render( ).
      lv_svg = ls_sample-label->preview( ).
      cl_abap_unit_assert=>assert_equals( exp = `^XA`
                                          act = substring( val = lv_program
                                                           len = 3 )
                                          msg = ls_sample-name ).
      cl_abap_unit_assert=>assert_equals( exp = |^XZ\n|
                                          act = substring( val = lv_program
                                                           off = strlen( lv_program ) - 4 )
                                          msg = ls_sample-name ).
      cl_abap_unit_assert=>assert_equals( exp = `<svg `
                                          act = substring( val = lv_svg
                                                           len = 5 )
                                          msg = ls_sample-name ).
      cl_abap_unit_assert=>assert_equals( exp = |</svg>\n|
                                          act = substring( val = lv_svg
                                                           off = strlen( lv_svg ) - 7 )
                                          msg = ls_sample-name ).
      " one line of SVG per element, and the frame of three
      cl_abap_unit_assert=>assert_equals( exp = lines( ls_sample-label->get( )-t_element ) + 3
                                          act = count( val = lv_svg
                                                       sub = |\n| )
                                          msg = ls_sample-name ).
    ENDLOOP.

  ENDMETHOD.

  METHOD readme_preview.

    " the example of README.md: what preview( ) gives, line by line - the
    " paths of the two barcodes by their start only, compared in ltcl_svg
    DATA temp11 TYPE string_table.
    DATA lt_exp LIKE temp11.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_act TYPE temp1.
    DATA lv_exp LIKE LINE OF lt_exp.
      FIELD-SYMBOLS <temp13> LIKE LINE OF lt_act.
      DATA temp14 LIKE sy-tabix.
    CLEAR temp11.
    INSERT `<svg xmlns="http://www.w3.org/2000/svg" width="100mm" height="50mm" viewBox="0 0 800 400">` INTO TABLE temp11.
    INSERT `<rect width="800" height="400" fill="#fff"/>` INTO TABLE temp11.
    INSERT `<rect x="18" y="18" width="764" height="364" fill="none" stroke="#000" stroke-width="4"/>` INTO TABLE temp11.
    INSERT `<text transform="translate(40,40)" y="32" *>ACME GmbH</text>` INTO TABLE temp11.
    INSERT `<text transform="translate(40,96)" y="19.2" *>Bin 04-12-3 · Café Zoë</text>` INTO TABLE temp11.
    INSERT `<rect x="16" y="144" width="768" height="2" fill="#000"/>` INTO TABLE temp11.
    INSERT `<path transform="translate(40,176)" d="M0 0h4v120h-4z*" fill="#000"/>` INTO TABLE temp11.
    INSERT `<path transform="translate(600,186)" d="M0 0h28v4h-28z*" fill="#000"/>` INTO TABLE temp11.
    INSERT `</svg>` INTO TABLE temp11.
    INSERT `` INTO TABLE temp11.
    lt_exp = temp11.

    SPLIT readme( )->preview( ) AT |\n| INTO TABLE lt_act.
    IF lines( lt_act ) < lines( lt_exp ).
      " SPLIT leaves out the empty part behind the last line feed
      INSERT `` INTO TABLE lt_act.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = lines( lt_exp )
                                        act = lines( lt_act ) ).
    " # is the escape character of a pattern
    LOOP AT lt_exp INTO lv_exp.
      temp14 = sy-tabix.
      READ TABLE lt_act INDEX sy-tabix ASSIGNING <temp13>.
      sy-tabix = temp14.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      cl_abap_unit_assert=>assert_char_cp( exp = replace( val  = lv_exp
                                                          sub  = `#`
                                                          with = `##`
                                                          occ  = 0 )
                                           act = <temp13> ).
    ENDLOOP.

  ENDMETHOD.

  METHOD readme.

    " the example of README.md
    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 50
                                             resolution = 8 ).
    result->box( x = 2 y = 2 width = 96 height = 46 thickness = '0.5' ).
    result->text( x = 5 y = 5 height = 5 text = `ACME GmbH` ).
    result->text( x = 5 y = 12 height = 3 text = `Bin 04-12-3 · Café Zoë` ).
    result->line( x1 = 2 y1 = 18 x2 = 98 y2 = 18 thickness = '0.3' ).
    result->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                     x      = 5
                     y      = 22
                     height = 15
                     data   = `(00)34012345000000001` ).
    result->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-qr
                     x      = 75
                     y      = 22
                     module = '0.5'
                     data   = `https://example.com/p/4711` ).

  ENDMETHOD.

  METHOD texts.

    " the four orientations, narrow and wide characters, what XML and the
    " printer language reserve, characters beyond ASCII
    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 60
                                             resolution = 8 ).
    result->box( x = 1 y = 1 width = 98 height = 58 thickness = '0.25' ).
    result->text( x = 20 y = 4 height = 6 text = `Example AG` ).
    result->text( x = 20 y = 12 height = 4 width = 3 text = `narrow characters` ).
    result->text( x = 20 y = 18 height = 4 width = 6 text = `wide` ).
    result->text( x = 20 y = 25 height = 3 text = `<A & "B"> 5^2 ~ C:\temp` ).
    result->text( x = 20 y = 31 height = 3 text = `Café Zoë · Øresund · Łódź` ).
    result->text( x = 20 y = 37 height = '2.25' text = `font A twice: Bin 04-12-3` font = `A` ).
    result->text( x = 20 y = 42 height = '3.5' text = `font E: 4006381333931` font = `E` ).
    result->text( x           = 15
                  y           = 4
                  height      = 3
                  text        = `rotated`
                  orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated ).
    " the field lies right of and below its origin, whichever way it is
    " turned: as on the printer
    result->text( x           = 5
                  y           = 30
                  height      = 3
                  text        = `bottom up`
                  orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up ).
    result->text( x           = 60
                  y           = 50
                  height      = 4
                  text        = `inverted`
                  orientation = zabapdoc_cl_adoc_label=>cs_orientation-inverted ).

  ENDMETHOD.

  METHOD graphics.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 50
                                             resolution = 12 ).
    result->box( x = 2 y = 2 width = 96 height = 46 thickness = '0.5' rounding = 2 ).
    result->box( x = 6 y = 6 width = 20 height = 12 thickness = 1 ).
    result->box( x = 30 y = 6 width = 20 height = 12 thickness = 6 ).
    result->box( x = 54 y = 6 width = 20 height = 12 thickness = 1 rounding = 8 ).
    result->box( x = 78 y = 6 width = 16 height = 12 thickness = 6 rounding = 4 ).
    result->line( x1 = 6 y1 = 24 x2 = 94 y2 = 24 thickness = '0.5' ).
    result->line( x1 = 50 y1 = 26 x2 = 50 y2 = 44 thickness = '0.5' ).
    result->line( x1 = 6 y1 = 44 x2 = 40 y2 = 28 thickness = 1 ).
    result->line( x1 = 60 y1 = 28 x2 = 94 y2 = 44 thickness = 1 ).
    result->ellipse( x = 56 y = 30 width = 18 height = 12 thickness = '0.5' ).
    result->ellipse( x = 78 y = 30 width = 12 height = 12 thickness = 6 ).
    " white on black: a text and a barcode printed in reverse, a white line
    result->box( x = 6 y = 30 width = 40 height = 12 thickness = 6 ).
    result->text( x = 8 y = 31 height = 4 text = `SALE -20%` reverse = abap_true ).
    result->line( x1 = 6 y1 = 36 x2 = 46 y2 = 36 thickness = '0.3' color = `W` ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128 x = 8 y = 37 height = 4 data = `4711`
                     reverse = abap_true ).

  ENDMETHOD.

  METHOD barcodes.

    " the five barcodes, each with its data below
    result = zabapdoc_cl_adoc_label=>create( width      = 150
                                             height     = 100
                                             resolution = 8 ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128 x = 5 y = 5 data = `ACME-4711-Bin 04` ).
    result->text( x = 5 y = 16 height = 3 text = `ACME-4711-Bin 04` ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128 x = 5 y = 25 height = 15
                     data = `(02)04012345000009(37)24(10)LOT42` ).
    result->text( x = 5 y = 41 height = 3
                  text = zabapdoc_cl_adoc_label=>gs1_text( `(02)04012345000009(37)24(10)LOT42` ) ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-ean13 x = 5 y = 50 height = 20 module = '0.33'
                     data = `400638133393` ).
    result->text( x = 5 y = 71 height = 3 text = `4006381333931` ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr x = 100 y = 5
                     data = `https://example.com/p/4711` ).
    result->text( x = 100 y = 21 height = 3 text = `QR` ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix x = 100 y = 30 module = '0.75'
                     data = `ACME 4711 LOT42` ).
    result->text( x = 100 y = 44 height = 3 text = `Data Matrix` ).
    " the text printed by the printer, below and above the bars
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128 x = 60 y = 50 data = `BIN-04-12-3`
                     readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-ean13 x = 100 y = 65 height = 15
                     data = `400638133393` readable = zabapdoc_cl_adoc_label=>cs_readable-above ).

  ENDMETHOD.

  METHOD rotated.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 100
                                             resolution = 12 ).
    result->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-code128
                     x           = 5
                     y           = 5
                     data        = `4711`
                     orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated ).
    result->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                     x           = 20
                     y           = 5
                     data        = `400638133393`
                     orientation = zabapdoc_cl_adoc_label=>cs_orientation-inverted ).
    result->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                     x           = 5
                     y           = 40
                     data        = `(00)34012345000000001`
                     orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up ).
    result->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                     x           = 60
                     y           = 60
                     data        = `ACME`
                     orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up ).

  ENDMETHOD.

  METHOD small_24.

    " a small label at 24 dots per millimetre
    result = zabapdoc_cl_adoc_label=>create( width      = 40
                                             height     = 20
                                             resolution = 24 ).
    result->box( x = 1 y = 1 width = 38 height = 18 thickness = '0.2' rounding = 3 ).
    result->text( x = 3 y = 3 height = 3 text = `Bin 04-12-3` ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128 x = 3 y = 8 height = 8 module = '0.25'
                     data = `041203` ).
    result->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-qr x = 27 y = 4 ecc = `L`
                     data = `041203` ).

  ENDMETHOD.

  METHOD image.

    " a bitmap of 40 x 40 dots: a frame, a diagonal and a filled square
    DATA lt_row TYPE string_table.
    DATA lv_row TYPE string.
      DATA lv_y TYPE i.
        DATA lv_x TYPE i.

    DO 40 TIMES.
      lv_y = sy-index - 1.
      CLEAR lv_row.
      DO 40 TIMES.
        lv_x = sy-index - 1.
        IF lv_x < 2 OR lv_x > 37 OR lv_y < 2 OR lv_y > 37 OR lv_x = lv_y
            OR ( lv_x BETWEEN 24 AND 33 AND lv_y BETWEEN 6 AND 15 ).
          lv_row = lv_row && `1`.
        ELSE.
          lv_row = lv_row && `0`.
        ENDIF.
      ENDDO.
      INSERT lv_row INTO TABLE lt_row.
    ENDDO.

    result = zabapdoc_cl_adoc_label=>create( width      = 50
                                             height     = 25
                                             resolution = 8 ).
    result->image( x = 2 y = 2 rows = lt_row ).
    result->text( x = 10 y = 3 height = 4 text = `ACME GmbH` ).

  ENDMETHOD.

  METHOD blocks.

    " the four alignments in boxes of the width of their blocks
    DATA lv_text TYPE string.
    lv_text = `Keep dry and away from heat. Store at 5 to 25 °C. Example AG, 1 Main Street`.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 60
                                             resolution = 12 ).
    result->box( x = 4 y = 4 width = 44 height = 24 ).
    result->text_block( x = 5 y = 5 block_width = 42 max_lines = 5 height = 3 text = lv_text ).
    result->box( x = 52 y = 4 width = 44 height = 24 ).
    result->text_block( x = 53 y = 5 block_width = 42 max_lines = 5 height = 3 text = lv_text
                        align = zabapdoc_cl_adoc_label=>cs_align-center ).
    result->box( x = 4 y = 32 width = 44 height = 24 ).
    result->text_block( x = 5 y = 33 block_width = 42 max_lines = 5 height = 3 text = lv_text
                        align = zabapdoc_cl_adoc_label=>cs_align-right ).
    result->box( x = 52 y = 32 width = 44 height = 24 ).
    result->text_block( x = 53 y = 33 block_width = 42 max_lines = 5 height = 3 text = lv_text
                        align = zabapdoc_cl_adoc_label=>cs_align-justified ).

  ENDMETHOD.

  METHOD filled.

    " a template of a pallet label, filled
    DATA lo_template TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp15 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_t_value.
    DATA temp16 LIKE LINE OF temp15.
    lo_template = zabapdoc_cl_adoc_label=>template( width      = 100
                                                          height     = 60
                                                          resolution = 8 ).
    lo_template->box( x = 1 y = 1 width = 98 height = 58 thickness = '0.5' ).
    lo_template->text( x = 4 y = 4 height = 3 text = `FROM` ).
    lo_template->text_block( x = 4 y = 8 block_width = 44 max_lines = 3 height = 3 text = `{from}` ).
    lo_template->text( x = 52 y = 4 height = 3 text = `TO` ).
    lo_template->text_block( x = 52 y = 8 block_width = 44 max_lines = 3 height = 3 text = `{to}` ).
    lo_template->line( x1 = 1 y1 = 20 x2 = 99 y2 = 20 thickness = '0.3' ).
    lo_template->text( x = 4 y = 23 height = 3 text = `SSCC` ).
    lo_template->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128 x = 4 y = 28 height = 20
                          data = `(00){sscc}` readable = zabapdoc_cl_adoc_label=>cs_readable-below ).

    CLEAR temp15.
    temp16-name = `from`.
    temp16-value = `ACME GmbH, 5 Industrial Road, 12345 Example City`.
    INSERT temp16 INTO TABLE temp15.
    temp16-name = `to`.
    temp16-value = |Example AG\n1 Main Street\n54321 Sample Town|.
    INSERT temp16 INTO TABLE temp15.
    temp16-name = `sscc`.
    temp16-value = `34012345000000001`.
    INSERT temp16 INTO TABLE temp15.
    result = zabapdoc_cl_adoc_label_tmpl=>fill(
        template = lo_template
        t_value  = temp15 ).

  ENDMETHOD.

ENDCLASS.

CLASS ltcl_mobile DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS mobile FOR TESTING.
    METHODS mobile_copies FOR TESTING.
    METHODS mobile_refused FOR TESTING.

    CLASS-METHODS label
      IMPORTING
        resolution    TYPE i DEFAULT 8
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    CLASS-METHODS assert_refused
      IMPORTING
        label TYPE REF TO zabapdoc_cl_adoc_label
        what  TYPE string.

ENDCLASS.


CLASS ltcl_mobile IMPLEMENTATION.

  METHOD label.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 50
                                             resolution = resolution ).

  ENDMETHOD.

  METHOD assert_refused.

    TRY.
        label->mobile_text( ).
        cl_abap_unit_assert=>fail( what ).
      CATCH zabapdoc_cx_adoc_label_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD mobile.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label( ).
    lo_label->text( x = 2 y = 3 height = 4 text = `Box 42` ).
    cl_abap_unit_assert=>assert_equals( exp = |! 0 200 200 400 1\r\nTEXT 0 0 16 24 Box 42\r\nFORM\r\nPRINT\r\n|
                                        act = lo_label->mobile_text( ) ).

  ENDMETHOD.

  METHOD mobile_copies.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label( )->text( x = 2 y = 3 height = 4 text = `A` ).
    lo_label->text( x = 2 y = 8 height = 4 text = `B` ).
    lo_label->copies( 3 ).
    cl_abap_unit_assert=>assert_equals( exp = |! 0 200 200 400 3\r\nTEXT 0 0 16 24 A\r\nTEXT 0 0 16 64 B\r\nFORM\r\nPRINT\r\n|
                                        act = lo_label->mobile_text( ) ).

  ENDMETHOD.

  METHOD mobile_refused.

    assert_refused( label = label( )
                    what  = `a label without elements` ).
    assert_refused( label = label( 12 )->text( x = 2 y = 3 height = 4 text = `A` )
                    what  = `12 dots per millimetre` ).
    assert_refused( label = label( )->barcode( type = `QR` x = 2 y = 10 module = '0.5' data = `42` )
                    what  = `a barcode` ).
    assert_refused( label = label( )->text( x = 2 y = 3 height = 4 text = `A` orientation = `R` )
                    what  = `a text turned` ).
    assert_refused( label = label( )->text( x = 2 y = 3 height = 4 text = `A` reverse = abap_true )
                    what  = `a text in reverse` ).
    assert_refused( label = label( )->text_block( x = 2 y = 3 block_width = 20 max_lines = 2 height = 4 text = `A` )
                    what  = `a text block` ).
    assert_refused( label = label( )->text( x = 2 y = 3 height = 4 text = |A\r\nPRINT| )
                    what  = `a line break, which would end the command` ).

  ENDMETHOD.

ENDCLASS.
