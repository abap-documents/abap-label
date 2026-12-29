CLASS ltcl_svg DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.
    METHODS frame FOR TESTING.
    METHODS box_frame FOR TESTING.
    METHODS box_filled FOR TESTING.
    METHODS box_rounded FOR TESTING.
    METHODS line_horizontal FOR TESTING.
    METHODS line_vertical FOR TESTING.
    METHODS line_right_leaning FOR TESTING.
    METHODS line_left_leaning FOR TESTING.
    METHODS image FOR TESTING.
    METHODS text_plain FOR TESTING.
    METHODS text_line_feed FOR TESTING.
    METHODS text_rotated FOR TESTING.
    METHODS text_reserved FOR TESTING.
    METHODS text_umlauts FOR TESTING.
    METHODS text_bitmap_font FOR TESTING.
    METHODS text_block FOR TESTING.
    METHODS text_block_overflow FOR TESTING.
    METHODS white_on_black FOR TESTING.
    METHODS ellipse FOR TESTING.
    METHODS readable FOR TESTING.
    METHODS barcode_code128 FOR TESTING.
    METHODS barcode_gs1_128 FOR TESTING.
    METHODS barcode_ean13 FOR TESTING.
    METHODS barcode_qr FOR TESTING.
    METHODS barcode_datamatrix FOR TESTING.

    CONSTANTS c_font TYPE string
      VALUE `font-family="Arial Narrow, Liberation Sans Narrow, DejaVu Sans Condensed, sans-serif" font-weight="bold"`.

    "! The elements of the SVG: what lies between the background and the end
    CLASS-METHODS elements
      IMPORTING
        label         TYPE REF TO zabapdoc_cl_adoc_label
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS label_8
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

ENDCLASS.


CLASS ltcl_svg IMPLEMENTATION.

  METHOD barcode_code128.

    " Code 128, 4711: a module of 2 dots, bars of 80
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type = zabapdoc_cl_adoc_label=>cs_barcode-code128
                       x    = 5
                       y    = 22
                       data = `4711` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path transform="translate(40,176)" d="| &&
              |M0 0h4v80h-4zM6 0h2v80h-2zM12 0h6v80h-6zM22 0h2v80h-2zM30 0h6v80h-6zM38 0h4v80h-4z| &&
              |M44 0h4v80h-4zM54 0h2v80h-2zM60 0h2v80h-2zM66 0h2v80h-2zM72 0h4v80h-4zM78 0h2v80h-2z| &&
              |M88 0h4v80h-4zM98 0h6v80h-6zM106 0h2v80h-2zM110 0h4v80h-4z| &&
              |" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD barcode_gs1_128.

    " GS1-128 bottom up: the symbol of 156 modules of 2 dots turned about its corner
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-gs1_128
                       x           = 5
                       y           = 22
                       height      = 15
                       data        = `(00)34012345000000001`
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path transform="translate(40,488) rotate(270)" d="| &&
              |M0 0h4v120h-4zM6 0h2v120h-2zM12 0h6v120h-6zM22 0h8v120h-8zM32 0h2v120h-2zM36 0h6v120h-6z| &&
              |M44 0h4v120h-4zM50 0h4v120h-4zM58 0h4v120h-4zM66 0h2v120h-2zM74 0h2v120h-2zM78 0h4v120h-4z| &&
              |M88 0h4v120h-4zM96 0h4v120h-4zM102 0h4v120h-4zM110 0h6v120h-6zM118 0h4v120h-4z| &&
              |M124 0h6v120h-6zM132 0h2v120h-2zM136 0h6v120h-6zM144 0h4v120h-4zM154 0h4v120h-4z| &&
              |M160 0h4v120h-4zM168 0h4v120h-4zM176 0h4v120h-4zM182 0h4v120h-4zM190 0h4v120h-4z| &&
              |M198 0h4v120h-4zM204 0h4v120h-4zM212 0h4v120h-4zM220 0h4v120h-4zM226 0h4v120h-4z| &&
              |M234 0h4v120h-4zM242 0h2v120h-2zM248 0h6v120h-6zM258 0h4v120h-4zM264 0h4v120h-4z| &&
              |M272 0h2v120h-2zM282 0h2v120h-2zM286 0h4v120h-4zM296 0h6v120h-6zM304 0h2v120h-2z| &&
              |M308 0h4v120h-4z| &&
              |" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD barcode_ean13.

    " EAN-13 inverted: 95 modules of 3 dots, 160 high
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                       x           = 10
                       y           = 10
                       height      = 20
                       module      = '0.33'
                       data        = `400638133393`
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-inverted ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path transform="translate(365,240) rotate(180)" d="| &&
              |M0 0h3v160h-3zM6 0h3v160h-3zM18 0h6v160h-6zM27 0h3v160h-3zM33 0h3v160h-3zM42 0h9v160h-9z| &&
              |M54 0h3v160h-3zM60 0h12v160h-12zM75 0h12v160h-12zM90 0h3v160h-3zM102 0h3v160h-3z| &&
              |M111 0h3v160h-3zM117 0h6v160h-6zM129 0h6v160h-6zM138 0h3v160h-3zM144 0h3v160h-3z| &&
              |M150 0h3v160h-3zM165 0h3v160h-3zM171 0h3v160h-3zM186 0h3v160h-3zM192 0h3v160h-3z| &&
              |M207 0h3v160h-3zM213 0h9v160h-9zM225 0h3v160h-3zM234 0h3v160h-3zM249 0h3v160h-3z| &&
              |M255 0h6v160h-6zM267 0h6v160h-6zM276 0h3v160h-3zM282 0h3v160h-3z| &&
              |" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD barcode_qr.

    " QR, version 1: 21 rows of modules of 2 dots, 10 dots below the origin
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->barcode( type   = zabapdoc_cl_adoc_label=>cs_barcode-qr
                       x      = 5
                       y      = 5
                       module = '0.25'
                       data   = `4711` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path transform="translate(40,50)" d="| &&
              |M0 0h14v2h-14zM20 0h4v2h-4zM28 0h14v2h-14zM0 2h2v2h-2zM12 2h2v2h-2zM18 2h6v2h-6z| &&
              |M28 2h2v2h-2zM40 2h2v2h-2zM0 4h2v2h-2zM4 4h6v2h-6zM12 4h2v2h-2zM16 4h6v2h-6zM28 4h2v2h-2z| &&
              |M32 4h6v2h-6zM40 4h2v2h-2zM0 6h2v2h-2zM4 6h6v2h-6zM12 6h2v2h-2zM16 6h4v2h-4zM22 6h4v2h-4z| &&
              |M28 6h2v2h-2zM32 6h6v2h-6zM40 6h2v2h-2zM0 8h2v2h-2zM4 8h6v2h-6zM12 8h2v2h-2zM16 8h2v2h-2z| &&
              |M20 8h6v2h-6zM28 8h2v2h-2zM32 8h6v2h-6zM40 8h2v2h-2zM0 10h2v2h-2zM12 10h2v2h-2z| &&
              |M16 10h2v2h-2zM24 10h2v2h-2zM28 10h2v2h-2zM40 10h2v2h-2zM0 12h14v2h-14zM16 12h2v2h-2z| &&
              |M20 12h2v2h-2zM24 12h2v2h-2zM28 12h14v2h-14zM16 14h2v2h-2zM20 14h6v2h-6zM0 16h2v2h-2z| &&
              |M4 16h10v2h-10zM20 16h2v2h-2zM24 16h2v2h-2zM28 16h10v2h-10zM2 18h2v2h-2zM6 18h6v2h-6z| &&
              |M18 18h4v2h-4zM24 18h2v2h-2zM30 18h2v2h-2zM34 18h8v2h-8zM0 20h2v2h-2zM4 20h4v2h-4z| &&
              |M10 20h4v2h-4zM16 20h2v2h-2zM20 20h4v2h-4zM26 20h2v2h-2zM32 20h4v2h-4zM0 22h6v2h-6z| &&
              |M8 22h2v2h-2zM14 22h4v2h-4zM20 22h2v2h-2zM30 22h4v2h-4zM36 22h2v2h-2zM0 24h4v2h-4z| &&
              |M6 24h4v2h-4zM12 24h2v2h-2zM16 24h4v2h-4zM22 24h2v2h-2zM26 24h2v2h-2zM32 24h4v2h-4z| &&
              |M38 24h2v2h-2zM16 26h2v2h-2zM22 26h8v2h-8zM36 26h6v2h-6zM0 28h14v2h-14zM20 28h2v2h-2z| &&
              |M24 28h2v2h-2zM28 28h4v2h-4zM34 28h4v2h-4zM0 30h2v2h-2zM12 30h2v2h-2zM16 30h4v2h-4z| &&
              |M22 30h8v2h-8zM36 30h2v2h-2zM0 32h2v2h-2zM4 32h6v2h-6zM12 32h2v2h-2zM16 32h4v2h-4z| &&
              |M24 32h2v2h-2zM30 32h2v2h-2zM34 32h2v2h-2zM38 32h2v2h-2zM0 34h2v2h-2zM4 34h6v2h-6z| &&
              |M12 34h2v2h-2zM16 34h2v2h-2zM20 34h2v2h-2zM24 34h2v2h-2zM30 34h2v2h-2zM36 34h2v2h-2z| &&
              |M0 36h2v2h-2zM4 36h6v2h-6zM12 36h2v2h-2zM16 36h2v2h-2zM20 36h4v2h-4zM26 36h2v2h-2z| &&
              |M32 36h6v2h-6zM0 38h2v2h-2zM12 38h2v2h-2zM18 38h4v2h-4zM30 38h4v2h-4zM36 38h2v2h-2z| &&
              |M0 40h14v2h-14zM16 40h8v2h-8zM26 40h2v2h-2zM32 40h2v2h-2zM36 40h4v2h-4z| &&
              |" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD barcode_datamatrix.

    " Data Matrix rotated, at 12 dots per millimetre: 12 rows of modules of 6 dots
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = zabapdoc_cl_adoc_label=>create( width      = 100
                                                     height     = 50
                                                     resolution = 12 ).
    lo_label->barcode( type        = zabapdoc_cl_adoc_label=>cs_barcode-datamatrix
                       x           = 5
                       y           = 5
                       data        = `ABC123`
                       orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path transform="translate(132,60) rotate(90)" d="| &&
              |M0 0h6v6h-6zM12 0h6v6h-6zM24 0h6v6h-6zM36 0h6v6h-6zM48 0h6v6h-6zM60 0h6v6h-6zM0 6h6v6h-6z| &&
              |M12 6h12v6h-12zM48 6h6v6h-6zM60 6h12v6h-12zM0 12h6v6h-6zM36 12h12v6h-12zM0 18h6v6h-6z| &&
              |M12 18h24v6h-24zM60 18h12v6h-12zM0 24h6v6h-6zM24 24h6v6h-6zM60 24h6v6h-6zM0 30h6v6h-6z| &&
              |M18 30h6v6h-6zM30 30h18v6h-18zM60 30h12v6h-12zM0 36h18v6h-18zM30 36h6v6h-6z| &&
              |M48 36h18v6h-18zM0 42h12v6h-12zM18 42h12v6h-12zM36 42h6v6h-6zM48 42h6v6h-6zM66 42h6v6h-6z| &&
              |M0 48h12v6h-12zM30 48h6v6h-6zM42 48h24v6h-24zM0 54h6v6h-6zM12 54h12v6h-12zM30 54h30v6h-30z| &&
              |M66 54h6v6h-6zM0 60h6v6h-6zM24 60h6v6h-6zM42 60h12v6h-12zM60 60h6v6h-6zM0 66h72v6h-72z| &&
              |" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD image.

    " one dot per character, a rectangle per run of black in a row
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA temp1 TYPE string_table.
    lo_label = label_8( ).
    CLEAR temp1.
    INSERT `1111111111` INTO TABLE temp1.
    INSERT `1000000001` INTO TABLE temp1.
    INSERT `0110000000` INTO TABLE temp1.
    lo_label->image( x    = 5
                     y    = 5
                     rows = temp1 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path transform="translate(40,40)" d="M0 0h10v1h-10zM0 1h1v1h-1zM9 1h1v1h-1zM1 2h2v1h-2z" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_bitmap_font.

    " font A twice: 18 x 10 dots, 12 from one character to the next with the
    " gap between them, in a monospaced font of the browser, its characters
    " scaled from 0.6 of the height (10.8) to 12
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = '2.25'
                    text   = `Bin 04`
                    font   = zabapdoc_cl_adoc_label=>cs_font-a ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(40,40) scale(1.1111,1)" y="14.4" | &&
              |font-family="DejaVu Sans Mono, Liberation Mono, monospace" font-weight="normal" font-size="18" | &&
              |xml:space="preserve">Bin 04</text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_block.

    " 240 dots at 13.2 a character: 18 characters to a line, centred;
    " justified, all lines but the last of a paragraph stretched
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text_block( x           = 5
                          y           = 5
                          block_width = 30
                          max_lines   = 3
                          height      = 3
                          align       = zabapdoc_cl_adoc_label=>cs_align-center
                          text        = `ACME GmbH, 1 Main Street, 12345 Example City` ).
    lo_label->text_block( x           = 5
                          y           = 25
                          block_width = 30
                          max_lines   = 3
                          height      = 3
                          spacing     = 1
                          align       = zabapdoc_cl_adoc_label=>cs_align-justified
                          text        = |Keep dry and away from heat.\nTop| ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(40,40)" text-anchor="middle" { c_font } font-size="24" xml:space="preserve">| &&
              |<tspan x="120" y="19.2">ACME GmbH, 1 Main</tspan>| &&
              |<tspan x="120" y="43.2">Street, 12345</tspan>| &&
              |<tspan x="120" y="67.2">Example City</tspan></text>\n| &&
              |<text transform="translate(40,200)" { c_font } font-size="24" xml:space="preserve">| &&
              |<tspan x="0" y="19.2" textLength="240" lengthAdjust="spacing">Keep dry and away</tspan>| &&
              |<tspan x="0" y="51.2">from heat.</tspan>| &&
              |<tspan x="0" y="83.2">Top</tspan></text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_block_overflow.

    " two lines at most: the third is printed over the second; a word
    " longer than a line is cut
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text_block( x           = 0
                          y           = 0
                          block_width = 10
                          max_lines   = 2
                          height      = 3
                          text        = `Ab Cd Ef Gh Ijklmnopq` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(0,0)" { c_font } font-size="24" xml:space="preserve">| &&
              |<tspan x="0" y="19.2">Ab Cd</tspan>| &&
              |<tspan x="0" y="43.2">Ef Gh</tspan>| &&
              |<tspan x="0" y="43.2">Ijklmn</tspan>| &&
              |<tspan x="0" y="43.2">opq</tspan></text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD white_on_black.

    " in reverse: white, the difference to what lies below; white elements
    " in white
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA lv_svg TYPE string.
    DATA lt_line TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_line.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_line.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_line.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_line.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_line.
    DATA temp12 LIKE sy-tabix.
    lo_label = label_8( ).
    lo_label->box( x = 5 y = 5 width = 40 height = 10 thickness = 5 ).
    lo_label->text( x = 6 y = 6 height = 4 text = `SALE` reverse = abap_true ).
    lo_label->line( x1 = 5 y1 = 12 x2 = 45 y2 = 12 thickness = '0.5' color = `w` ).
    lo_label->box( x = 30 y = 30 width = 10 height = 10 thickness = 1
                   color = zabapdoc_cl_adoc_label=>cs_color-white ).
    lo_label->barcode( type    = zabapdoc_cl_adoc_label=>cs_barcode-ean13
                       x       = 5
                       y       = 30
                       data    = `400638133393`
                       reverse = abap_true ).

    lv_svg = elements( lo_label ).
    SPLIT lv_svg AT |\n| INTO TABLE lt_line.
    temp4 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `<rect x="40" y="40" width="320" height="80" fill="#000"/>`
                                        act = <temp3> ).
    temp6 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = |<text fill="#fff" style="mix-blend-mode:difference" transform="translate(48,48)" y="25.6" | &&
              |{ c_font } font-size="32" xml:space="preserve">SALE</text>|
        act = <temp5> ).
    temp8 = sy-tabix.
    READ TABLE lt_line INDEX 3 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `<rect x="40" y="96" width="320" height="4" fill="#fff"/>`
                                        act = <temp7> ).
    temp10 = sy-tabix.
    READ TABLE lt_line INDEX 4 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals(
        exp = `<rect x="244" y="244" width="72" height="72" fill="none" stroke="#fff" stroke-width="8"/>`
        act = <temp9> ).
    temp12 = sy-tabix.
    READ TABLE lt_line INDEX 5 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp(
        exp = `<path transform="translate(40,240)" d="M0 0h2v80h-2z*" fill="##fff" style="mix-blend-mode:difference"/>`
        act = <temp11> ).

  ENDMETHOD.

  METHOD ellipse.

    " a ring inside its box, the stroke along the middle of the thickness;
    " filled when the thickness reaches half the shorter side
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->ellipse( x = 5 y = 5 width = 30 height = 15 thickness = '0.5' ).
    lo_label->ellipse( x = 75 y = 5 width = 10 height = 10 thickness = 5 color = `W` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<ellipse cx="160" cy="100" rx="118" ry="58" fill="none" stroke="#000" stroke-width="4"/>\n| &&
              |<ellipse cx="640" cy="80" rx="40" ry="40" fill="#fff"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD readable.

    " below: the text under the bars, a gap of two dots; above: the bars
    " stay at the field origin and the text lies over them; the EAN-13 with its check digit
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    DATA lt_line TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_line.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_line.
    DATA temp16 LIKE sy-tabix.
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
                       readable = zabapdoc_cl_adoc_label=>cs_readable-above ).

    SPLIT elements( lo_label ) AT |\n| INTO TABLE lt_line.
    temp14 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp(
        exp = |<g transform="translate(40,40)"><path d="M0 0h4v80h-4z*" fill="##000"/>| &&
              |<text x="57" y="98" text-anchor="middle" { c_font } font-size="20" fill="##000">4711</text></g>|
        act = <temp13> ).
    temp16 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_char_cp(
        exp = |<g transform="translate(400,40)"><path d="M0 0h2v80h-2z*" fill="##000"/>| &&
              |<text x="95" y="-6" text-anchor="middle" { c_font } font-size="20" fill="##000">4006381333931</text></g>|
        act = <temp15> ).

  ENDMETHOD.

  METHOD text_plain.

    " the baseline at 0.8 of the height
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = 5
                    text   = `ACME GmbH` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(40,40)" y="32" { c_font } font-size="40" xml:space="preserve">ACME GmbH</text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_line_feed.

    " a blank, as in the program for the printer
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 5
                    height = 5
                    text   = |ACME\nGmbH| ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(40,40)" y="32" { c_font } font-size="40" xml:space="preserve">ACME GmbH</text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_rotated.

    " turned about the top left corner of the field; inverted and bottom up
    " the text ends there; characters of 16 dots on 20 scaled to 0.8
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

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(100,16) rotate(90) scale(0.8,1)" y="16" { c_font } font-size="20" | &&
              |xml:space="preserve">Bin 04</text>\n| &&
              |<text transform="translate(720,384) rotate(180)" y="19.2" text-anchor="end" { c_font } font-size="24" | &&
              |xml:space="preserve">Example AG</text>\n| &&
              |<text transform="translate(8,320) rotate(270)" y="12.8" text-anchor="end" { c_font } font-size="16" | &&
              |xml:space="preserve">up</text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_reserved.

    " escaped for XML; the characters of the printer language as they are
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 0
                    y      = 0
                    height = 3
                    text   = `<A & "B"> 5^2 ~ C:\temp` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(0,0)" y="19.2" { c_font } font-size="24" xml:space="preserve">| &&
              |&lt;A &amp; &quot;B&quot;&gt; 5^2 ~ C:\\temp</text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD text_umlauts.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->text( x      = 5
                    y      = 12
                    height = 3
                    text   = `Café Zoë · Øresund` ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<text transform="translate(40,96)" y="19.2" { c_font } font-size="24" xml:space="preserve">| &&
              |Café Zoë · Øresund</text>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD elements.

    DATA lv_all TYPE string.
    DATA lv_start TYPE i.
    DATA lv_end TYPE i.
    lv_all = label->preview( ).
    lv_start = find( val = lv_all
                           sub = |fill="#fff"/>\n| ) + 14.
    lv_end = find( val = lv_all
                         sub = |</svg>\n| ).
    result = substring( val = lv_all
                        off = lv_start
                        len = lv_end - lv_start ).

  ENDMETHOD.

  METHOD label_8.

    result = zabapdoc_cl_adoc_label=>create( width      = 100
                                             height     = 50
                                             resolution = 8 ).

  ENDMETHOD.

  METHOD frame.

    cl_abap_unit_assert=>assert_equals(
        exp = |<svg xmlns="http://www.w3.org/2000/svg" width="100mm" height="50mm" viewBox="0 0 800 400">\n| &&
              |<rect width="800" height="400" fill="#fff"/>\n| &&
              |</svg>\n|
        act = label_8( )->preview( ) ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<svg xmlns="http://www.w3.org/2000/svg" width="101.6mm" height="152.4mm" viewBox="0 0 1219 1829">\n| &&
              |<rect width="1219" height="1829" fill="#fff"/>\n| &&
              |</svg>\n|
        act = zabapdoc_cl_adoc_label_svg=>svg( zabapdoc_cl_adoc_label=>create( width      = '101.6'
                                                                               height     = '152.4'
                                                                               resolution = 12 )->get( ) ) ).

  ENDMETHOD.

  METHOD box_frame.

    " the stroke along the middle of the thickness of 4 dots; one dot
    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->box( x         = 2
                   y         = 2
                   width     = 96
                   height    = 46
                   thickness = '0.5' ).
    lo_label->box( x      = 10
                   y      = 10
                   width  = 5
                   height = 5 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="18" y="18" width="764" height="364" fill="none" stroke="#000" stroke-width="4"/>\n| &&
              |<rect x="80.5" y="80.5" width="39" height="39" fill="none" stroke="#000" stroke-width="1"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD box_filled.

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

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="40" y="160" width="240" height="80" fill="#000"/>\n| &&
              |<rect x="400" y="160" width="8" height="80" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD box_rounded.

    " rounding 4 of 8: a radius of a quarter of the shorter side, 576 / 4;
    " the stroke runs half a thickness inside it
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
    lo_label->box( x         = 10
                   y         = 10
                   width     = 10
                   height    = 5
                   thickness = 3
                   rounding  = 8 ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="14" y="14" width="1172" height="572" rx="142" fill="none" stroke="#000" stroke-width="4"/>\n| &&
              |<rect x="120" y="120" width="120" height="60" rx="30" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD line_horizontal.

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

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="16" y="144" width="768" height="2" fill="#000"/>\n| &&
              |<rect x="320" y="240" width="160" height="1" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD line_vertical.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->line( x1        = 50
                    y1        = 45
                    x2        = 50
                    y2        = 5
                    thickness = '0.5' ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="400" y="40" width="4" height="320" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD line_right_leaning.

    DATA lo_label TYPE REF TO zabapdoc_cl_adoc_label.
    lo_label = label_8( ).
    lo_label->line( x1        = 10
                    y1        = 40
                    x2        = 30
                    y2        = 10
                    thickness = '0.5' ).

    cl_abap_unit_assert=>assert_equals(
        exp = |<path d="M80 320H84L240 80H236Z" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD line_left_leaning.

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

    cl_abap_unit_assert=>assert_equals(
        exp = |<path d="M80 80H81L240 320H239Z" fill="#000"/>\n| &&
              |<path d="M80 80H81L83 160H82Z" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

ENDCLASS.
