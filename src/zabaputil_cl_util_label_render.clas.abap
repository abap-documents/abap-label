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

    result = |{ result }^XZ\n|.

  ENDMETHOD.

ENDCLASS.
