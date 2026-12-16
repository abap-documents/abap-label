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

    "! The elements of the SVG: what lies between the background and the end
    CLASS-METHODS elements
      IMPORTING
        label         TYPE REF TO zabaputil_cl_util_label
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS label_8
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

ENDCLASS.


CLASS ltcl_svg IMPLEMENTATION.

  METHOD elements.

    DATA(lv_all) = label->preview( ).
    DATA(lv_start) = find( val = lv_all
                           sub = |fill="#fff"/>\n| ) + 14.
    DATA(lv_end) = find( val = lv_all
                         sub = |</svg>\n| ).
    result = substring( val = lv_all
                        off = lv_start
                        len = lv_end - lv_start ).

  ENDMETHOD.

  METHOD label_8.

    result = zabaputil_cl_util_label=>create( width      = 100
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
        act = zabaputil_cl_util_label_svg=>svg( zabaputil_cl_util_label=>create( width      = '101.6'
                                                                                 height     = '152.4'
                                                                                 resolution = 12 )->get( ) ) ).

  ENDMETHOD.

  METHOD box_frame.

    " the stroke along the middle of the thickness of 4 dots; one dot
    DATA(lo_label) = label_8( ).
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

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="40" y="160" width="240" height="80" fill="#000"/>\n| &&
              |<rect x="400" y="160" width="8" height="80" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD box_rounded.

    " rounding 4 of 8: a radius of a quarter of the shorter side, 576 / 4;
    " the stroke runs half a thickness inside it
    DATA(lo_label) = zabaputil_cl_util_label=>create( width      = 100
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

    cl_abap_unit_assert=>assert_equals(
        exp = |<rect x="16" y="144" width="768" height="2" fill="#000"/>\n| &&
              |<rect x="320" y="240" width="160" height="1" fill="#000"/>\n|
        act = elements( lo_label ) ).

  ENDMETHOD.

  METHOD line_vertical.

    DATA(lo_label) = label_8( ).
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

    DATA(lo_label) = label_8( ).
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

    DATA(lo_label) = label_8( ).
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
