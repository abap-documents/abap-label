CLASS zabapdoc_cl_adoc_label_render DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The label in the printer language: the frame of the format - its
    " start, UTF-8 as the character set, the print width, the label length,
    " the label home - and one field per element, in dots of the printer.
    " A line for each command of the frame and for each field; the printer
    " ignores the line feeds.

    "! The label in the printer language
    "! @parameter label | the model, as zabapdoc_cl_adoc_label=>get( ) returns it
    CLASS-METHODS render
      IMPORTING
        label         TYPE zabapdoc_cl_adoc_label=>ty_s_label
      RETURNING
        VALUE(result) TYPE string.

    "! The field data of a Code 128 symbol in the invocation codes of the
    "! printer language: the start in code set C when the data begins with
    "! four digits (behind an FNC1) or is two digits alone, else in B; a
    "! change to C for a run of six digits, or of four that ends the data -
    "! an odd run after its first digit; back to B behind the run. The same
    "! choice as zabapdoc_cl_adoc_label_bcode=>code128( ) makes, so that the
    "! printed symbol has as many modules as the preview. Data in
    "! parentheses is GS1 data: FNC1 behind the start and behind every
    "! value of a variable length that is followed by another
    "! @parameter val | printable ASCII, or GS1 data in parentheses
    CLASS-METHODS code128_data
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! A text of one line: the printer skips the line feeds in the data of a
    "! field, so a line break or a tab is a blank
    CLASS-METHODS one_line
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS c_fnc1 TYPE string VALUE `FNC1`.

    CLASS-METHODS barcode
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The symbols of Code 128 data: one character each, c_fnc1 for FNC1
    CLASS-METHODS symbols
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

    "! The number of digits in a row from a symbol on
    CLASS-METHODS digits
      IMPORTING
        symbols       TYPE string_table
        from          TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! The field data of a text: the characters the printer language
    "! reserves (^ ~ and the hexadecimal indicator \) as hexadecimal values,
    "! and the command that announces them when there is one
    "! In a text block the backslash is an escape of its own: a backslash
    "! of the text is written twice, a line feed as backslash and ampersand
    "! The data of a matrix code may hold control characters: the printer
    "! skips a line feed and reads some of the others as commands of its
    "! own, so they are written as hexadecimal values too
    CLASS-METHODS field_data
      IMPORTING
        val           TYPE string
        block         TYPE abap_bool DEFAULT abap_false
        controls      TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS text
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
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

    "! The interpretation line of a barcode: printed, and above the bars -
    "! N,N, Y,N or Y,Y
    CLASS-METHODS readable
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
      RETURNING
        VALUE(result) TYPE string.

    "! The font of the interpretation line, when the barcode has one: the
    "! scalable font at zabapdoc_cl_adoc_label=>readable_height
    CLASS-METHODS readable_font
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The height of the characters of the text of a barcode, in dots
    CLASS-METHODS readable_size
      IMPORTING
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! A GS1-128 barcode, and its text as a field of its own
    CLASS-METHODS gs1_128
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The colour of an element: B or W
    CLASS-METHODS color
      IMPORTING
        element       TYPE zabapdoc_cl_adoc_label=>ty_s_element
      RETURNING
        VALUE(result) TYPE string.

    "! The field origin: the top left corner of a field, in dots
    CLASS-METHODS origin
      IMPORTING
        x             TYPE zabapdoc_cl_adoc_label=>ty_mm
        y             TYPE zabapdoc_cl_adoc_label=>ty_mm
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.



CLASS zabapdoc_cl_adoc_label_render IMPLEMENTATION.

  METHOD render.

    DATA lv_width TYPE i.
    DATA lv_length TYPE i.
    DATA ls_element LIKE LINE OF label-t_element.
      DATA lv_field TYPE string.
        TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_field TYPE temp1.
        DATA lv_line LIKE LINE OF lt_field.
          DATA lv_origin TYPE i.
    lv_width = zabapdoc_cl_adoc_label=>dots( mm         = label-width
                                                   resolution = label-resolution ).
    lv_length = zabapdoc_cl_adoc_label=>dots( mm         = label-height
                                                    resolution = label-resolution ).

    " start of the format, UTF-8, print width, label length, label home
    result = |^XA\n| &&
             |^CI28\n| &&
             |^PW{ lv_width }\n| &&
             |^LL{ lv_length }\n| &&
             |^LH0,0\n|.

    LOOP AT label-t_element INTO ls_element.
      lv_field = ``.
      CASE ls_element-kind.
        WHEN zabapdoc_cl_adoc_label=>cs_kind-text.
          lv_field = text( element    = ls_element
                           resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-box.
          lv_field = box( element    = ls_element
                          resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-line.
          lv_field = line( element    = ls_element
                           resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-barcode.
          lv_field = barcode( element    = ls_element
                              resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-image.
          lv_field = image( element    = ls_element
                            resolution = label-resolution ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-ellipse.
          lv_field = ellipse( element    = ls_element
                              resolution = label-resolution ).
      ENDCASE.
      " printed in reverse: the field reverse command behind the origin of
      " every field - the text of a GS1-128 barcode is a field of its own
      IF ls_element-reverse = abap_true.
        SPLIT lv_field AT |\n| INTO TABLE lt_field.
        CLEAR lv_field.
        LOOP AT lt_field INTO lv_line WHERE table_line IS NOT INITIAL.
          lv_origin = find( val = lv_line
                                  sub = `^`
                                  occ = 2 ).
          lv_field = lv_field && substring( val = lv_line
                                            len = lv_origin ) && `^FR` && substring( val = lv_line
                                                                                     off = lv_origin ) && |\n|.
        ENDLOOP.
      ENDIF.
      result = result && lv_field.
    ENDLOOP.

    " the print quantity, when it is more than one
    IF label-copies > 1.
      result = |{ result }^PQ{ label-copies }\n|.
    ENDIF.

    result = |{ result }^XZ\n|.

  ENDMETHOD.

  METHOD text.

    " the font: its name, orientation, height and width of the characters
    DATA ls_size TYPE zabapdoc_cl_adoc_label=>ty_s_font_dots.
    DATA lv_font LIKE element-font.
    ls_size = zabapdoc_cl_adoc_label=>font_dots( element    = element
                                                       resolution = resolution ).
    lv_font = element-font.
    IF lv_font IS INITIAL.
      lv_font = zabapdoc_cl_adoc_label=>cs_font-scalable.
    ENDIF.

    result = origin( x          = element-x
                     y          = element-y
                     resolution = resolution ) &&
             |^A{ lv_font }{ element-orientation },{ ls_size-height },{ ls_size-width }|.
    IF element-max_lines > 0.
      " the field block: width of the lines, lines at most, space between
      " them, alignment, no hanging indent
      result = result && |^FB{ zabapdoc_cl_adoc_label=>dots( mm         = element-block_width
                                                             resolution = resolution ) },| &&
               |{ element-max_lines },{ zabapdoc_cl_adoc_label=>dots( mm         = element-spacing
                                                                      resolution = resolution ) },| &&
               |{ element-align },0| &&
               field_data( val   = element-text
                           block = abap_true ) && |\n|.
    ELSE.
      result = result && field_data( one_line( element-text ) ) && |\n|.
    ENDIF.

  ENDMETHOD.

  METHOD box.

    " the graphic box: width and height not less than the thickness, the
    " thickness one dot at least, its colour, the rounding as it is
    DATA lv_thickness TYPE i.
    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
    lv_thickness = nmax( val1 = 1
                               val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-thickness
                                                                    resolution = resolution ) ).
    lv_width = nmax( val1 = lv_thickness
                           val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-width
                                                                resolution = resolution ) ).
    lv_height = nmax( val1 = lv_thickness
                            val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                                 resolution = resolution ) ).

    result = origin( x          = element-x
                     y          = element-y
                     resolution = resolution ) &&
             |^GB{ lv_width },{ lv_height },{ lv_thickness },{ color( element ) },{ element-rounding }^FS\n|.

  ENDMETHOD.

  METHOD line.

    DATA lv_orientation TYPE string.

    DATA lv_thickness TYPE i.
    DATA lv_x1 TYPE i.
    DATA lv_y1 TYPE i.
    DATA lv_x2 TYPE i.
    DATA lv_y2 TYPE i.
    DATA lv_left TYPE i.
    DATA lv_top TYPE i.
    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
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

    result = |^FO{ lv_left },{ lv_top }|.
    IF lv_height = 0.
      " horizontal: a box as high as the line is thick
      result = result && |^GB{ nmax( val1 = lv_width
                                     val2 = lv_thickness ) },{ lv_thickness },{ lv_thickness },{ color( element ) },0^FS\n|.
      RETURN.
    ENDIF.
    IF lv_width = 0.
      " vertical: a box as wide as the line is thick
      result = result && |^GB{ lv_thickness },{ nmax( val1 = lv_height
                                                      val2 = lv_thickness ) },{ lv_thickness },{ color( element ) },0^FS\n|.
      RETURN.
    ENDIF.

    " a diagonal: right-leaning (/) when one point is right of and above
    " the other, else left-leaning; its box 3 dots at least
    IF ( lv_x2 > lv_x1 AND lv_y2 < lv_y1 ) OR ( lv_x2 < lv_x1 AND lv_y2 > lv_y1 ).
      lv_orientation = `R`.
    ELSE.
      lv_orientation = `L`.
    ENDIF.
    result = result && |^GD{ nmax( val1 = lv_width
                                   val2 = 3 ) },{ nmax( val1 = lv_height
                                                        val2 = 3 ) },{ lv_thickness },{ color( element ) },{ lv_orientation }^FS\n|.

  ENDMETHOD.

  METHOD one_line.

    result = translate( val  = replace( val  = val
                                        sub  = |\r\n|
                                        with = ` `
                                        occ  = 0 )
                        from = |\n\r\t|
                        to   = `   ` ).

  ENDMETHOD.

  METHOD barcode.

    DATA lv_bytes TYPE n LENGTH 4.
    DATA lv_module TYPE i.
    DATA lv_height TYPE i.
        DATA lv_size TYPE i.

    " a matrix code without data is no symbol
    IF element-text IS INITIAL.
      RETURN.
    ENDIF.

    lv_module = zabapdoc_cl_adoc_label=>dots( mm         = element-module
                                                    resolution = resolution ).
    lv_height = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                    resolution = resolution ).

    result = origin( x          = element-x
                     y          = element-y
                     resolution = resolution ).

    CASE element-barcode.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-gs1_128.
        result = gs1_128( element    = element
                          resolution = resolution ).
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-code128.
        " the font of the interpretation line when there is one, the module
        " width, then Code 128: orientation, height, the interpretation line
        " and whether above, no UCC check digit, no mode - the code sets are
        " given in the data
        result = result && readable_font( element    = element
                                          resolution = resolution ) && |^BY{ lv_module }| &&
                 |^BC{ element-orientation },{ lv_height },{ readable( element ) },N,N| &&
                 field_data( code128_data( element-text ) ) && |\n|.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-ean13.
        " as Code 128; the printer takes the 12 digits and adds the check
        " digit itself
        result = result && readable_font( element    = element
                                          resolution = resolution ) && |^BY{ lv_module }| &&
                 |^BE{ element-orientation },{ lv_height },{ readable( element ) }| &&
                 |^FD{ substring( val = element-text
                                  len = 12 ) }^FS\n|.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-qr.
        " QR: upright, model 2, the module as magnification; the data
        " with its error correction, input by hand, in byte mode with its
        " length in bytes of UTF-8 - the mode and the version the copy takes
        lv_bytes = xstrlen( zabapdoc_cl_adoc_label_ctx=>conv_get_xstring_by_string( element-text ) ).
        result = result && |^BQN,2,{ lv_module }| &&
                 field_data( val      = |{ element-ecc }M,B{ lv_bytes }{ element-text }|
                             controls = abap_true ) && |\n|.
      WHEN zabapdoc_cl_adoc_label=>cs_barcode-datamatrix.
        " Data Matrix: orientation, the module, ECC 200, as many rows and
        " columns as the copy's symbol has, no format, the underscore as
        " escape character - an underscore of the data is written twice
        lv_size = lines( zabapdoc_cl_adoc_label_bcode=>datamatrix( element-text ) ).
        result = result && |^BX{ element-orientation },{ lv_module },200,{ lv_size },{ lv_size },,_| &&
                 field_data( val      = replace( val  = element-text
                                                 sub  = `_`
                                                 with = `__`
                                                 occ  = 0 )
                             controls = abap_true ) && |\n|.
    ENDCASE.

  ENDMETHOD.

  METHOD gs1_128.

    DATA lv_line TYPE string.

    DATA lv_module TYPE i.
    DATA lv_height TYPE i.
    DATA lv_x TYPE i.
    DATA lv_y TYPE i.
    DATA lv_printed TYPE string.
      DATA lv_size TYPE i.
      DATA lv_text TYPE string.
      DATA lv_symbol TYPE i.
      DATA lv_block TYPE i.
      DATA lv_shift TYPE i.
      DATA lv_below TYPE abap_bool.
      DATA temp1 TYPE xsdboolean.
      DATA lv_text_x LIKE lv_x.
      DATA lv_text_y LIKE lv_y.
          DATA temp2 TYPE i.
          DATA temp3 TYPE i.
    lv_module = zabapdoc_cl_adoc_label=>dots( mm         = element-module
                                                    resolution = resolution ).
    lv_height = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                    resolution = resolution ).
    lv_x = zabapdoc_cl_adoc_label=>dots( mm         = element-x
                                               resolution = resolution ).
    lv_y = zabapdoc_cl_adoc_label=>dots( mm         = element-y
                                               resolution = resolution ).
    lv_printed = `N,N`.

    IF element-readable IS NOT INITIAL.
      " the interpretation line of the printer shows the data without the
      " parentheses GS1 asks for around the identifiers: the text is a
      " block of one line, centred along the bars, two dots away from them -
      " wider than the bars when the text may be
      lv_size = readable_size( resolution ).
      lv_text = zabapdoc_cl_adoc_label=>gs1_text( element-text ).
      lv_symbol = strlen( zabapdoc_cl_adoc_label_bcode=>code128( element-text ) ) * lv_module.
      lv_block = nmax( val1 = lv_symbol
                             val2 = strlen( lv_text ) * lv_size * 6 DIV 10 + 1 ).
      lv_shift = ( lv_block - lv_symbol ) DIV 2.
      temp1 = boolc( element-readable = zabapdoc_cl_adoc_label=>cs_readable-below ).
      lv_below = temp1.
      lv_text_x = lv_x.
      lv_text_y = lv_y.
      " below the bars of the turned symbol: left of them (rotated), above
      " them (inverted), right of them (bottom up)
      CASE element-orientation.
        WHEN zabapdoc_cl_adoc_label=>cs_orientation-rotated.
          IF lv_below = abap_true.
            lv_x = lv_x + lv_size + 2.
          ELSE.
            lv_text_x = lv_x + lv_height + 2.
          ENDIF.
        WHEN zabapdoc_cl_adoc_label=>cs_orientation-inverted.
          IF lv_below = abap_true.
            lv_y = lv_y + lv_size + 2.
          ELSE.
            lv_text_y = lv_y + lv_height + 2.
          ENDIF.
        WHEN zabapdoc_cl_adoc_label=>cs_orientation-bottom_up.
          IF lv_below = abap_true.
            temp2 = lv_x + lv_height + 2.
          ELSE.
            temp2 = lv_x - lv_size - 2.
          ENDIF.
          lv_text_x = temp2.
        WHEN OTHERS.
          IF lv_below = abap_true.
            temp3 = lv_y + lv_height + 2.
          ELSE.
            temp3 = lv_y - lv_size - 2.
          ENDIF.
          lv_text_y = temp3.
      ENDCASE.
      IF lv_text_x < 0 OR lv_text_y < 0.
        " no room for a field above the bars: the line of the printer
        lv_printed = readable( element ).
      ELSE.
        IF element-orientation = zabapdoc_cl_adoc_label=>cs_orientation-rotated
            OR element-orientation = zabapdoc_cl_adoc_label=>cs_orientation-bottom_up.
          lv_text_y = nmax( val1 = 0
                            val2 = lv_text_y - lv_shift ).
        ELSE.
          lv_text_x = nmax( val1 = 0
                            val2 = lv_text_x - lv_shift ).
        ENDIF.
        lv_line = |^FO{ lv_text_x },{ lv_text_y }^A0{ element-orientation },{ lv_size },{ lv_size }| &&
                  |^FB{ lv_block },1,0,C,0{ field_data( val   = lv_text
                                                        block = abap_true ) }\n|.
      ENDIF.
    ENDIF.

    result = |^FO{ lv_x },{ lv_y }|.
    IF lv_printed <> `N,N`.
      result = result && readable_font( element    = element
                                        resolution = resolution ).
    ENDIF.
    result = result && |^BY{ lv_module }^BC{ element-orientation },{ lv_height },{ lv_printed },N,N| &&
             field_data( code128_data( element-text ) ) && |\n{ lv_line }|.

  ENDMETHOD.

  METHOD code128_data.

    DATA lv_set   TYPE string.
    DATA lv_index TYPE i.
    DATA lv_first TYPE i.
    DATA lv_run   TYPE i.

    DATA lt_symbol TYPE string_table.
    DATA lv_count TYPE i.
    FIELD-SYMBOLS <temp4> LIKE LINE OF lt_symbol.
    DATA temp5 LIKE sy-tabix.
      DATA lv_symbol LIKE LINE OF lt_symbol.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_symbol.
      DATA temp2 LIKE sy-tabix.
          FIELD-SYMBOLS <temp6> LIKE LINE OF lt_symbol.
          DATA temp7 LIKE sy-tabix.
    lt_symbol = symbols( |{ val }| ).
    lv_count = lines( lt_symbol ).

    " the start: C when the data begins with four digits - behind an FNC1,
    " where GS1 data begins - or is two digits alone
    lv_first = 1.
    IF lv_count > 0.
      temp5 = sy-tabix.
      READ TABLE lt_symbol INDEX 1 ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lv_count > 0 AND <temp4> = c_fnc1.
      lv_first = 2.
    ENDIF.
    lv_run = digits( symbols = lt_symbol
                     from    = lv_first ).
    IF lv_run >= 4 OR ( lv_run = 2 AND lv_count = lv_first + 1 ).
      lv_set = `C`.
      result = `>;`.
    ELSE.
      lv_set = `B`.
      result = `>:`.
    ENDIF.

    lv_index = 1.
    WHILE lv_index <= lv_count.
      temp2 = sy-tabix.
      READ TABLE lt_symbol INDEX lv_index ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_symbol = <temp1>.

      IF lv_symbol = c_fnc1.
        result = result && `>8`.
        lv_index = lv_index + 1.
        CONTINUE.
      ENDIF.

      lv_run = digits( symbols = lt_symbol
                       from    = lv_index ).

      IF lv_set = `C`.
        IF lv_run >= 2.
          temp7 = sy-tabix.
          READ TABLE lt_symbol INDEX lv_index + 1 ASSIGNING <temp6>.
          sy-tabix = temp7.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          result = result && lv_symbol && <temp6>.
          lv_index = lv_index + 2.
          CONTINUE.
        ENDIF.
        lv_set = `B`.
        result = result && `>6`.
        CONTINUE.
      ENDIF.

      " in B: a run of six digits, or of four that ends the data, is worth
      " the change to C - an odd one after its first digit
      IF lv_run >= 6 OR ( lv_run >= 4 AND lv_index + lv_run - 1 = lv_count ).
        IF lv_run MOD 2 = 1.
          result = result && lv_symbol.
          lv_index = lv_index + 1.
        ENDIF.
        lv_set = `C`.
        result = result && `>5`.
        CONTINUE.
      ENDIF.

      " > introduces an invocation code: >0 is the character itself (>< is ^)
      IF lv_symbol = `>`.
        result = result && `>0`.
      ELSE.
        result = result && lv_symbol.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD symbols.

    DATA lt_gs1   TYPE zabapdoc_cl_adoc_label_ctx=>ty_t_gs1.
    DATA ls_gs1   TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_gs1.
    DATA lv_rest  TYPE string.
    DATA lv_close TYPE i.
    DATA lv_next  TYPE i.
        DATA temp1 TYPE string.
    DATA temp8 TYPE xstring.
    DATA lv_separator TYPE string.
    DATA lv_data TYPE string.
    TYPES temp2 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_field TYPE temp2.
    DATA lv_field LIKE LINE OF lt_field.

    IF strlen( val ) = 0 OR val(1) <> `(`.
      " a blank is a character of its own: substring( ) keeps it
      DO strlen( val ) TIMES.
        temp1 = substring( val = val off = sy-index - 1 len = 1 ).
        INSERT temp1 INTO TABLE result.
      ENDDO.
      RETURN.
    ENDIF.

    " (ai)value(ai)value ... as the pairs of the GS1 element string
    lv_rest = val.
    WHILE lv_rest IS NOT INITIAL.
      lv_close = find( val = lv_rest
                       sub = `)` ).
      IF lv_rest(1) <> `(` OR lv_close < 2.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |Label: { val } is no GS1 data - (AI)value(AI)value|.
      ENDIF.
      CLEAR ls_gs1.
      ls_gs1-ai = substring( val = lv_rest
                             off = 1
                             len = lv_close - 1 ).
      lv_rest = substring( val = lv_rest
                           off = lv_close + 1 ).
      lv_next = find( val = lv_rest
                      sub = `(` ).
      IF lv_next < 0.
        ls_gs1-value = lv_rest.
        CLEAR lv_rest.
      ELSE.
        ls_gs1-value = substring( val = lv_rest
                                  len = lv_next ).
        lv_rest = substring( val = lv_rest
                             off = lv_next ).
      ENDIF.
      INSERT ls_gs1 INTO TABLE lt_gs1.
    ENDWHILE.

    " the element string with a group separator behind every value of a
    " variable length that is followed by another: there the symbol has FNC1
    temp8 = `1D`.
    lv_separator = zabapdoc_cl_adoc_label_ctx=>conv_get_string_by_xstring( temp8 ).
    lv_data = zabapdoc_cl_adoc_label_ctx=>barcode_gs1_build( t_gs1       = lt_gs1
                                                                   separator   = lv_separator
                                                                   check_digit = abap_true ).
    INSERT c_fnc1 INTO TABLE result.
    SPLIT lv_data AT lv_separator INTO TABLE lt_field.
    LOOP AT lt_field INTO lv_field.
      IF sy-tabix > 1.
        INSERT c_fnc1 INTO TABLE result.
      ENDIF.
      INSERT LINES OF symbols( lv_field ) INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD digits.

    DATA lv_index TYPE i.
      DATA lv_symbol LIKE LINE OF symbols.
      FIELD-SYMBOLS <temp3> LIKE LINE OF symbols.
      DATA temp4 LIKE sy-tabix.

    lv_index = from.
    WHILE lv_index <= lines( symbols ).
      temp4 = sy-tabix.
      READ TABLE symbols INDEX lv_index ASSIGNING <temp3>.
      sy-tabix = temp4.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_symbol = <temp3>.
      IF strlen( lv_symbol ) <> 1 OR lv_symbol CN `0123456789`.
        EXIT.
      ENDIF.
      result = result + 1.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD image.

    " the graphic field in ASCII hexadecimal, compressed: the number of
    " bytes twice (for the ASCII form both are those of the image), the
    " bytes of a row
    DATA lv_bytes TYPE i.
    DATA lv_total TYPE i.
    lv_bytes = zabapdoc_cl_adoc_label_image=>bytes_per_row( element-t_row ).
    lv_total = lv_bytes * lines( element-t_row ).

    result = origin( x          = element-x
                     y          = element-y
                     resolution = resolution ) &&
             |^GFA,{ lv_total },{ lv_total },{ lv_bytes },| &&
             zabapdoc_cl_adoc_label_image=>compress( element-t_row ) && |^FS\n|.

  ENDMETHOD.

  METHOD ellipse.

    " the graphic circle when width and height are the same, else the
    " graphic ellipse; the thickness two dots at least
    DATA lv_width TYPE i.
    DATA lv_height TYPE i.
    DATA lv_thickness TYPE i.
    lv_width = zabapdoc_cl_adoc_label=>dots( mm         = element-width
                                                   resolution = resolution ).
    lv_height = zabapdoc_cl_adoc_label=>dots( mm         = element-height
                                                    resolution = resolution ).
    lv_thickness = nmax( val1 = 2
                               val2 = zabapdoc_cl_adoc_label=>dots( mm         = element-thickness
                                                                    resolution = resolution ) ).

    result = origin( x          = element-x
                     y          = element-y
                     resolution = resolution ).
    IF lv_width = lv_height.
      result = result && |^GC{ lv_width },{ lv_thickness },{ color( element ) }^FS\n|.
    ELSE.
      result = result && |^GE{ lv_width },{ lv_height },{ lv_thickness },{ color( element ) }^FS\n|.
    ENDIF.

  ENDMETHOD.

  METHOD readable.

    CASE element-readable.
      WHEN zabapdoc_cl_adoc_label=>cs_readable-below.
        result = `Y,N`.
      WHEN zabapdoc_cl_adoc_label=>cs_readable-above.
        result = `Y,Y`.
      WHEN OTHERS.
        result = `N,N`.
    ENDCASE.

  ENDMETHOD.

  METHOD readable_font.
    DATA lv_height TYPE i.

    IF element-readable IS INITIAL.
      RETURN.
    ENDIF.
    lv_height = readable_size( resolution ).
    result = |^A0{ element-orientation },{ lv_height },{ lv_height }|.

  ENDMETHOD.

  METHOD readable_size.

    result = nmax( val1 = 10
                   val2 = zabapdoc_cl_adoc_label=>dots( mm         = zabapdoc_cl_adoc_label=>readable_height
                                                        resolution = resolution ) ).

  ENDMETHOD.

  METHOD color.

    result = element-color.
    IF result IS INITIAL.
      result = zabapdoc_cl_adoc_label=>cs_color-black.
    ENDIF.

  ENDMETHOD.

  METHOD origin.

    result = |^FO{ zabapdoc_cl_adoc_label=>dots( mm         = x
                                                 resolution = resolution ) },| &&
             |{ zabapdoc_cl_adoc_label=>dots( mm         = y
                                              resolution = resolution ) }|.

  ENDMETHOD.

  METHOD field_data.

    DATA lv_byte TYPE x LENGTH 1.
      DATA temp9 TYPE xstring.
      DATA lv_controls TYPE string.

    " the indicator first, so that the values written for the others are
    " not escaped again
    result = replace( val  = val
                      sub  = `\`
                      with = `\5C`
                      occ  = 0 ).
    IF block = abap_true.
      " for the block, as hexadecimal values too: \\ a backslash, \& a line feed
      result = replace( val  = result
                        sub  = `\5C`
                        with = `\5C\5C`
                        occ  = 0 ).
      result = replace( val  = result
                        sub  = |\n|
                        with = `\5C&`
                        occ  = 0 ).
    ENDIF.
    IF controls = abap_true.
      " U+0001 to U+001F
      temp9 = `0102030405060708090A0B0C0D0E0F101112131415161718191A1B1C1D1E1F`.
      lv_controls = zabapdoc_cl_adoc_label_ctx=>conv_get_string_by_xstring(
          temp9 ).
      IF result CA lv_controls.
        DO strlen( lv_controls ) TIMES.
          lv_byte = sy-index.
          result = replace( val  = result
                            sub  = substring( val = lv_controls
                                              off = sy-index - 1
                                              len = 1 )
                            with = |\\{ lv_byte }|
                            occ  = 0 ).
        ENDDO.
      ENDIF.
    ENDIF.
    result = replace( val  = result
                      sub  = `^`
                      with = `\5E`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `~`
                      with = `\7E`
                      occ  = 0 ).
    IF result = val.
      result = |^FD{ result }^FS|.
    ELSE.
      result = |^FH\\^FD{ result }^FS|.
    ENDIF.

  ENDMETHOD.

ENDCLASS.
