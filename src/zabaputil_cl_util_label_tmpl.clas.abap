CLASS zabaputil_cl_util_label_tmpl DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A template is a label made by zabaputil_cl_util_label=>template( ):
    " its texts and the data of its barcodes may hold placeholders {name}.
    " fill( ) puts the values in and returns a new label, built element by
    " element through the facade - checked as a label built by hand. {{ and
    " }} are the braces themselves; a name is compared without regard to
    " case.

    TYPES:
      "! A value for a placeholder
      BEGIN OF ty_s_value,
        name  TYPE string,
        value TYPE string,
      END OF ty_s_value.
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH EMPTY KEY.

    "! The template filled with values. Raises for a placeholder without a
    "! value, for a brace that opens no placeholder and for data a barcode
    "! cannot hold
    "! @parameter template | a template, or a label
    "! @parameter t_value  | the values by name
    CLASS-METHODS fill
      IMPORTING
        !template     TYPE REF TO zabaputil_cl_util_label
        t_value       TYPE ty_t_value
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

    "! The template filled with the components of a flat structure: a
    "! component fills the placeholder of its name, its value as a string
    "! template writes it
    "! @parameter template | a template, or a label
    "! @parameter data     | a flat structure
    CLASS-METHODS fill_structure
      IMPORTING
        !template     TYPE REF TO zabaputil_cl_util_label
        !data         TYPE any
      RETURNING
        VALUE(result) TYPE REF TO zabaputil_cl_util_label.

    "! The names of the placeholders of a template, each once, in the order
    "! they first occur, in upper case
    "! @parameter template | a template, or a label
    CLASS-METHODS names
      IMPORTING
        !template     TYPE REF TO zabaputil_cl_util_label
      RETURNING
        VALUE(result) TYPE string_table.

    "! A text with its placeholders filled
    "! @parameter val     | the text
    "! @parameter t_value | the values by name
    CLASS-METHODS replace_placeholders
      IMPORTING
        val           TYPE string
        t_value       TYPE ty_t_value
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! The names of the placeholders of a text
    CLASS-METHODS names_of
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string_table.

ENDCLASS.



CLASS zabaputil_cl_util_label_tmpl IMPLEMENTATION.

  METHOD fill.

    DATA(ls_label) = template->get( ).
    result = zabaputil_cl_util_label=>create( width      = ls_label-width
                                              height     = ls_label-height
                                              resolution = ls_label-resolution ).

    " every element again through the facade, its text filled
    LOOP AT ls_label-t_element INTO DATA(ls_element).
      CASE ls_element-kind.
        WHEN zabaputil_cl_util_label=>cs_kind-text.
          DATA(lv_text) = replace_placeholders( val     = ls_element-text
                                                t_value = t_value ).
          IF ls_element-max_lines > 0.
            result->text_block( x           = ls_element-x
                                y           = ls_element-y
                                block_width = ls_element-block_width
                                max_lines   = ls_element-max_lines
                                height      = ls_element-height
                                text        = lv_text
                                width       = ls_element-width
                                align       = ls_element-align
                                spacing     = ls_element-spacing
                                orientation = ls_element-orientation
                                font        = COND string( WHEN ls_element-font IS INITIAL
                                                           THEN zabaputil_cl_util_label=>cs_font-scalable
                                                           ELSE ls_element-font )
                                reverse     = ls_element-reverse ).
          ELSE.
            result->text( x           = ls_element-x
                          y           = ls_element-y
                          height      = ls_element-height
                          text        = lv_text
                          width       = ls_element-width
                          orientation = ls_element-orientation
                          font        = COND string( WHEN ls_element-font IS INITIAL
                                                     THEN zabaputil_cl_util_label=>cs_font-scalable
                                                     ELSE ls_element-font )
                          reverse     = ls_element-reverse ).
          ENDIF.
        WHEN zabaputil_cl_util_label=>cs_kind-barcode.
          result->barcode( type        = ls_element-barcode
                           x           = ls_element-x
                           y           = ls_element-y
                           data        = replace_placeholders( val     = ls_element-text
                                                               t_value = t_value )
                           height      = ls_element-height
                           module      = ls_element-module
                           orientation = ls_element-orientation
                           ecc         = COND string( WHEN ls_element-ecc IS INITIAL THEN `M` ELSE ls_element-ecc )
                           reverse     = ls_element-reverse
                           readable    = COND string( WHEN ls_element-readable IS INITIAL
                                                      THEN zabaputil_cl_util_label=>cs_readable-none
                                                      ELSE ls_element-readable ) ).
        WHEN zabaputil_cl_util_label=>cs_kind-box.
          result->box( x         = ls_element-x
                       y         = ls_element-y
                       width     = ls_element-width
                       height    = ls_element-height
                       thickness = ls_element-thickness
                       rounding  = ls_element-rounding
                       color     = COND string( WHEN ls_element-color IS INITIAL
                                                THEN zabaputil_cl_util_label=>cs_color-black
                                                ELSE ls_element-color ) ).
        WHEN zabaputil_cl_util_label=>cs_kind-line.
          result->line( x1        = ls_element-x
                        y1        = ls_element-y
                        x2        = ls_element-x2
                        y2        = ls_element-y2
                        thickness = ls_element-thickness
                        color     = COND string( WHEN ls_element-color IS INITIAL
                                                THEN zabaputil_cl_util_label=>cs_color-black
                                                ELSE ls_element-color ) ).
        WHEN zabaputil_cl_util_label=>cs_kind-ellipse.
          result->ellipse( x         = ls_element-x
                           y         = ls_element-y
                           width     = ls_element-width
                           height    = ls_element-height
                           thickness = ls_element-thickness
                           color     = COND string( WHEN ls_element-color IS INITIAL
                                                THEN zabaputil_cl_util_label=>cs_color-black
                                                ELSE ls_element-color ) ).
        WHEN zabaputil_cl_util_label=>cs_kind-image.
          result->image( x    = ls_element-x
                         y    = ls_element-y
                         rows = ls_element-t_row ).
      ENDCASE.
    ENDLOOP.

    IF ls_label-copies > 1.
      result->copies( ls_label-copies ).
    ENDIF.

  ENDMETHOD.

  METHOD fill_structure.

    DATA lt_value TYPE ty_t_value.
    FIELD-SYMBOLS <lv_component> TYPE any.

    LOOP AT zabaputil_cl_util_label_ctx=>rtti_get_t_attri_by_any( data ) INTO DATA(ls_component).
      ASSIGN COMPONENT ls_component-name OF STRUCTURE data TO <lv_component>.
      IF sy-subrc = 0.
        INSERT VALUE #( name  = ls_component-name
                        value = |{ <lv_component> }| ) INTO TABLE lt_value.
      ENDIF.
    ENDLOOP.

    result = fill( template = template
                   t_value  = lt_value ).

  ENDMETHOD.

  METHOD names.

    LOOP AT template->get( )-t_element INTO DATA(ls_element)
         WHERE kind = zabaputil_cl_util_label=>cs_kind-text OR kind = zabaputil_cl_util_label=>cs_kind-barcode.
      LOOP AT names_of( ls_element-text ) INTO DATA(lv_name).
        IF NOT line_exists( result[ table_line = lv_name ] ).
          INSERT lv_name INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD replace_placeholders.

    DATA lv_index TYPE i.

    WHILE lv_index < strlen( val ).
      DATA(lv_char) = substring( val = val
                                 off = lv_index
                                 len = 1 ).
      DATA(lv_next) = ``.
      IF lv_index + 1 < strlen( val ).
        lv_next = substring( val = val
                             off = lv_index + 1
                             len = 1 ).
      ENDIF.

      IF lv_char = `{` AND lv_next = `{`.
        result = result && `{`.
        lv_index = lv_index + 2.
      ELSEIF lv_char = `}` AND lv_next = `}`.
        result = result && `}`.
        lv_index = lv_index + 2.
      ELSEIF lv_char = `{`.
        DATA(lv_close) = find( val = val
                               sub = `}`
                               off = lv_index ).
        IF lv_close < 0.
          RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
            EXPORTING
              val = |Template: a brace opens no placeholder in "{ val }"|.
        ENDIF.
        DATA(lv_name) = to_upper( substring( val = val
                                             off = lv_index + 1
                                             len = lv_close - lv_index - 1 ) ).
        DATA(lv_found) = abap_false.
        LOOP AT t_value INTO DATA(ls_value).
          IF to_upper( ls_value-name ) = lv_name.
            result = result && ls_value-value.
            lv_found = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_found = abap_false.
          RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
            EXPORTING
              val = |Template: there is no value for the placeholder \{{ lv_name }\}|.
        ENDIF.
        lv_index = lv_close + 1.
      ELSEIF lv_char = `}`.
        RAISE EXCEPTION TYPE zabaputil_cx_util_label_error
          EXPORTING
            val = |Template: a brace closes no placeholder in "{ val }"|.
      ELSE.
        result = result && lv_char.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD names_of.

    DATA lv_index TYPE i.

    WHILE lv_index < strlen( val ).
      DATA(lv_two) = substring( val = val
                                off = lv_index
                                len = nmin( val1 = 2
                                            val2 = strlen( val ) - lv_index ) ).
      IF lv_two = `{{` OR lv_two = `}}`.
        lv_index = lv_index + 2.
        CONTINUE.
      ENDIF.
      IF substring( val = val
                    off = lv_index
                    len = 1 ) = `{`.
        DATA(lv_close) = find( val = val
                               sub = `}`
                               off = lv_index ).
        IF lv_close < 0.
          RETURN.
        ENDIF.
        DATA(lv_name) = to_upper( substring( val = val
                                             off = lv_index + 1
                                             len = lv_close - lv_index - 1 ) ).
        IF NOT line_exists( result[ table_line = lv_name ] ).
          INSERT lv_name INTO TABLE result.
        ENDIF.
        lv_index = lv_close + 1.
        CONTINUE.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

ENDCLASS.
