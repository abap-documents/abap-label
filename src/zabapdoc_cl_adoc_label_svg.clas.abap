CLASS zabapdoc_cl_adoc_label_svg DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The label as SVG, to look at in a browser without a printer: the
    " size of the label in millimetres, the coordinates in dots of the
    " printer, a white background and every element in its colour - black,
    " white, or a field printed in reverse as the difference to what lies
    " below - computed from the same dots as the program for the printer.

    "! The label as SVG
    "! @parameter label | the model, as zabapdoc_cl_adoc_label=>get( ) returns it
    CLASS-METHODS svg
      IMPORTING
        label         TYPE zabapdoc_cl_adoc_label=>ty_s_label
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    TYPES ty_number TYPE p LENGTH 16 DECIMALS 4.

    "! The fonts of the browser for the scalable font of the printer: a
    "! condensed sans-serif, bold
    CONSTANTS c_font TYPE string VALUE `Arial Narrow, Liberation Sans Narrow, DejaVu Sans Condensed, sans-serif`.

    "! The fonts of the browser for the bitmap fonts of the printer: a
    "! monospaced font, whose characters are about 0.6 of their height wide
    CONSTANTS c_font_bitmap TYPE string VALUE `DejaVu Sans Mono, Liberation Mono, monospace`.

    "! How wide a character of the scalable font is taken to be when a
    "! block is wrapped, in parts of the width of the characters
    CONSTANTS c_advance TYPE ty_number VALUE '0.55'.

    "! The paint of a field printed in reverse
    CONSTANTS c_reverse TYPE string VALUE ` fill="#fff" style="mix-blend-mode:difference"`.

    "! Where the baseline of a text lies, from the top of its field, in
    "! parts of the height of the characters
    CONSTANTS c_baseline TYPE ty_number VALUE '0.8'.

    "! The dots between the field origin and a QR code: the height a printer
    "! has for barcodes when the program sets none
    CONSTANTS c_qr_offset TYPE i VALUE 10.

    CLASS-METHODS text
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! A number as SVG writes it: no trailing zeros, no dot without decimals
    CLASS-METHODS num
      IMPORTING
        val           TYPE ty_number
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS barcode
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS image
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS ellipse
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The text the printer prints with a barcode
    CLASS-METHODS readable_text
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
      RETURNING
        VALUE(result) TYPE string.

    "! The dark modules of a row as a path: a rectangle per run of them
    "! @parameter row    | the modules, 1 dark
    "! @parameter y      | the top of the row, in dots
    "! @parameter module | the width of a module, in dots
    "! @parameter height | the height of the row, in dots
    CLASS-METHODS runs
      IMPORTING
        !row          TYPE string
        y             TYPE i
        module        TYPE i
        height        TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! A text block: its lines wrapped as the printer would wrap them,
    "! with widths of characters that are an approximation
    CLASS-METHODS block
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The transformation that turns a field of a width and a height about
    "! its top left corner and puts it there
    CLASS-METHODS turn
      IMPORTING
        x             TYPE i
        y             TYPE i
        width         TYPE i
        height        TYPE i
        orientation   TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS box
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS line
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! A filled rectangle in dots
    CLASS-METHODS rect
      IMPORTING
        x             TYPE i
        y             TYPE i
        w             TYPE i
        h             TYPE i
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.



CLASS zabapdoc_cl_adoc_label_svg IMPLEMENTATION.

  METHOD svg.

    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
    DATA temp17 TYPE zabapdoc_cl_adoc_label_svg=>ty_number.
    DATA temp1 TYPE zabapdoc_cl_adoc_label_svg=>ty_number.
    DATA ls_element LIKE LINE OF label-t_element.
      DATA lv_element TYPE string.
    lv_width = zabapdoc_cl_adoc_label=>dots( mm         = label-width
                                                   resolution = label-resolution ).
    lv_height = zabapdoc_cl_adoc_label=>dots( mm         = label-height
                                                    resolution = label-resolution ).

    " the size in millimetres, the coordinates in dots
    temp17 = label-width.
    temp1 = label-height.
    result = |<svg xmlns="http://www.w3.org/2000/svg" width="{ num( temp17 ) }mm" | &&
             |height="{ num( temp1 ) }mm" viewBox="0 0 { lv_width } { lv_height }">\n| &&
             |<rect width="{ lv_width }" height="{ lv_height }" fill="#fff"/>\n|.

    LOOP AT label-t_element INTO ls_element.
      lv_element = ``.
      CASE ls_element-kind.
        WHEN zabapdoc_cl_adoc_label=>cs_kind-text.
          lv_element = text( element    = ls_element
                             resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-box.
          lv_element = box( element    = ls_element
                            resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-line.
          lv_element = line( element    = ls_element
                             resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-barcode.
          lv_element = barcode( element    = ls_element
                                resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-image.
          lv_element = image( element    = ls_element
                              resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-ellipse.
          lv_element = ellipse( element    = ls_element
                                resolution = label-resolution ).
      ENDCASE.
      IF ls_element-color = zabapdoc_cl_adoc_label=>cs_color-white.
        " white: its fill and its stroke
        lv_element = replace( val  = lv_element
                              sub  = `"#000"`
                              with = `"#fff"`
                              occ  = 0 ).
      ENDIF.
      IF ls_element-reverse = abap_true AND lv_element IS NOT INITIAL.
        " printed in reverse: white where the label is black and black where
        " it is white - the difference of white and what lies below
        IF lv_element CS ` fill="#000"`.
          lv_element = replace( val  = lv_element
                                sub  = ` fill="#000"`
                                with = c_reverse
                                occ  = 0 ).
        ELSE.
          " a text: the paint behind its tag name
          lv_element = `<text` && c_reverse && substring( val = lv_element
                                                          off = 5 ).
        ENDIF.
      ENDIF.
      result = result && lv_element.
    ENDLOOP.

    result = |{ result }</svg>\n|.

  ENDMETHOD.

  METHOD text.

    DATA lv_transform TYPE string.
    DATA lv_anchor    TYPE string.
    DATA lv_scale     TYPE ty_number.
    DATA lv_family    TYPE string.
    DATA lv_weight    TYPE string.
    DATA lv_wide      TYPE ty_number.
    DATA lv_advance   TYPE i.
    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    DATA ls_size TYPE zabapdoc_cl_adoc_label=>ty_s_font_dots.

    IF element-max_lines > 0.
      result = block( element    = element
                      resolution = resolution ).
      RETURN.
    ENDIF.

    lv_x = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                               resolution = resolution ).
    lv_y = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                               resolution = resolution ).

    " the size the printer gets
    ls_size = zabapdoc_cl_adoc_label=>font_dots( element    = element
                                                       resolution = resolution ).
    IF element-font IS INITIAL OR element-font = zabapdoc_cl_adoc_label=>cs_font-scalable.
      lv_family = c_font.
      lv_weight = `bold`.
      lv_wide = ls_size-height.
      lv_advance = ls_size-width.
    ELSE.
      lv_family = c_font_bitmap.
      lv_weight = `normal`.
      lv_wide = ls_size-height * '0.6'.
      lv_advance = ls_size-advance.
    ENDIF.

    " the field turned about its top left corner: the text reads from that
    " corner on (normal, rotated) or ends at it (inverted, bottom up), so
    " that its approximated width is not needed to place it
    CASE element-orientation.
      WHEN zabapdoc_cl_adoc_label=>cs_orientation-rotated.
        lv_transform = |translate({ lv_x + ls_size-height },{ lv_y }) rotate(90)|.
      WHEN zabapdoc_cl_adoc_label=>cs_orientation-inverted.
        lv_transform = |translate({ lv_x },{ lv_y + ls_size-height }) rotate(180)|.
        lv_anchor = ` text-anchor="end"`.
      WHEN zabapdoc_cl_adoc_label=>cs_orientation-bottom_up.
        lv_transform = |translate({ lv_x },{ lv_y }) rotate(270)|.
        lv_anchor = ` text-anchor="end"`.
      WHEN OTHERS.
        lv_transform = |translate({ lv_x },{ lv_y })|.
    ENDCASE.
    " characters narrower or wider than the font of the browser draws them
    IF lv_advance <> lv_wide.
      lv_scale = lv_advance / lv_wide.
      lv_transform = |{ lv_transform } scale({ num( lv_scale ) },1)|.
    ENDIF.

    result = |<text transform="{ lv_transform }" y="{ num( ls_size-height * c_baseline ) }"{ lv_anchor } | &&
             |font-family="{ lv_family }" font-weight="{ lv_weight }" font-size="{ ls_size-height }" xml:space="preserve">| &&
             |{ zabapdoc_cl_adoc_label_ctx=>c_escape_xml( zabapdoc_cl_adoc_label_render=>one_line( element-text ) ) }</text>\n|.

  ENDMETHOD.

  METHOD block.

    TYPES:
      BEGIN OF ty_s_line,
        text TYPE string,
        last TYPE abap_bool,
      END OF ty_s_line.
    DATA lt_line    TYPE STANDARD TABLE OF ty_s_line WITH DEFAULT KEY.
    DATA lv_family  TYPE string.
    DATA lv_weight  TYPE string.
    DATA lv_wide    TYPE ty_number.
    DATA lv_advance TYPE ty_number.
    DATA lv_scale   TYPE ty_number.
    DATA lv_current TYPE string.
    DATA lv_anchor  TYPE string.
    DATA lv_x       TYPE ty_number.
    DATA lv_spans   TYPE string.

    DATA ls_size TYPE zabapdoc_cl_adoc_label=>ty_s_font_dots.
    DATA lv_block TYPE i.
    DATA lv_pitch TYPE zabapdoc_cl_adoc_label=>ty_s_font_dots-height.
    DATA temp18 TYPE i.
    DATA lv_chars TYPE i.
    DATA lt_paragraph TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
    DATA lv_paragraph LIKE LINE OF lt_paragraph.
      DATA lt_word TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
      DATA lv_word LIKE LINE OF lt_word.
            DATA temp19 TYPE ty_s_line.
          DATA temp20 TYPE ty_s_line.
          DATA temp21 TYPE ty_s_line.
      DATA temp22 TYPE ty_s_line.
    DATA ls_line LIKE LINE OF lt_line.
      DATA lv_row TYPE i.
      DATA lv_length TYPE string.
    DATA lv_transform TYPE string.
    ls_size = zabapdoc_cl_adoc_label=>font_dots( element    = element
                                                       resolution = resolution ).
    IF element-font IS INITIAL OR element-font = zabapdoc_cl_adoc_label=>cs_font-scalable.
      lv_family = c_font.
      lv_weight = `bold`.
      lv_wide = ls_size-height.
      lv_advance = ls_size-width * c_advance.
      lv_scale = ls_size-width / lv_wide.
    ELSE.
      lv_family = c_font_bitmap.
      lv_weight = `normal`.
      lv_wide = ls_size-height * '0.6'.
      lv_advance = ls_size-advance.
      lv_scale = ls_size-advance / lv_wide.
    ENDIF.

    lv_block = zabapdoc_cl_adoc_label=>dots( mm         = element-block_width
                                                   resolution = resolution ).
    lv_pitch = ls_size-height + zabapdoc_cl_adoc_label=>dots( mm         = element-spacing
                                                                    resolution = resolution ).
    temp18 = floor( lv_block / lv_advance ).
    lv_chars = nmax( val1 = 1
                           val2 = temp18 ).

    " the words wrapped into lines of so many characters; a word longer
    " than a line is cut, as the printer cuts it; a line feed ends a line
    SPLIT element-text AT |\n| INTO TABLE lt_paragraph.
    LOOP AT lt_paragraph INTO lv_paragraph.
      CLEAR lv_current.
      SPLIT lv_paragraph AT ` ` INTO TABLE lt_word.
      LOOP AT lt_word INTO lv_word WHERE table_line IS NOT INITIAL.
        WHILE strlen( lv_word ) > lv_chars.
          IF lv_current IS NOT INITIAL.
            CLEAR temp19.
            temp19-text = lv_current.
            INSERT temp19 INTO TABLE lt_line.
            CLEAR lv_current.
          ENDIF.
          CLEAR temp20.
          temp20-text = substring( val = lv_word len = lv_chars ).
          INSERT temp20 INTO TABLE lt_line.
          lv_word = substring( val = lv_word
                               off = lv_chars ).
        ENDWHILE.
        IF lv_current IS INITIAL.
          lv_current = lv_word.
        ELSEIF strlen( lv_current ) + 1 + strlen( lv_word ) <= lv_chars.
          lv_current = |{ lv_current } { lv_word }|.
        ELSE.
          CLEAR temp21.
          temp21-text = lv_current.
          INSERT temp21 INTO TABLE lt_line.
          lv_current = lv_word.
        ENDIF.
      ENDLOOP.
      CLEAR temp22.
      temp22-text = lv_current.
      temp22-last = abap_true.
      INSERT temp22 INTO TABLE lt_line.
    ENDLOOP.

    " the alignment; x in the scaled coordinates of the text
    CASE element-align.
      WHEN zabapdoc_cl_adoc_label=>cs_align-center.
        lv_anchor = ` text-anchor="middle"`.
        lv_x = lv_block / 2 / lv_scale.
      WHEN zabapdoc_cl_adoc_label=>cs_align-right.
        lv_anchor = ` text-anchor="end"`.
        lv_x = lv_block / lv_scale.
    ENDCASE.

    " the lines beyond the last are printed over it
    LOOP AT lt_line INTO ls_line.
      lv_row = nmin( val1 = sy-tabix
                           val2 = element-max_lines ) - 1.
      lv_length = ``.
      IF element-align = zabapdoc_cl_adoc_label=>cs_align-justified AND ls_line-last = abap_false
          AND ls_line-text CA ` `.
        lv_length = | textLength="{ num( lv_block / lv_scale ) }" lengthAdjust="spacing"|.
      ENDIF.
      lv_spans = lv_spans && |<tspan x="{ num( lv_x ) }" y="{ num( lv_row * lv_pitch + ls_size-height * c_baseline ) }"| &&
                 |{ lv_length }>{ zabapdoc_cl_adoc_label_ctx=>c_escape_xml( ls_line-text ) }</tspan>|.
    ENDLOOP.

    lv_transform = turn( x           = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                                                           resolution = resolution )
                               y           = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                                                           resolution = resolution )
                               width       = lv_block
                               height      = element-max_lines * lv_pitch
                               orientation = element-orientation ).
    IF lv_scale <> 1.
      lv_transform = |{ lv_transform } scale({ num( lv_scale ) },1)|.
    ENDIF.

    result = |<text transform="{ lv_transform }"{ lv_anchor } font-family="{ lv_family }" font-weight="{ lv_weight }" | &&
             |font-size="{ ls_size-height }" xml:space="preserve">{ lv_spans }</text>\n|.

  ENDMETHOD.

  METHOD barcode.

    DATA lt_row   TYPE string_table.
    DATA lv_width TYPE i.
    DATA lv_path  TYPE string.
    DATA lv_half  TYPE ty_number.
    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    DATA lv_module TYPE i.
    DATA lv_height TYPE i.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_row.
    DATA temp24 LIKE sy-tabix.
      FIELD-SYMBOLS <temp25> LIKE LINE OF lt_row.
      DATA temp26 LIKE sy-tabix.
      DATA lv_row LIKE LINE OF lt_row.
    DATA lv_text TYPE i.
    DATA temp27 TYPE zabapdoc_cl_adoc_label_svg=>ty_number.
    DATA lv_line TYPE string.
    DATA temp28 TYPE i.

    " a matrix code without data is no symbol
    IF element-text IS INITIAL.
      RETURN.
    ENDIF.

    lv_x = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                               resolution = resolution ).
    lv_y = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                               resolution = resolution ).
    lv_module = zabapdoc_cl_adoc_label=>dots( mm         = element-module
                                                    resolution = resolution ).
    lv_height = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                    resolution = resolution ).

    " the modules of the copy - the symbol the printer prints has as many
    CASE element-barcode.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-code128 OR zabapdoc_cl_adoc_label=>cs_barcode-gs1_128.
        INSERT zabapdoc_cl_adoc_label_bcode=>code128( element-text ) INTO TABLE lt_row.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-ean13.
        INSERT zabapdoc_cl_adoc_label_bcode=>ean13( element-text ) INTO TABLE lt_row.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-qr.
        lt_row = zabapdoc_cl_adoc_label_bcode=>qr( val = element-text
                                                   ecc = element-ecc ).
        lv_y = lv_y + c_qr_offset.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-datamatrix.
        lt_row = zabapdoc_cl_adoc_label_bcode=>datamatrix( element-text ).
    ENDCASE.
    IF lt_row IS INITIAL.
      RETURN.
    ENDIF.

    temp24 = sy-tabix.
    READ TABLE lt_row INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_width = strlen( <temp23> ) * lv_module.
    IF lines( lt_row ) = 1.
      " a linear code: bars as high as the field
      temp26 = sy-tabix.
      READ TABLE lt_row INDEX 1 ASSIGNING <temp25>.
      sy-tabix = temp26.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_path = runs( row    = <temp25>
                      y      = 0
                      module = lv_module
                      height = lv_height ).
    ELSE.
      " a matrix code: square modules, row by row
      lv_height = lines( lt_row ) * lv_module.
      LOOP AT lt_row INTO lv_row.
        lv_path = lv_path && runs( row    = lv_row
                                   y      = ( sy-tabix - 1 ) * lv_module
                                   module = lv_module
                                   height = lv_module ).
      ENDLOOP.
    ENDIF.

    IF element-readable IS INITIAL.
      result = |<path transform="{ turn( x           = lv_x
                                         y           = lv_y
                                         width       = lv_width
                                         height      = lv_height
                                         orientation = element-orientation ) }" d="{ lv_path }" fill="#000"/>\n|.
      RETURN.
    ENDIF.

    " the text of the barcode, centred below or above the bars, a gap of
    " two dots between; the bars stay at the field origin, so that a text
    " above them lies above it
    lv_text = nmax( val1 = 10
                          val2 = zabapdoc_cl_adoc_label=>dots( mm         = zabapdoc_cl_adoc_label=>readable_height
                                                               resolution = resolution ) ).
    lv_half = lv_width / 2.
    IF element-readable = zabapdoc_cl_adoc_label=>cs_readable-above.
      temp27 = lv_text * c_baseline - lv_text - 2.
    ELSE.
      temp27 = lv_height + 2 + lv_text * c_baseline.
    ENDIF.
    lv_line = |<text x="{ num( lv_half ) }" y="{ num( temp27 ) }" | &&
                    |text-anchor="middle" font-family="{ c_font }" font-weight="bold" font-size="{ lv_text }" fill="#000">| &&
                    |{ zabapdoc_cl_adoc_label_ctx=>c_escape_xml( readable_text( element ) ) }</text>|.
    lv_path = |<path d="{ lv_path }" fill="#000"/>|.
    IF element-readable = zabapdoc_cl_adoc_label=>cs_readable-above.
      temp28 = lv_height.
    ELSE.
      temp28 = lv_height + 2 + lv_text.
    ENDIF.
    result = |<g transform="{ turn( x           = lv_x
                                    y           = lv_y
                                    width       = lv_width
                                    height      = temp28
                                    orientation = element-orientation ) }">{ lv_path }{ lv_line }</g>\n|.

  ENDMETHOD.

  METHOD readable_text.

    " what the printer prints: the data, GS1 data in parentheses with its
    " check digits, the 13 digits of an EAN-13
    CASE element-barcode.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-gs1_128.
        result = zabapdoc_cl_adoc_label=>gs1_text( element-text ).
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-ean13.
        result = substring( val = element-text
                            len = 12 ).
        result = result && zabapdoc_cl_adoc_label_ctx=>barcode_gs1_calc_check_digit( result ).
      WHEN OTHERS.
        result = element-text.
    ENDCASE.

  ENDMETHOD.

  METHOD image.

    DATA lv_path TYPE string.

    " one dot of the printer per character, a rectangle per run of black
    DATA lv_row LIKE LINE OF element-t_row.
    LOOP AT element-t_row INTO lv_row.
      lv_path = lv_path && runs( row    = lv_row
                                 y      = sy-tabix - 1
                                 module = 1
                                 height = 1 ).
    ENDLOOP.
    IF lv_path IS INITIAL.
      " all white: nothing to draw, but still one element per line
      lv_path = `M0 0`.
    ENDIF.

    result = |<path transform="translate({ zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                                                         resolution = resolution ) },| &&
             |{ zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                              resolution = resolution ) })" d="{ lv_path }" fill="#000"/>\n|.

  ENDMETHOD.

  METHOD ellipse.

    DATA lv_cx TYPE ty_number.
    DATA lv_cy TYPE ty_number.
    DATA lv_rx TYPE ty_number.
    DATA lv_ry TYPE ty_number.

    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
    DATA lv_thickness TYPE i.
    lv_x = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                               resolution = resolution ).
    lv_y = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                               resolution = resolution ).
    lv_width = zabapdoc_cl_adoc_label=>dots( mm         = element-width
                                                   resolution = resolution ).
    lv_height = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                    resolution = resolution ).
    lv_thickness = nmax( val1 = 2
                               val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-thickness
                                                                    resolution = resolution ) ).
    lv_cx = lv_x + lv_width / 2.
    lv_cy = lv_y + lv_height / 2.

    IF 2 * lv_thickness >= nmin( val1 = lv_width
                                 val2 = lv_height ).
      " filled
      lv_rx = lv_width / 2.
      lv_ry = lv_height / 2.
      result = |<ellipse cx="{ num( lv_cx ) }" cy="{ num( lv_cy ) }" rx="{ num( lv_rx ) }" ry="{ num( lv_ry ) }" | &&
               |fill="#000"/>\n|.
      RETURN.
    ENDIF.

    " a ring inside the box: the stroke along the middle of the thickness
    lv_rx = ( lv_width - lv_thickness ) / 2.
    lv_ry = ( lv_height - lv_thickness ) / 2.
    result = |<ellipse cx="{ num( lv_cx ) }" cy="{ num( lv_cy ) }" rx="{ num( lv_rx ) }" ry="{ num( lv_ry ) }" | &&
             |fill="none" stroke="#000" stroke-width="{ lv_thickness }"/>\n|.

  ENDMETHOD.

  METHOD runs.

    DATA lv_start TYPE i.
      DATA lv_offset TYPE i.

    lv_start = -1.
    DO strlen( row ) + 1 TIMES.
      lv_offset = sy-index - 1.
      IF lv_offset < strlen( row ) AND substring( val = row
                                                  off = lv_offset
                                                  len = 1 ) = `1`.
        IF lv_start < 0.
          lv_start = lv_offset.
        ENDIF.
      ELSEIF lv_start >= 0.
        result = |{ result }M{ lv_start * module } { y }h{ ( lv_offset - lv_start ) * module }| &&
                 |v{ height }h-{ ( lv_offset - lv_start ) * module }z|.
        lv_start = -1.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD turn.

    " the field lies at 0,0 to width,height; turned, its top left corner is
    " moved to x,y again
    CASE orientation.
      WHEN zabapdoc_cl_adoc_label=>cs_orientation-rotated.
        result = |translate({ x + height },{ y }) rotate(90)|.
      WHEN zabapdoc_cl_adoc_label=>cs_orientation-inverted.
        result = |translate({ x + width },{ y + height }) rotate(180)|.
      WHEN zabapdoc_cl_adoc_label=>cs_orientation-bottom_up.
        result = |translate({ x },{ y + width }) rotate(270)|.
      WHEN OTHERS.
        result = |translate({ x },{ y })|.
    ENDCASE.

  ENDMETHOD.

  METHOD box.

    DATA lv_radius TYPE ty_number.
    DATA lv_half   TYPE ty_number.
    DATA lv_rx     TYPE string.

    " the dots of the printer: width and height not less than the
    " thickness, the thickness one dot at least
    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    DATA lv_thickness TYPE i.
    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
    DATA lv_shorter TYPE i.
    lv_x = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                               resolution = resolution ).
    lv_y = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                               resolution = resolution ).
    lv_thickness = nmax( val1 = 1
                               val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-thickness
                                                                    resolution = resolution ) ).
    lv_width = nmax( val1 = lv_thickness
                           val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-width
                                                                resolution = resolution ) ).
    lv_height = nmax( val1 = lv_thickness
                            val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                                 resolution = resolution ) ).
    lv_shorter = nmin( val1 = lv_width
                             val2 = lv_height ).

    " the radius of the corners: rounding / 8 times half the shorter side
    lv_radius = element-rounding * lv_shorter / 16.

    IF 2 * lv_thickness >= lv_shorter.
      " filled
      IF lv_radius > 0.
        lv_rx = | rx="{ num( lv_radius ) }"|.
      ENDIF.
      result = |<rect x="{ lv_x }" y="{ lv_y }" width="{ lv_width }" height="{ lv_height }"{ lv_rx } fill="#000"/>\n|.
      RETURN.
    ENDIF.

    " a frame: the stroke runs along the middle of the thickness
    lv_half = lv_thickness / 2.
    IF lv_radius > lv_half.
      lv_rx = | rx="{ num( lv_radius - lv_half ) }"|.
    ENDIF.
    result = |<rect x="{ num( lv_x + lv_half ) }" y="{ num( lv_y + lv_half ) }" | &&
             |width="{ lv_width - lv_thickness }" height="{ lv_height - lv_thickness }"{ lv_rx } | &&
             |fill="none" stroke="#000" stroke-width="{ lv_thickness }"/>\n|.

  ENDMETHOD.

  METHOD line.

    DATA lv_thickness TYPE i.
    DATA lv_x1 TYPE i.
    DATA lv_y1 TYPE i.
    DATA lv_x2 TYPE i.
    DATA lv_y2 TYPE i.
    DATA lv_left TYPE i.
    DATA lv_top TYPE i.
    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
    DATA lv_right TYPE i.
    DATA lv_bottom TYPE i.
    lv_thickness = nmax( val1 = 1
                               val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-thickness
                                                                    resolution = resolution ) ).
    lv_x1 = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                                resolution = resolution ).
    lv_y1 = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                                resolution = resolution ).
    lv_x2 = zabapdoc_cl_adoc_label=>dots( mm         = element-x2
                                                resolution = resolution ).
    lv_y2 = zabapdoc_cl_adoc_label=>dots( mm         = element-y2
                                                resolution = resolution ).
    lv_left = nmin( val1 = lv_x1
                          val2 = lv_x2 ).
    lv_top = nmin( val1 = lv_y1
                         val2 = lv_y2 ).
    lv_width = abs( lv_x2 - lv_x1 ).
    lv_height = abs( lv_y2 - lv_y1 ).

    IF lv_height = 0.
      " horizontal: below the points, as high as the line is thick
      result = rect( x = lv_left
                     y = lv_top
                     w = nmax( val1 = lv_width
                               val2 = lv_thickness )
                     h = lv_thickness ).
      RETURN.
    ENDIF.
    IF lv_width = 0.
      " vertical: right of the points, as wide as the line is thick
      result = rect( x = lv_left
                     y = lv_top
                     w = lv_thickness
                     h = nmax( val1 = lv_height
                               val2 = lv_thickness ) ).
      RETURN.
    ENDIF.

    " a diagonal in its box of 3 dots at least: a band as wide as the line
    " is thick, from one corner to the opposite one
    lv_width = nmax( val1 = lv_width
                     val2 = 3 ).
    lv_height = nmax( val1 = lv_height
                      val2 = 3 ).
    lv_right = lv_left + lv_width.
    lv_bottom = lv_top + lv_height.
    IF ( lv_x2 > lv_x1 AND lv_y2 < lv_y1 ) OR ( lv_x2 < lv_x1 AND lv_y2 > lv_y1 ).
      " right-leaning: from the bottom left to the top right
      result = |<path d="M{ lv_left } { lv_bottom }H{ lv_left + lv_thickness }L{ lv_right } { lv_top }| &&
               |H{ lv_right - lv_thickness }Z" fill="#000"/>\n|.
    ELSE.
      " left-leaning: from the top left to the bottom right
      result = |<path d="M{ lv_left } { lv_top }H{ lv_left + lv_thickness }L{ lv_right } { lv_bottom }| &&
               |H{ lv_right - lv_thickness }Z" fill="#000"/>\n|.
    ENDIF.

  ENDMETHOD.

  METHOD rect.

    result = |<rect x="{ x }" y="{ y }" width="{ w }" height="{ h }" fill="#000"/>\n|.

  ENDMETHOD.

  METHOD num.

    result = |{ val }|.
    IF result CA `.`.
      WHILE substring( val = result
                       off = strlen( result ) - 1
                       len = 1 ) = `0`.
        result = substring( val = result
                            len = strlen( result ) - 1 ).
      ENDWHILE.
      IF substring( val = result
                    off = strlen( result ) - 1
                    len = 1 ) = `.`.
        result = substring( val = result
                            len = strlen( result ) - 1 ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
