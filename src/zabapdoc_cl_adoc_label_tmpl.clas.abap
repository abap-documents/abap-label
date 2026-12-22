CLASS zabapdoc_cl_adoc_label_tmpl DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A template is a label made by zabapdoc_cl_adoc_label=>template( ):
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
    TYPES ty_t_value TYPE STANDARD TABLE OF ty_s_value WITH DEFAULT KEY.

    "! The template filled with values. Raises for a placeholder without a
    "! value, for a brace that opens or closes no placeholder and for data a
    "! barcode cannot hold
    "! @parameter template | a template, or a label
    "! @parameter t_value  | the values by name
    CLASS-METHODS fill
      IMPORTING
        !template     TYPE REF TO zabapdoc_cl_adoc_label
        t_value       TYPE ty_t_value
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! The template filled with the components of a flat structure: a
    "! component fills the placeholder of its name, its value as a string
    "! template writes it
    "! @parameter template | a template, or a label
    "! @parameter data     | a flat structure
    CLASS-METHODS fill_structure
      IMPORTING
        !template     TYPE REF TO zabapdoc_cl_adoc_label
        !data         TYPE any
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_label.

    "! The names of the placeholders of a template, each once, in the order
    "! they first occur, in upper case
    "! @parameter template | a template, or a label
    CLASS-METHODS names
      IMPORTING
        !template     TYPE REF TO zabapdoc_cl_adoc_label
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



CLASS zabapdoc_cl_adoc_label_tmpl IMPLEMENTATION.

  METHOD fill.

    DATA ls_label TYPE zabapdoc_cl_adoc_label=>ty_s_label.
    DATA ls_element LIKE LINE OF ls_label-t_element.
          DATA lv_text TYPE string.
            DATA temp32 TYPE string.
            DATA temp33 TYPE string.
          DATA temp34 TYPE string.
          DATA temp1 TYPE string.
          DATA temp35 TYPE string.
          DATA temp36 TYPE string.
          DATA temp37 TYPE string.
    ls_label = template->get( ).
    result = zabapdoc_cl_adoc_label=>create( width      = ls_label-width
                                              height     = ls_label-height
                                              resolution = ls_label-resolution ).

    " every element again through the facade, its text filled
    LOOP AT ls_label-t_element INTO ls_element.
      CASE ls_element-kind.
        WHEN zabapdoc_cl_adoc_label=>cs_kind-text.
          lv_text = replace_placeholders( val     = ls_element-text
                                                t_value = t_value ).
          IF ls_element-max_lines > 0.
            IF ls_element-font IS INITIAL.
              temp32 = zabapdoc_cl_adoc_label=>cs_font-scalable.
            ELSE.
              temp32 = ls_element-font.
            ENDIF.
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
                                font        = temp32
                                reverse     = ls_element-reverse ).
          ELSE.
            IF ls_element-font IS INITIAL.
              temp33 = zabapdoc_cl_adoc_label=>cs_font-scalable.
            ELSE.
              temp33 = ls_element-font.
            ENDIF.
            result->text( x           = ls_element-x
                          y           = ls_element-y
                          height      = ls_element-height
                          text        = lv_text
                          width       = ls_element-width
                          orientation = ls_element-orientation
                          font        = temp33
                          reverse     = ls_element-reverse ).
          ENDIF.
        WHEN zabapdoc_cl_adoc_label=>cs_kind-barcode.
          IF ls_element-ecc IS INITIAL.
            temp34 = `M`.
          ELSE.
            temp34 = ls_element-ecc.
          ENDIF.
          IF ls_element-readable IS INITIAL.
            temp1 = zabapdoc_cl_adoc_label=>cs_readable-none.
          ELSE.
            temp1 = ls_element-readable.
          ENDIF.
          result->barcode( type        = ls_element-barcode
                           x           = ls_element-x
                           y           = ls_element-y
                           data        = replace_placeholders( val     = ls_element-text
                                                               t_value = t_value )
                           height      = ls_element-height
                           module      = ls_element-module
                           orientation = ls_element-orientation
                           ecc         = temp34
                           reverse     = ls_element-reverse
                           readable    = temp1 ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-box.
          IF ls_element-color IS INITIAL.
            temp35 = zabapdoc_cl_adoc_label=>cs_color-black.
          ELSE.
            temp35 = ls_element-color.
          ENDIF.
          result->box( x         = ls_element-x
                       y         = ls_element-y
                       width     = ls_element-width
                       height    = ls_element-height
                       thickness = ls_element-thickness
                       rounding  = ls_element-rounding
                       color     = temp35 ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-line.
          IF ls_element-color IS INITIAL.
            temp36 = zabapdoc_cl_adoc_label=>cs_color-black.
          ELSE.
            temp36 = ls_element-color.
          ENDIF.
          result->line( x1        = ls_element-x
                        y1        = ls_element-y
                        x2        = ls_element-x2
                        y2        = ls_element-y2
                        thickness = ls_element-thickness
                        color     = temp36 ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-ellipse.
          IF ls_element-color IS INITIAL.
            temp37 = zabapdoc_cl_adoc_label=>cs_color-black.
          ELSE.
            temp37 = ls_element-color.
          ENDIF.
          result->ellipse( x         = ls_element-x
                           y         = ls_element-y
                           width     = ls_element-width
                           height    = ls_element-height
                           thickness = ls_element-thickness
                           color     = temp37 ).
        WHEN zabapdoc_cl_adoc_label=>cs_kind-image.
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

    DATA temp38 TYPE abap_component_tab.
    DATA ls_component LIKE LINE OF temp38.
        DATA temp39 TYPE zabapdoc_cl_adoc_label_tmpl=>ty_s_value.
    temp38 = zabapdoc_cl_adoc_label_ctx=>rtti_get_t_attri_by_any( data ).
    LOOP AT temp38 INTO ls_component.
      ASSIGN COMPONENT ls_component-name OF STRUCTURE data TO <lv_component>.
      IF sy-subrc = 0.
        CLEAR temp39.
        temp39-name = ls_component-name.
        temp39-value = |{ <lv_component> }|.
        INSERT temp39 INTO TABLE lt_value.
      ENDIF.
    ENDLOOP.

    result = fill( template = template
                   t_value  = lt_value ).

  ENDMETHOD.

  METHOD names.

    DATA temp40 TYPE zabapdoc_cl_adoc_label=>ty_t_element.
    DATA ls_element LIKE LINE OF temp40.
      DATA temp41 TYPE string_table.
      DATA lv_name LIKE LINE OF temp41.
        DATA temp42 LIKE sy-subrc.
    temp40 = template->get( )-t_element.
    LOOP AT temp40 INTO ls_element
         WHERE kind = zabapdoc_cl_adoc_label=>cs_kind-text OR kind = zabapdoc_cl_adoc_label=>cs_kind-barcode.
      temp41 = names_of( ls_element-text ).
      LOOP AT temp41 INTO lv_name.
        READ TABLE result WITH KEY table_line = lv_name TRANSPORTING NO FIELDS.
        temp42 = sy-subrc.
        IF NOT temp42 = 0.
          INSERT lv_name INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD replace_placeholders.

    DATA lv_index TYPE i.
      DATA lv_char TYPE string.
      DATA lv_next TYPE string.
        DATA lv_close TYPE i.
        DATA lv_name TYPE string.
        DATA lv_found LIKE abap_false.
        DATA ls_value LIKE LINE OF t_value.

    WHILE lv_index < strlen( val ).
      lv_char = substring( val = val
                                 off = lv_index
                                 len = 1 ).
      lv_next = ``.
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
        lv_close = find( val = val
                               sub = `}`
                               off = lv_index ).
        IF lv_close < 0.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |Template: a brace opens no placeholder in "{ val }"|.
        ENDIF.
        lv_name = to_upper( substring( val = val
                                             off = lv_index + 1
                                             len = lv_close - lv_index - 1 ) ).
        lv_found = abap_false.
        LOOP AT t_value INTO ls_value.
          IF to_upper( ls_value-name ) = lv_name.
            result = result && ls_value-value.
            lv_found = abap_true.
            EXIT.
          ENDIF.
        ENDLOOP.
        IF lv_found = abap_false.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |Template: there is no value for the placeholder \{{ lv_name }\}|.
        ENDIF.
        lv_index = lv_close + 1.
      ELSEIF lv_char = `}`.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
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
      DATA lv_two TYPE string.
        DATA lv_close TYPE i.
        DATA lv_name TYPE string.
        DATA temp43 LIKE sy-subrc.

    WHILE lv_index < strlen( val ).
      lv_two = substring( val = val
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
        lv_close = find( val = val
                               sub = `}`
                               off = lv_index ).
        IF lv_close < 0.
          RETURN.
        ENDIF.
        lv_name = to_upper( substring( val = val
                                             off = lv_index + 1
                                             len = lv_close - lv_index - 1 ) ).
        READ TABLE result WITH KEY table_line = lv_name TRANSPORTING NO FIELDS.
        temp43 = sy-subrc.
        IF NOT temp43 = 0.
          INSERT lv_name INTO TABLE result.
        ENDIF.
        lv_index = lv_close + 1.
        CONTINUE.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

ENDCLASS.
