CLASS zabaputil_cl_util_label_render DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " The label in the printer language: the frame of the format - its
    " start, UTF-8 as the character set, the print width, the label length,
    " the label home - and one field per element, in dots of the printer.
    " One command per line; the printer ignores the line feeds.

    "! The label in the printer language
    "! @parameter label | the model, as zabaputil_cl_util_label=>get( ) returns it
    CLASS-METHODS render
      IMPORTING
        label         TYPE zabaputil_cl_util_label=>ty_s_label
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.
  PRIVATE SECTION.

    "! The field data of a text: the characters the printer language
    "! reserves (^ ~ and the hexadecimal indicator \) as hexadecimal values,
    "! and the command that announces them when there is one
    CLASS-METHODS field_data
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS text
      IMPORTING
        element       TYPE zabaputil_cl_util_label=>ty_s_element
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The field origin: the top left corner of a field, in dots
    CLASS-METHODS origin
      IMPORTING
        x             TYPE zabaputil_cl_util_label=>ty_mm
        y             TYPE zabaputil_cl_util_label=>ty_mm
        resolution    TYPE i
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.



CLASS zabaputil_cl_util_label_render IMPLEMENTATION.

  METHOD render.

    DATA(lv_width) = zabaputil_cl_util_label=>dots( mm         = label-width
                                                    resolution = label-resolution ).
    DATA(lv_length) = zabaputil_cl_util_label=>dots( mm         = label-height
                                                     resolution = label-resolution ).

    " start of the format, UTF-8, print width, label length, label home
    result = |^XA\n| &&
             |^CI28\n| &&
             |^PW{ lv_width }\n| &&
             |^LL{ lv_length }\n| &&
             |^LH0,0\n|.

    LOOP AT label-t_element INTO DATA(ls_element).
      CASE ls_element-kind.
        WHEN zabaputil_cl_util_label=>cs_kind-text.
          result = result && text( element    = ls_element
                                   resolution = label-resolution ).
      ENDCASE.
    ENDLOOP.

    result = |{ result }^XZ\n|.

  ENDMETHOD.

  METHOD text.

    " the scalable font 0: orientation, height and width of the characters
    result = origin( x          = element-x
                     y          = element-y
                     resolution = resolution ) &&
             |^A0{ element-orientation },| &&
             |{ zabaputil_cl_util_label=>dots( mm         = element-height
                                               resolution = resolution ) },| &&
             |{ zabaputil_cl_util_label=>dots( mm         = element-width
                                               resolution = resolution ) }| &&
             field_data( element-text ) && |\n|.

  ENDMETHOD.

  METHOD origin.

    result = |^FO{ zabaputil_cl_util_label=>dots( mm         = x
                                                  resolution = resolution ) },| &&
             |{ zabaputil_cl_util_label=>dots( mm         = y
                                               resolution = resolution ) }|.

  ENDMETHOD.

  METHOD field_data.

    " the indicator first, so that the values written for the others are
    " not escaped again
    result = replace( val  = val
                      sub  = `\`
                      with = `\5C`
                      occ  = 0 ).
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
