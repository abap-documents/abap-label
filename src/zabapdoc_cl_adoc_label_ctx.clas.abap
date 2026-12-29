CLASS zabapdoc_cl_adoc_label_ctx DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    " abap-util - a wrapper around the SAP environment for ABAP Cloud & Standard ABAP
    " origin: https://github.com/abap-util/technical-api
    " license: MIT.

    CONSTANTS:
      BEGIN OF cs_ui5_msg_type,
        e TYPE string VALUE `Error` ##NO_TEXT,
        s TYPE string VALUE `Success` ##NO_TEXT,
        w TYPE string VALUE `Warning` ##NO_TEXT,
        i TYPE string VALUE `Information` ##NO_TEXT,
      END OF cs_ui5_msg_type.

    " Environment-abstracted character/format constants. Callers must read
    " these from this class instead of referencing cl_abap_char_utilities /
    " cl_abap_format directly, so the dependency on those SAP standard classes
    " lives in exactly one place (this class' class_constructor) and can be
    " ported once for non-ABAP runtimes (e.g. transpiled JS).
    CLASS-DATA cv_char_util_newline        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_cr_lf          TYPE c LENGTH 2 READ-ONLY.
    CLASS-DATA cv_char_util_horizontal_tab TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_charsize       TYPE i          READ-ONLY.
    CLASS-DATA cv_format_e_xml_attr             TYPE i          READ-ONLY.

    " RTTI type-kind / kind / visibility constants, so callers can branch on
    " stored type_kind/kind fields without referencing cl_abap_typedescr /
    " cl_abap_objectdescr directly.
    CLASS-DATA cv_typedescr_typekind_table   TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_dref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_oref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct1 TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct2 TYPE c LENGTH 1 READ-ONLY.

    " the three elementary kinds whose JSON form is not their ABAP form
    " (ISO date/time strings, ISO timestamps) - what a caller converting a
    " scalar between the two representations has to branch on
    CLASS-DATA cv_typedescr_typekind_date    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_time    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_packed  TYPE c LENGTH 1 READ-ONLY.

    " a float, which a JSON writer never quotes (it IS a double, see
    " rtti_check_wide_number)
    CLASS-DATA cv_typedescr_typekind_float   TYPE c LENGTH 1 READ-ONLY.

    " the elementary kinds a caller has to tell apart to write a value into
    " a file and to read it back (the XLSX reader and writer): text, a
    " NUMC with its leading zeros, bytes
    CLASS-DATA cv_typedescr_typekind_char    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_num     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_string  TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_hex     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_xstring TYPE c LENGTH 1 READ-ONLY.

    CLASS-DATA cv_typedescr_kind_struct      TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_elem        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_ref         TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_objectdescr_public         TYPE c LENGTH 1 READ-ONLY.

    "! Fills the class data with the constants of cl_abap_char_utilities,
    "! cl_abap_typedescr and the other SAP classes the methods read
    CLASS-METHODS class_constructor.

    TYPES:
      BEGIN OF ty_s_name_value,
        n TYPE string,
        v TYPE string,
      END OF ty_s_name_value.
    TYPES ty_t_name_value TYPE STANDARD TABLE OF ty_s_name_value WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_msg,
        text       TYPE string,
        id         TYPE string,
        no         TYPE string,
        type       TYPE string,
        v1         TYPE string,
        v2         TYPE string,
        v3         TYPE string,
        v4         TYPE string,
        timestampl TYPE timestampl,
        t_meta     TYPE ty_t_name_value,
      END OF ty_s_msg,
      ty_t_msg TYPE STANDARD TABLE OF ty_s_msg WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_msg_box,
        text    TYPE string,
        type    TYPE string,
        title   TYPE string,
        details TYPE string,
        skip    TYPE abap_bool,
      END OF ty_s_msg_box.

    "! Maps a SAP message type (E, A, X, W, S, I) to the UI5 message type
    "! @parameter val    | the SAP message type, upper or lower case, blanks around it ignored
    "! @parameter result | the UI5 type: Error for E, A and X, Warning for W, Success for S, Information for I and for anything else
    CLASS-METHODS ui5_get_msg_type
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Renders messages of any kind as type, title and text of a message box; skip if none is a message.
    "! Type and title come from the most severe message. One message is
    "! the text; several give the headline `N Messages found:` as text
    "! and an HTML list of all texts as details. A plain text counts as
    "! one message of type information. Messages without a text are
    "! dropped.
    "! @parameter val    | any data msg_get_t reads: an exception, a message structure or table, a log object, a plain text
    "! @parameter result | type error, warning, success or information, title the same capitalized; with skip = abap_true all other fields are empty
    CLASS-METHODS ui5_msg_box_format
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_msg_box.

    "! Everything a message box can be built from that is NOT a message.
    "! ui5_msg_box_format( ) is asked first and answers `skip` when nothing
    "! it was handed is a message - this is what runs then, so that a box
    "! the caller asked for always has something to show: a character value
    "! (its own text, markup moved into the details), a number, a table, a
    "! nested structure or tree, an object, a data reference. `text` gets a
    "! one-line headline, `details` the data itself rendered as HTML.
    "! Complex data that is initial answers `skip` - a call over an empty
    "! table stays as silent as it is over an empty message table.
    "! A character value never answers skip, not even an empty one - text
    "! is then empty. type and title are left to the caller.
    "! @parameter val    | any data: a text, a number, a structure, a table, an object or a data reference
    "! @parameter result | text and details filled, type and title always empty; skip = abap_true when there is nothing to show
    CLASS-METHODS ui5_data_box_format
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_msg_box.

    "! Reads the messages out of any data (exception, BAPIRET, SYMSG, BAL, T100, tables of them) as one table.
    "! A plain text becomes one message with that text and no type. A
    "! filled structure always gives one row, also when it has no message
    "! component - its text is then empty. A table of structures without
    "! any message component gives no row at all: its rows are data, not
    "! messages, and none of them is read. A message with class and
    "! number but no text gets its text from the message class.
    "! @parameter val    | an exception, a message structure (BAPIRET2, SYMSG, ...), a table of them, a log object or a plain text
    "! @parameter val2   | fallback, read only when val gives no message - e.g. a default text
    "! @parameter result | one row per message; empty for initial data, numbers, data references, object references that are not bound and a table whose rows have no message component
    CLASS-METHODS msg_get_t
      IMPORTING
        !val          TYPE any
        !val2         TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    "! Is the data object behind the reference a STANDARD table - false for
    "! a sorted or hashed table, for anything that is no table, and for a
    "! reference RTTI cannot describe.
    "! Never raises.
    "! @parameter val    | the data reference; an unbound one answers abap_false
    "! @parameter result | abap_true only for a standard table; abap_false in every other case
    CLASS-METHODS rtti_check_table_standard
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE abap_bool.

    " one component of a flat structure, with the one fact a JSON writer
    " decides by: json_kind is B for a boolean (abap_bool and its DDIC
    " twins, by type name - as ajson tells them apart), N for a number
    " (every numeric kind but a wide one), P for a WIDE number - one that
    " can carry more digits than a double keeps (rtti_check_wide_number) -
    " which ajson writes as a number like N, and a writer whose reader
    " parses into doubles quotes when its text needs the digits, S for a
    " string (character, numeric text, string
    " and binary - all of which |{ }| renders as ajson does), D for a date
    " and T for a time (which ajson writes as ISO text, YYYY-MM-DD and
    " HH:MM:SS, and empty when initial), U for a packed field TYPED
    " timestamp and L for one typed timestampl (by type name as well -
    " ajson writes both as an ISO instant in UTC, time_get_iso_by_stamp
    " and time_get_iso_by_stampl), and empty for a kind no such writer
    " should take on - utclong and an enumeration
    TYPES:
      BEGIN OF ty_s_flat_comp,
        name      TYPE string,
        json_kind TYPE c LENGTH 1,
      END OF ty_s_flat_comp.
    TYPES ty_t_flat_comp TYPE STANDARD TABLE OF ty_s_flat_comp WITH DEFAULT KEY.

    "! The components of the FLAT structure behind a data reference - the
    "! structure itself, or the line of the table it points to -
    "! each with its json_kind (see the type). The components of an include
    "! are listed in its place, under the names the structure addresses
    "! them by (a RENAMING WITH SUFFIX applied, an include of an include
    "! resolved): the included view of the structure, which is what ajson
    "! walks. A table of any kind is asked for its row type - standard,
    "! sorted or hashed; the answer does not say which (see
    "! rtti_check_table_standard). Empty when the reference points to
    "! anything else (a scalar, a table of scalars), when any component - an
    "! included one too - is no elementary one (a nested structure, a
    "! table, a reference), or when a component has no json_kind - so a
    "! caller that gets rows can write every cell of every row as a scalar,
    "! and one that gets none takes the general road.
    "! Never raises.
    "! @parameter val    | a data reference to a structure or to a table of structures of any table kind; an unbound one gives an empty result
    "! @parameter result | one row per component in the order of the structure: its name and its json_kind - B, N, P, S, D, T, U or L
    CLASS-METHODS rtti_get_flat_components
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE ty_t_flat_comp.

    "! Components of a structure with its includes resolved - the included
    "! view of the structure (cl_abap_structdescr->get_included_view), which
    "! is what rtti_get_flat_components and ajson read: every component
    "! under the name the structure addresses it by, the RENAMING suffix of
    "! an include added, an include of an include resolved.
    "! Raises when the type is no structure.
    "! @parameter type   | the description of a structure - of the include (the type of a component whose as_include is abap_true) or of the structure that has includes
    "! @parameter result | one row per component, name and type; no row is an include (as_include and suffix are initial)
    CLASS-METHODS rtti_get_t_attri_by_include
      IMPORTING
        !type         TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    "! Dereferences a reference to a data reference; initial if it is not bound
    "! @parameter val    | a data reference that points to another data reference
    "! @parameter result | the data reference val points to - a reference, not a copy of a value; initial when val is not bound
    CLASS-METHODS unassign_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! Class name of an object reference.
    "! Never raises.
    "! @parameter val    | the object reference; an unbound one gives an empty name
    "! @parameter result | the class name without the CLASS= prefix of the absolute name
    CLASS-METHODS rtti_get_classname_by_ref
      IMPORTING
        val           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string.

    "! Current UTC timestamp, long form
    "! @parameter result | the current moment in UTC, as YYYYMMDDhhmmss with seven decimals
    CLASS-METHODS time_get_timestampl
      RETURNING
        VALUE(result) TYPE timestampl.

    "! Removes leading and trailing blanks and tabs - line breaks stay
    "! @parameter val    | the text, or any value that converts to a string; a string keeps its trailing blanks until here
    "! @parameter result | val without the blanks and tabs at both ends; the ones inside stay, a line break stays too
    CLASS-METHODS c_trim
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! All attributes of an object, public or not, with their type descriptions.
    "! Raises for a reference that is not bound.
    "! @parameter val    | a bound object reference
    "! @parameter result | the attributes table of the class description as RTTI holds it, not filtered by visibility here
    CLASS-METHODS rtti_get_t_attri_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_attrdescr_tab.

    "! Components of a structure, a table line or a reference to one, includes resolved.
    "! Raises for a reference that is not bound, for includes nested
    "! more than 16 levels deep and for a value that is no structure and
    "! no table of structures - an elementary value, a table of them.
    "! The result is cached per type.
    "! @parameter val    | a structure, an internal table with a structured line, or a bound data reference to one of the two
    "! @parameter result | the components, each include replaced by its components with the RENAMING suffix added to the names
    CLASS-METHODS rtti_get_t_attri_by_any
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE cl_abap_structdescr=>component_table.

    "! Type kind of a data object (cl_abap_typedescr=>typekind_*)
    "! @parameter val    | any data object; only its type is looked at, a reference is not followed
    "! @parameter result | the type kind as cl_abap_datadescr - get_data_type_kind gives it for val
    CLASS-METHODS rtti_get_type_kind
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! True if the data object is character-like
    "! @parameter val    | any data object; only its type is looked at
    "! @parameter result | abap_true for the type kinds c, string, n, d and t; abap_false for every other kind
    CLASS-METHODS rtti_check_clike
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! whether a type kind is a number: i, int1, int2, int8, p, f,
    "! decfloat16, decfloat34 - the one list the number checks share. int8
    "! by its value `8`, a constant lower releases do not have. Public for
    "! a caller that holds the type kind of a component, not its value
    "! @parameter val    | the type kind, as rtti_get_type_kind or the type_kind of a type description gives it
    "! @parameter result | abap_false for every other kind - numeric text (n) and the generic decfloat kind are no numbers here
    CLASS-METHODS rtti_check_typekind_number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Cuts a text to a maximum length and ends it with an ellipsis
    "! @parameter val      | the text; one of at most max characters comes back unchanged
    "! @parameter max      | the length of the result in characters, the ellipsis included; 0 or less gives an empty text
    "! @parameter ellipsis | put at the end of a text that was cut; left out when max is not longer than the ellipsis itself
    "! @parameter result   | never longer than max
    CLASS-METHODS c_truncate
      IMPORTING
        val           TYPE clike
        max           TYPE i
        ellipsis      TYPE string DEFAULT `...`
      RETURNING
        VALUE(result) TYPE string.

    " ========== Barcodes (GS1) ==========

    TYPES:
      "! one element string of a GS1 barcode (GS1-128, GS1 DataMatrix, GS1 QR)
      BEGIN OF ty_s_gs1,
        "! application identifier, e.g. `01`, `10`, `3103`
        ai       TYPE string,
        "! GS1 data title, e.g. `GTIN`, `BATCH/LOT`, `NET WEIGHT (kg)`
        title    TYPE string,
        "! the data field as scanned, without AI and separator
        value    TYPE string,
        "! implied decimal places of a measure or amount AI (31nn-36nn, 39nn)
        decimals TYPE i,
        "! the value as a date for the date AIs (11, 12, 13, 15, 16, 17, 4326, 7006)
        date     TYPE d,
      END OF ty_s_gs1.
    TYPES ty_t_gs1 TYPE STANDARD TABLE OF ty_s_gs1 WITH DEFAULT KEY.

    "! Splits a GS1 barcode into its element strings. Accepts the raw scanner
    "! output (optional symbology identifier such as `]C1`/`]d2`/`]Q3`,
    "! variable-length fields terminated by the group separator GS, ASCII 29)
    "! and the human-readable form `(01)09506000134352(10)ABC123`.
    "! Raises zabapdoc_cx_adoc_label_error for an unknown AI, a field that is too
    "! short or too long, non-digits in a numeric field, an invalid date or
    "! (check_digit = abap_true) a wrong check digit in a GS1 key (SSCC, GTIN,
    "! GLN, GSIN, GSRN, GDTI, GCN, GRAI, ITIP).
    "! Also raises for an AI without a value and, in the form with
    "! brackets, for a missing closing bracket. A date with day 00 comes
    "! back as the last day of its month.
    "! @parameter val         | the scan as received, or the form with the AIs in brackets; CR/LF and blanks around it are dropped
    "! @parameter separator   | additional group separator a scanner sends
    "! instead of GS, e.g. `|` or `~`
    "! @parameter check_digit | abap_false accepts a wrong check digit in the GS1 keys
    "! @parameter ref_date    | reference date for the century of YYMMDD dates
    "! (GS1 sliding window), default today
    "! @parameter result      | one row per element string, in the order of the barcode; empty for an empty val
    CLASS-METHODS barcode_gs1_parse
      IMPORTING
        val           TYPE clike
        separator     TYPE clike     OPTIONAL
        check_digit   TYPE abap_bool DEFAULT abap_true
        ref_date      TYPE d         OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_gs1.

    "! Builds a GS1 element string from AI/value pairs - the inverse of
    "! barcode_gs1_parse. A group separator is inserted after every field
    "! that is followed by another one, except for the AIs whose length every
    "! reader knows (00-04, 11-20, 31-36, 41).
    "! Raises for an unknown AI - except with human_readable = abap_true,
    "! where every AI is written as given. The values are not checked,
    "! neither their length nor their characters.
    "! @parameter t_gs1          | the elements in the order to write them; only ai and value are read
    "! @parameter separator      | separator instead of GS (ASCII 29)
    "! @parameter human_readable | abap_true: `(01)...(10)...` for the label text
    "! @parameter check_digit    | abap_true: the value of a GS1 key that ends
    "! with a check digit (SSCC, GTIN, GLN, GSIN, GSRN, GDTI, GCN, GRAI),
    "! given as its digits one short, gets the check
    "! digit; a value of the full length stays as it is
    "! @parameter result         | the element string; empty for an empty table
    CLASS-METHODS barcode_gs1_build
      IMPORTING
        t_gs1          TYPE ty_t_gs1
        separator      TYPE clike     OPTIONAL
        human_readable TYPE abap_bool DEFAULT abap_false
        check_digit    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)  TYPE string.

    "! The GS1 check digit (modulo 10, weights 3-1 from the right) for the
    "! digits of a GTIN-8/12/13/14, GLN, SSCC etc. without the check digit.
    "! Raises for an empty value and for one that holds anything but
    "! digits.
    "! @parameter val    | the digits without the check digit; blanks around them are dropped, the number of digits is not checked
    "! @parameter result | the check digit, one character 0 to 9
    CLASS-METHODS barcode_gs1_calc_check_digit
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! abap_true if the last digit of val is the correct GS1 check digit.
    "! Never raises: a text of fewer than two characters or with anything
    "! but digits is abap_false.
    "! @parameter val    | the whole number with its check digit at the end (GTIN, GLN, SSCC); blanks and tabs around it are ignored
    "! @parameter result | abap_false for a wrong check digit
    CLASS-METHODS check_is_gs1_check_digit
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the system fields sy_get hands out, in the types SYST gives them
    TYPES:
      BEGIN OF ty_s_sy,
        datum TYPE d,
        uzeit TYPE t,
        uname TYPE c LENGTH 12,
        sysid TYPE c LENGTH 8,
        saprl TYPE c LENGTH 4,
      END OF ty_s_sy.

    " THE one place that reads a system field for its VALUE - date, time,
    " user, system id, release. Every other class asks here
    " (sy_get( )-uname), for two reasons: ABAP for Cloud Development reports
    " the old system fields on every statement that names one ("The old
    " variant of SY-DATUM should not be used ..."), so one reader is one
    " finding per field instead of one per use; and the day one of them
    " has to come from another API, it changes here and nowhere else.
    " Not meant: sy-subrc, sy-tabix and sy-index - those are the result of
    " the statement before them and have to be read where it stands
    "! Date, time, user, system id and release of the current session.
    "! Never raises.
    "! @parameter result | datum, uzeit, uname, sysid and saprl as sy has them at the call
    CLASS-METHODS sy_get
      RETURNING
        VALUE(result) TYPE ty_s_sy.

    "! Creates a UUID, 32 characters (cl_system_uuid, then GUID_CREATE).
    "! Raises when neither CL_SYSTEM_UUID nor GUID_CREATE gives a UUID.
    "! @parameter result | the UUID as 32 characters without hyphens
    CLASS-METHODS uuid_get_c32
      RETURNING
        VALUE(result) TYPE string.

    "! Converts UTF-8 binary to text.
    "! Raises when the bytes are no valid UTF-8 (INVALID_UTF8) and when
    "! the system has no code page conversion class
    "! (UNSUPPORTED_CODEPAGE_API).
    "! @parameter val    | the bytes of a text in UTF-8
    "! @parameter result | the text the bytes stand for; empty for no bytes
    CLASS-METHODS conv_get_string_by_xstring
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    "! Converts text to UTF-8 binary.
    "! Raises only when neither CL_ABAP_CONV_CODEPAGE nor
    "! CL_ABAP_CONV_OUT_CE can convert on the system
    "! (UNSUPPORTED_CODEPAGE_API).
    "! @parameter val    | the text; an empty text gives no bytes
    "! @parameter result | the bytes of the text in UTF-8, without a byte order mark
    CLASS-METHODS conv_get_xstring_by_string
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    " abap_true for values that can be rendered into a text without a
    " conversion dump - the elementary types. Anything structured (struct,
    " table, reference) must be excluded before a generic `|{ val }|`.
    "! True if the value can go into a string template - character-like, byte-like or numeric.
    "! Never raises.
    "! @parameter val    | any data object; only its type is looked at, not its content
    "! @parameter result | abap_true for c, n, d, t, string, x, xstring and the numeric types; abap_false for structures, tables and references
    CLASS-METHODS rtti_check_printable
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " The source-code position an exception was raised at, as
    " `<program> / <include> / line <n>`; empty when the runtime supplies
    " none. Wraps cx_root->get_source_position so the dependency on the SAP
    " standard exception API stays inside this class. This is what identifies
    " the failing method for exceptions that carry no text of their own -
    " a CX_SY_MOVE_CAST_ERROR only says which types did not match, the
    " position says where.
    "! Program, include and line where an exception was raised.
    "! Never raises: the result is empty for a reference that is not
    "! bound, when the runtime supplies no position and in the transpiled
    "! runtime (sy-saprl OPEN).
    "! @parameter val    | the exception; a reference that is not bound gives an empty result
    "! @parameter result | program / include / line n - the include only when it differs from the program; empty when no position is known
    CLASS-METHODS error_get_source_position
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE string.

    " Every public, non-static, non-constant attribute of an exception that
    " has a printable value - the class-specific payload the text alone does
    " not carry (source/target type of a cast error, the offending value of a
    " conversion error, DB object of an SQL error, ...). The general cx_root
    " attributes (PREVIOUS, TEXTID, IS_RESUMABLE, KERNEL_ERRID) are skipped -
    " the caller renders them itself or they carry no information.
    "! Public attributes of an exception object as name / value rows.
    "! Lists only instance attributes with a non-initial character-like,
    "! numeric or hex value; PREVIOUS, TEXTID, IS_RESUMABLE and
    "! KERNEL_ERRID are left out. Never raises: the result is empty for a
    "! reference that is not bound and for a class that cannot be
    "! described.
    "! @parameter val    | the exception; a reference that is not bound gives an empty result
    "! @parameter result | n the attribute name, v its value as trimmed text; empty when no attribute has a value
    CLASS-METHODS error_get_attributes
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    "! The rank of a message type, the worse the higher: E, A and X 4, W 3,
    "! S 2, I 1, anything else 0
    "! @parameter val    | the message type, upper or lower case, blanks around it ignored
    "! @parameter result | the rank, 0 to 4; 0 also for an empty value
    CLASS-METHODS msg_get_type_rank
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! Sets one message component (id, no, type, text, v1..4, ...) by its name in a ty_s_msg message.
    "! Also maps ARBGB, TXTNR, NO, M_SEVERITY and TIME_STMP. Never
    "! raises: a TIME_STMP value that is no number leaves the timestamp
    "! empty.
    "! @parameter name   | the component name in upper case: ID, MSGID, NUMBER, MSGNO, TYPE, MSGTY, MESSAGE, TEXT, MESSAGE_V1, MSGV1, V1 and the like
    "! @parameter val    | the value of that component; a table, a structure or a reference is ignored
    "! @parameter msg    | the message built so far; it comes back with the one component set
    "! @parameter result | msg with the component set; msg unchanged for a name that is no message component
    CLASS-METHODS msg_map
      IMPORTING
        name          TYPE clike
        val           TYPE data
        msg           TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    TYPES ty_t_codepoint TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    "! The Unicode code points of a text, one row per character. A
    "! character outside the Basic Multilingual Plane, which a string
    "! holds as two UTF-16 code units, is one row.
    "! Raises when the system has neither of the two classes that convert
    "! a text to UTF-8.
    "! @parameter val    | the text
    "! @parameter result | the code points as numbers (`A` is 65), in the order of the characters; empty for an empty text
    CLASS-METHODS c_get_codepoints
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_codepoint.

    "! Escapes a text for HTML.
    "! Escapes the ampersand, both angle brackets, the double quote and
    "! the single quote - as the entities amp, lt, gt and quot and the
    "! character reference #39. Never raises.
    "! @parameter val    | the text
    "! @parameter result | the text with the five characters escaped; a line break and every other character stay as they are
    CLASS-METHODS c_escape_html
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Escape a text for an XML attribute value: `&`, `<`, `>`, `"` as
    "! entities, LF, CR and TAB as character references (attribute-value
    "! normalization would turn them into blanks), and the control
    "! characters XML 1.0 forbids outright dropped. Degrades when the
    "! codepage API is missing - see the method.
    "! The two non-characters U+FFFE and U+FFFF are dropped as well.
    "! Never raises: on a system without a codepage API the forbidden
    "! characters are not dropped, everything else is escaped all the
    "! same.
    "! @parameter val    | the text
    "! @parameter result | the escaped value, without quotes around it; the apostrophe stays as it is
    CLASS-METHODS c_escape_xml
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! A UTC time stamp as an ISO 8601 instant, `YYYY-MM-DDTHH:MM:SSZ` -
    "! `0000-00-00T00:00:00Z` for an initial one and for one that is no
    "! valid point in time. Statement for statement what
    "! ajson's lcl_abap_to_json=>format_timestamp (zabaputil_cl_util_ajs)
    "! does, because a caller writes it into a document next to what ajson
    "! wrote (abap2UI5's z2ui5_cl_ui5_srv_model=>json_row): the two must not differ in a
    "! single character, whatever the platform makes of an odd value.
    "! Never raises: the return code of the conversion is not checked.
    "! @parameter val    | the UTC time stamp in whole seconds, YYYYMMDDhhmmss
    "! @parameter result | always 20 characters, e.g. 2026-11-23T14:05:09Z
    CLASS-METHODS time_get_iso_by_stamp
      IMPORTING
        val           TYPE timestamp
      RETURNING
        VALUE(result) TYPE string.

    "! The same for a long time stamp, with its fraction -
    "! `YYYY-MM-DDTHH:MM:SS.fZ`, the trailing zeros of the fraction dropped
    "! and a single 0 left of an empty one (format_timestampl of ajson).
    "! Never raises: the return code of the conversion is not checked.
    "! @parameter val    | the UTC time stamp with its seven decimals, e.g. of time_get_timestampl
    "! @parameter result | e.g. 2026-11-23T14:05:09.1234567Z, 2026-11-23T14:05:09.0Z without a fraction, 0000-00-00T00:00:00.0Z for an initial one
    CLASS-METHODS time_get_iso_by_stampl
      IMPORTING
        val           TYPE timestampl
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

    " Whether an elementary type can carry more significant digits than the
    " 15 a double keeps - a packed number longer than 8 bytes (more than 15
    " digits: TZNTSTMPL, DEC 21), an int8 and both decfloats. A JSON reader
    " that parses numbers into doubles (every browser) rounds such a value;
    " a JSON writer quotes it when its text needs the digits. A float is no
    " wide number - it IS a double - and a timestamp is not asked: it
    " travels as ISO text (json_kind U / L)
    CLASS-METHODS rtti_check_wide_number
      IMPORTING
        val           TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the one call of cl_abap_typedescr=>describe_by_data_ref: the
    " description of the data object behind a data reference, unbound for a
    " reference that is not bound. REFERENCE_IS_INITIAL is a classic
    " exception - a functional call ends in a runtime error no CATCH
    " reaches - so the call is written with EXCEPTIONS, and written once:
    " every method that describes a reference asks here and decides itself
    " what an unbound answer means (an empty result, or its own exception)
    CLASS-METHODS rtti_describe_by_data_ref
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_typedescr.

    CLASS-METHODS msg_get_internal
      IMPORTING
        val           TYPE any
        " the RAP-shape check of a structure is a property of its TYPE - a
        " table decides it once for its rows (msg_get_internal_tab) and hands
        " the answer down, instead of asking for every row
        iv_check_rap  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS check_is_rap_struct
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS msg_get_rap
      IMPORTING
        val           TYPE any
        entity_name   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_rap_row
      IMPORTING
        val         TYPE any
        entity_name TYPE string OPTIONAL
      EXPORTING
        messages    TYPE ty_t_msg
        is_row      TYPE abap_bool.

    CLASS-METHODS msg_get_rap_element
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_state_area
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_action
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_pid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_cid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_tky
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_flatten
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS get_comp_str
      IMPORTING
        val           TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS scan_flag_prefix
      IMPORTING
        val           TYPE any
        prefix        TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS msg_get_rap_meta
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS msg_get_rap_fail_text
      IMPORTING
        cause         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " The base value of an IF_ABAP_BEHV=>T_FAIL_CAUSE value, from its name;
    " -1 for a name this release does not know.
    CLASS-METHODS msg_get_rap_cause_value
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    " What a rendered box stays inside. A data dump is a diagnostic, not a
    " report: a message box that carries 10.000 rows or follows a reference
    " graph until it runs out of stack helps nobody, and the roundtrip pays
    " for every character of it. Both limits are announced in the output
    " rather than applied silently.
    CONSTANTS cv_data_max_rows  TYPE i VALUE 100.
    CONSTANTS cv_data_max_depth TYPE i VALUE 5.
    " the headline is one line of a message box - what does not fit there is
    " in the details anyway
    CONSTANTS cv_data_max_text  TYPE i VALUE 200.

    "! Render any value into the HTML fragment the box details show. Depth
    "! is the recursion level, checked against cv_data_max_depth.
    CLASS-METHODS data_render
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_tab
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_struc
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_oref
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_dref
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! One named value as a list item - the shape a component of a
    "! structure and an attribute of an object both take.
    CLASS-METHODS data_render_item
      IMPORTING
        name          TYPE clike
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The one line the box shows without the details being opened.
    CLASS-METHODS data_get_headline
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! Any elementary value as its text, and never an exception.
    CLASS-METHODS data_get_string
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! The text of an exception object, empty for every other object.
    CLASS-METHODS data_get_exc_text
      IMPORTING
        val           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS html_get_list
      IMPORTING
        items         TYPE string_table
        ordered       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    "! Does this text carry HTML markup?
    CLASS-METHODS html_check
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! HTML as the plain text behind it, capped at cv_data_max_text.
    CLASS-METHODS html_get_plain
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    " barcode_gs1_*: one row per application identifier (or per three-digit
    " prefix of the four-digit measure/amount AIs)
    TYPES:
      BEGIN OF ty_s_gs1_rule,
        prefix   TYPE string,
        ai_len   TYPE i,
        " fixed length of the data field, or its maximum when var = abap_true
        len      TYPE i,
        var      TYPE abap_bool,
        numeric  TYPE abap_bool,
        title    TYPE string,
        is_date  TYPE abap_bool,
        " the fourth AI digit is the number of implied decimal places
        decimals TYPE abap_bool,
        " the data field is a GS1 key ending with a check digit
        check    TYPE abap_bool,
        " length of that key where more data follows it, else 0
        key_len  TYPE i,
        " shortest data field of an AI with var = abap_true, 0 = one character
        min      TYPE i,
      END OF ty_s_gs1_rule.
    TYPES ty_t_gs1_rule TYPE STANDARD TABLE OF ty_s_gs1_rule WITH DEFAULT KEY.

    CLASS-DATA gt_gs1_rule TYPE ty_t_gs1_rule.

    CLASS-METHODS barcode_gs1_get_rules
      RETURNING
        VALUE(result) TYPE ty_t_gs1_rule.

    " the rule of the AI val starts with, initial if there is none
    CLASS-METHODS barcode_gs1_find_rule
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_gs1_rule.

    CLASS-METHODS barcode_gs1_get_element
      IMPORTING
        rule          TYPE ty_s_gs1_rule
        ai            TYPE string
        value         TYPE string
        check_digit   TYPE abap_bool
        ref_date      TYPE d
      RETURNING
        VALUE(result) TYPE ty_s_gs1.

    " YYMMDD to a date: century by the GS1 sliding window, day 00 = last day
    CLASS-METHODS barcode_gs1_get_date
      IMPORTING
        val           TYPE string
        ref_date      TYPE d
      RETURNING
        VALUE(result) TYPE d.

    " the json_kind of one elementary type (see ty_s_flat_comp)
    CLASS-METHODS rtti_get_json_kind
      IMPORTING
        val           TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE ty_s_flat_comp-json_kind.

    " the character set c_escape_xml guards against, concatenated once per
    " roll area instead of once per attribute value. Lazily filled on first
    " use - a public class_constructor is the alternative and a known trap
    CLASS-DATA gv_xml_escape_specials TYPE string.
    CLASS-DATA gv_xml_escape_controls TYPE string.

    TYPES:
      BEGIN OF ty_s_attri_cache,
        absolute_name TYPE string,
        o_struct      TYPE REF TO cl_abap_structdescr,
        t_attri       TYPE cl_abap_structdescr=>component_table,
      END OF ty_s_attri_cache.

    CLASS-DATA mt_attri_cache TYPE HASHED TABLE OF ty_s_attri_cache WITH UNIQUE KEY absolute_name.

    " Guards uuid_get_c32 against re-entering itself through the exception it
    " raises (zabapdoc_cx_adoc_label_error reads a uuid for its full report).
    CLASS-DATA gv_uuid_failed TYPE abap_bool.

    CLASS-METHODS check_msg_container
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the public attributes of an object that carry a message part (TEXT,
    "! TYPE, MSGV1 ...), mapped over is_msg - see msg_map
    CLASS-METHODS msg_get_by_oref_attri
      IMPORTING
        io_obj        TYPE REF TO object
        is_msg        TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    "! the rows of a table. Two things are properties of the row type and
    "! decided on the first structured row: the RAP shape, and whether a row
    "! can carry a message at all (msg_check_struct) - a table whose rows
    "! cannot has no messages, and no row of it is mapped
    CLASS-METHODS msg_get_internal_tab
      IMPORTING
        it_tab        TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    "! the component of ty_s_msg a component name is mapped to (ID for ID,
    "! MSGID and ARBGB, V1 for MESSAGE_V1, MSGV1 and V1 ...) - empty for a
    "! name that is no message component. The one list of these names:
    "! msg_map sets by it, msg_check_struct asks it
    CLASS-METHODS msg_map_target
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! whether a structure of this type can carry a message: it has a
    "! component msg_map maps (by name, and of a kind that is mapped - not a
    "! table, a structure or a reference) or an ITEM that holds messages
    "! (msg_get_internal). The RAP shape is asked by check_is_rap_struct
    CLASS-METHODS msg_check_struct
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " codepage: the IANA name CL_ABAP_CONV_CODEPAGE takes; encoding: the
    " name or SAP code page number CL_ABAP_CONV_IN_CE takes. invalid is set
    " when a converter ran and rejected the bytes; no converter at all
    " raises UNSUPPORTED_CODEPAGE_API.
    CLASS-METHODS conv_get_string_by_xstring_cp
      IMPORTING
        val      TYPE xstring
        codepage TYPE string
        encoding TYPE string
      EXPORTING
        result   TYPE string
        invalid  TYPE abap_bool.

ENDCLASS.

CLASS zabapdoc_cl_adoc_label_ctx IMPLEMENTATION.

  METHOD class_constructor.

    cv_char_util_newline        = cl_abap_char_utilities=>newline.
    cv_char_util_cr_lf          = cl_abap_char_utilities=>cr_lf.
    cv_char_util_horizontal_tab = cl_abap_char_utilities=>horizontal_tab.
    cv_char_util_charsize       = cl_abap_char_utilities=>charsize.
    cv_format_e_xml_attr        = cl_abap_format=>e_xml_attr.

    cv_typedescr_typekind_table      = cl_abap_typedescr=>typekind_table.
    cv_typedescr_typekind_dref       = cl_abap_typedescr=>typekind_dref.
    cv_typedescr_typekind_oref       = cl_abap_typedescr=>typekind_oref.
    cv_typedescr_typekind_struct1    = cl_abap_typedescr=>typekind_struct1.
    cv_typedescr_typekind_struct2    = cl_abap_typedescr=>typekind_struct2.
    cv_typedescr_typekind_date       = cl_abap_typedescr=>typekind_date.
    cv_typedescr_typekind_time       = cl_abap_typedescr=>typekind_time.
    cv_typedescr_typekind_packed     = cl_abap_typedescr=>typekind_packed.
    cv_typedescr_typekind_float      = cl_abap_typedescr=>typekind_float.
    cv_typedescr_typekind_char       = cl_abap_typedescr=>typekind_char.
    cv_typedescr_typekind_num        = cl_abap_typedescr=>typekind_num.
    cv_typedescr_typekind_string     = cl_abap_typedescr=>typekind_string.
    cv_typedescr_typekind_hex        = cl_abap_typedescr=>typekind_hex.
    cv_typedescr_typekind_xstring    = cl_abap_typedescr=>typekind_xstring.
    cv_typedescr_kind_struct         = cl_abap_typedescr=>kind_struct.
    cv_typedescr_kind_elem           = cl_abap_typedescr=>kind_elem.
    cv_typedescr_kind_ref            = cl_abap_typedescr=>kind_ref.
    cv_objectdescr_public            = cl_abap_objectdescr=>public.

  ENDMETHOD.

  METHOD c_trim.
      DATA lv_before LIKE result.

    result = val.
    " spaces and tabs alternate at either end (`\t \tx`) - one pass of each
    " leaves the inner layer standing, so strip until nothing changes. No
    " fixed number of passes: ten left the eleventh layer of a padded value
    " standing. Every pass that changes something shortens the string, so
    " the loop ends
    DO.
      lv_before = result.
      result = shift_left( shift_right( result ) ).
      result = shift_right( val = result
                            sub = cv_char_util_horizontal_tab ).
      result = shift_left( val = result
                           sub = cv_char_util_horizontal_tab ).
      IF result = lv_before.
        EXIT.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD rtti_get_classname_by_ref.

    " an unbound reference has no class - answer with an empty name instead
    " of letting the RTTI call fail. Callers ask this while rendering (error
    " context, response header), where a half-built object graph is normal
    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    result = substring_after( val = cl_abap_classdescr=>get_class_name( val )
                              sub = `\CLASS=` ).

  ENDMETHOD.

  METHOD rtti_get_type_kind.

    result = cl_abap_datadescr=>get_data_type_kind( val ).

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_include.

    " the included view, not a walk of get_components( ) of its own: the
    " view is the one place that resolves an include - its suffix, the
    " include inside it - and the one rtti_get_flat_components, the
    " namespace and wide number checks and ajson read. Two resolutions of
    " the same structure are two chances to name a component differently
    DATA sdescr TYPE REF TO cl_abap_structdescr.
        DATA lx_cast TYPE REF TO cx_sy_move_cast_error.
    DATA temp1 TYPE abap_component_view_tab.
    DATA temp3 LIKE LINE OF temp1.
    DATA lr_view LIKE REF TO temp3.
      DATA temp2 TYPE abap_componentdescr.
    TRY.
        sdescr ?= type.
      CATCH cx_sy_move_cast_error INTO lx_cast.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val      = |Include type '{ type->absolute_name }' is not a structure|
            previous = lx_cast.
    ENDTRY.
    temp1 = sdescr->get_included_view( ).
    LOOP AT temp1 REFERENCE INTO lr_view.
      CLEAR temp2.
      temp2-name = lr_view->name.
      temp2-type = lr_view->type.
      INSERT temp2 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_oref.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA temp3 TYPE REF TO cl_abap_classdescr.

    " describe_by_object_ref raises the classic exception REFERENCE_IS_INITIAL
    " for an initial reference - called functionally that is a runtime error no
    " CATCH reaches
    cl_abap_objectdescr=>describe_by_object_ref( EXPORTING  p_object_ref         = val
                                                 RECEIVING p_descr_ref           = lo_descr
                                                 EXCEPTIONS reference_is_initial = 1
                                                            OTHERS               = 2 ).
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `RTTI_REFERENCE_IS_INITIAL`.
    ENDIF.
    temp3 ?= lo_descr.
    result = temp3->attributes.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_any.

    DATA lo_struct        TYPE REF TO cl_abap_structdescr.
    DATA lo_type          TYPE REF TO cl_abap_typedescr.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_absolute_name TYPE string.
            DATA temp4 TYPE REF TO cl_abap_structdescr.
            DATA temp5 TYPE REF TO cl_abap_structdescr.
            DATA temp7 TYPE REF TO cl_abap_tabledescr.
        DATA lx_cast TYPE REF TO cx_sy_move_cast_error.
    FIELD-SYMBOLS <ls_attri_cache> TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_attri_cache.
      DATA temp6 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_attri_cache.

    " describe_by_data never fails for a data object, and the reference case
    " is the one branch. The fallback chain that used to sit here - a second
    " describe_by_data_ref, then describe_by_name( val ) - could rescue no
    " input: the first only re-raised what the branch above had raised, and
    " a data object is no type name
    lo_type = cl_abap_typedescr=>describe_by_data( val ).
    IF lo_type->kind = cl_abap_typedescr=>kind_ref.
      lo_type = rtti_describe_by_data_ref( val ).
      IF lo_type IS NOT BOUND.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = `RTTI_REFERENCE_IS_INITIAL`.
      ENDIF.
    ENDIF.

    " a scalar, a table of scalars and a reference to one have no
    " components: the failing cast leaves as the exception of this catalog,
    " not as CX_SY_MOVE_CAST_ERROR
    TRY.
        CASE lo_type->kind.
          WHEN cl_abap_typedescr=>kind_struct.
            temp4 ?= lo_type.
            lo_struct = temp4.
          WHEN cl_abap_typedescr=>kind_table.
            temp7 ?= lo_type.
            temp5 ?= temp7->get_table_line_type( ).
            lo_struct = temp5.
          WHEN OTHERS.
            lo_struct ?= lo_type.
        ENDCASE.
      CATCH cx_sy_move_cast_error INTO lx_cast.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val      = `RTTI_GET_T_ATTRI_BY_ANY: val is no structure and no table of structures`
            previous = lx_cast.
    ENDTRY.

    " descriptor instances are singletons per type, so the identity check
    " guards against absolute names reused by other (local/anonymous) types
    lv_absolute_name = lo_struct->absolute_name.
    READ TABLE mt_attri_cache WITH KEY absolute_name = lv_absolute_name ASSIGNING <ls_attri_cache>.
    IF <ls_attri_cache> IS ASSIGNED AND <ls_attri_cache>-o_struct = lo_struct.
      result = <ls_attri_cache>-t_attri.
      RETURN.
    ENDIF.

    result = rtti_get_t_attri_by_include( lo_struct ).

    IF <ls_attri_cache> IS ASSIGNED.
      <ls_attri_cache>-o_struct = lo_struct.
      <ls_attri_cache>-t_attri  = result.
    ELSE.
      CLEAR temp6.
      temp6-absolute_name = lv_absolute_name.
      temp6-o_struct = lo_struct.
      temp6-t_attri = result.
      INSERT temp6 INTO TABLE mt_attri_cache.
    ENDIF.

  ENDMETHOD.

  METHOD time_get_timestampl.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD unassign_data.

    FIELD-SYMBOLS <unassign> TYPE any.

    " IS ASSIGNED, not sy-subrc: on some runtimes ASSIGN ref->* of an
    " unbound reference leaves sy-subrc untouched, so a stale value from an
    " earlier statement decided the answer - a stale 4 read as "not
    " assigned" and a stale 0 let the initial field symbol through. The
    " symbol is declared fresh in this method and assigned exactly once, so
    " no UNASSIGN is needed before the test
    ASSIGN val->* TO <unassign>.
    IF <unassign> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    result = <unassign>.

  ENDMETHOD.

  METHOD msg_get_t.

    result = msg_get_internal( val ).
    IF result IS INITIAL AND val2 IS NOT INITIAL.
      result = msg_get_internal( val2 ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_clike.

    CASE rtti_get_type_kind( val ).
      " typekind_clike/_csequence are generic kinds of formal parameters and
      " can never be returned for a concrete data object - list the concrete
      " character-like kinds (c, string, n, d, t) instead
      WHEN cl_abap_datadescr=>typekind_char OR
          cl_abap_datadescr=>typekind_string OR
          cl_abap_datadescr=>typekind_num OR
          cl_abap_datadescr=>typekind_date OR
          cl_abap_datadescr=>typekind_time.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_check_printable.
    DATA lv_type_kind TYPE string.
    DATA temp1 TYPE xsdboolean.

    IF rtti_check_clike( val ) = abap_true.
      result = abap_true.
      RETURN.
    ENDIF.

    lv_type_kind = rtti_get_type_kind( val ).
    " both byte-like kinds: an xstring renders as its hex digits exactly
    " like a fixed-length x does
    temp1 = boolc( lv_type_kind = cl_abap_datadescr=>typekind_hex
OR lv_type_kind = cl_abap_datadescr=>typekind_xstring
OR rtti_check_typekind_number( lv_type_kind ) = abap_true ).
    result = temp1.

  ENDMETHOD.

  METHOD error_get_source_position.

    " typed like the EXPORTING parameters of get_source_position (syrepid is
    " CHAR40) - they are passed by reference, so a string would not be
    " type-compatible here
    DATA lv_program TYPE c LENGTH 40.
    DATA lv_include TYPE c LENGTH 40.
    DATA lv_line    TYPE i.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    " open-abap - the transpiled JS runtime behind the node tests - implements
    " get_source_position by reading a field that only the RAISE statement
    " writes, and fails with a JS TypeError for every other exception (a
    " runtime-thrown one, or one built with NEW). That error is not an ABAP
    " exception, so the TRY below cannot intercept it and the caller would go
    " down instead of reporting the error it was diagnosing. sy-saprl is
    " `OPEN` on that runtime and a real release everywhere else.
    IF sy_get( )-saprl = `OPEN`.
      RETURN.
    ENDIF.

    TRY.
        val->get_source_position( IMPORTING program_name = lv_program
                                            include_name = lv_include
                                            source_line  = lv_line ).
      CATCH cx_root ##NO_HANDLER.
        " never let the diagnostic be the reason a caller fails
    ENDTRY.

    IF lv_program IS INITIAL AND lv_line IS INITIAL.
      RETURN.
    ENDIF.

    result = c_trim( lv_program ).
    " the include is the interesting part for a class (...CM001 = the method
    " that raised); repeating it when it equals the program adds nothing
    IF lv_include IS NOT INITIAL AND lv_include <> lv_program.
      result = |{ result } / { c_trim( lv_include ) }|.
    ENDIF.
    IF lv_line IS NOT INITIAL.
      result = |{ result } / line { lv_line }|.
    ENDIF.

  ENDMETHOD.

  METHOD error_get_attributes.

    " declared, NOT `DATA(lv_name) = CONV string( lr_attri->name )`: a CONV
    " that is the whole right-hand side of an assignment is "Redundant
    " conversion for type STRING" in SLIN - the assignment converts by
    " itself. The variable stays a string on purpose: the RTTI name is a
    " CHAR field whose trailing blanks have no business in the rendered name
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_attrdescr_tab.
    DATA temp7 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp7.
      DATA temp8 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    TRY.
        lt_attri = rtti_get_t_attri_by_oref( val ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    LOOP AT lt_attri REFERENCE INTO lr_attri      "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false
           AND is_class    = abap_false.

      CASE lr_attri->name.
          " rendered by the caller (PREVIOUS as the next chain entry,
          " KERNEL_ERRID as its own line) or without information value
        WHEN `PREVIOUS` OR `TEXTID` OR `IS_RESUMABLE` OR `KERNEL_ERRID`.
          CONTINUE.
      ENDCASE.

      lv_name = lr_attri->name.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - see unassign_data for the
      " release behaviour (#1937). INSIDE A LOOP the stale-subrc reading is
      " not just "skipped one attribute": a failed ASSIGN leaves the symbol
      " on the PREVIOUS iteration's attribute, so a stale 0 renders that
      " value under this attribute's name - a wrong value in the error dump,
      " which is the one place a reader has nothing else to go by
      UNASSIGN <comp>.
      ASSIGN val->(lv_name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF rtti_check_printable( <comp> ) = abap_false OR <comp> IS INITIAL.
        CONTINUE.
      ENDIF.

      CLEAR temp8.
      temp8-n = lv_name.
      temp8-v = c_trim( |{ <comp> }| ).
      INSERT temp8 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD ui5_get_msg_type.

    " A (abort) and X (exit) are the two SAP message types above E - a
    " BAPIRET2 or SYMSG row of either is an error, never an information.
    " Upper-cased and trimmed as msg_get_type_rank does: a lower case `e`
    " was an information
    DATA temp9 TYPE string.
    DATA temp1 TYPE string.
    temp9 = val.
    temp1 = to_upper( c_trim( temp9 ) ).
    CASE temp1.
      WHEN `E` OR `A` OR `X`.
        result = cs_ui5_msg_type-e.
      WHEN `S`.
        result = cs_ui5_msg_type-s.
      WHEN `W`.
        result = cs_ui5_msg_type-w.
      WHEN OTHERS.
        result = cs_ui5_msg_type-i.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_describe_by_data_ref.

    " see the declaration: the one place this call is written
    cl_abap_typedescr=>describe_by_data_ref( EXPORTING  p_data_ref           = val
                                             RECEIVING  p_descr_ref          = result
                                             EXCEPTIONS reference_is_initial = 1
                                                        OTHERS               = 2 ).
    IF sy-subrc <> 0.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_typekind_number.

    CASE val.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34
          OR `8`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD ui5_msg_box_format.

    DATA lt_msg TYPE zabapdoc_cl_adoc_label_ctx=>ty_t_msg.
    DATA lv_lines TYPE i.
    DATA lv_type TYPE string.
    DATA lv_rank TYPE i.
    DATA temp10 LIKE LINE OF lt_msg.
    DATA lr_type LIKE REF TO temp10.
      DATA lv_type_row TYPE string.
      DATA temp11 TYPE i.
      DATA lv_rank_row LIKE temp11.
      FIELD-SYMBOLS <temp12> LIKE LINE OF lt_msg.
      DATA temp13 LIKE sy-tabix.
    DATA lt_detail_items TYPE string_table.
    DATA temp14 LIKE LINE OF lt_msg.
    DATA lr_msg LIKE REF TO temp14.
      DATA temp15 LIKE LINE OF lt_detail_items.
    lt_msg = msg_get_t( val ).

    " a structure that carries none of the message components maps to an
    " entry with no text at all - that is not a message, it is data, and it
    " used to reach the box as a popup with a blank line in it. Dropping it
    " here is what lets `skip` mean "nothing in here is a message" and lets
    " the caller fall back to ui5_data_box_format( )
    DELETE lt_msg WHERE text IS INITIAL.

    lv_lines = lines( lt_msg ).

    IF lv_lines = 0.
      result-skip = abap_true.
      RETURN.
    ENDIF.

    " the box takes its type/title from the MOST SEVERE message, also when
    " several are collapsed into one box below: a warning followed by an
    " error is an error box (it took the first message's type until
    " 2026-10, which opened [W, E] as a warning). Error over warning over
    " success and information, which rank the same - the first of them wins
    lv_type = ``.
    lv_rank = -1.
    LOOP AT lt_msg REFERENCE INTO lr_type.
      lv_type_row = ui5_get_msg_type( lr_type->type ).
      IF lv_type_row = cs_ui5_msg_type-e.
        temp11 = 2.
      ELSEIF lv_type_row = cs_ui5_msg_type-w.
        temp11 = 1.
      ELSE.
        temp11 = 0.
      ENDIF.
      lv_rank_row = temp11.
      IF lv_rank_row > lv_rank.
        lv_rank = lv_rank_row.
        lv_type = lv_type_row.
      ENDIF.
    ENDLOOP.
    result-title = lv_type.
    result-type  = to_lower( lv_type ).

    IF lv_lines = 1.
      temp13 = sy-tabix.
      READ TABLE lt_msg INDEX 1 ASSIGNING <temp12>.
      sy-tabix = temp13.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result-text = <temp12>-text.
      RETURN.
    ENDIF.

    " several messages: a counting headline plus every text as a bullet. No
    " blank around it - the box shows the text as written, and the template
    " used to carry one on either side
    result-text = |{ lv_lines } Messages found:|.
    " the texts are data inside markup, escaped like every sibling renderer
    " escapes its values: unescaped, `Enter a value for <MATNR>` lost its
    " token to the frontend sanitizer, which drops an unknown element
    LOOP AT lt_msg REFERENCE INTO lr_msg.
      temp15 = |<li>{ c_escape_html( lr_msg->text ) }</li>|.
      INSERT temp15 INTO TABLE lt_detail_items.
    ENDLOOP.
    result-details = html_get_list( lt_detail_items ).

  ENDMETHOD.

  METHOD ui5_data_box_format.

    " a character value is its own text, whatever is in it - an empty one
    " included, which is the shape message_box_display( lv_text ) has always
    " had and is not this method's to change
    IF rtti_check_clike( val ) = abap_true.
      IF html_check( val ) = abap_true.
        " markup in the box text would be shown as the tags it is written
        " with - a message box renders its text as plain text and its
        " DETAILS as formatted text, so that is where HTML belongs. The
        " plain text behind it stays as the headline
        result-text    = html_get_plain( val ).
        result-details = val.
      ELSE.
        result-text = val.
      ENDIF.
      RETURN.
    ENDIF.

    " a number, a date, a hex value: shown the way the runtime writes it
    IF rtti_check_printable( val ) = abap_true.
      result-text = data_get_string( val ).
      RETURN.
    ENDIF.

    " complex data that is initial stays silent. A caller that hands over
    " the result table of a call it just made expects no box when the call
    " returned nothing
    IF val IS INITIAL.
      result-skip = abap_true.
      RETURN.
    ENDIF.

    result-text    = data_get_headline( val ).
    result-details = data_render( val   = val
                                  depth = 0 ).

    IF result-text IS INITIAL AND result-details IS INITIAL.
      result-skip = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD data_render.

    " the recursion stops here rather than in every branch below, and says
    " in the output that it did
    IF depth > cv_data_max_depth.
      result = `<em>...</em>`.
      RETURN.
    ENDIF.

    CASE rtti_get_type_kind( val ).
      WHEN cl_abap_datadescr=>typekind_table.
        result = data_render_tab( val   = val
                                  depth = depth ).
      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.
        result = data_render_struc( val   = val
                                    depth = depth ).
      WHEN cl_abap_datadescr=>typekind_oref.
        result = data_render_oref( val   = val
                                   depth = depth ).
      WHEN cl_abap_datadescr=>typekind_dref.
        result = data_render_dref( val   = val
                                   depth = depth ).
      WHEN OTHERS.
        result = c_escape_html( data_get_string( val ) ).
    ENDCASE.

  ENDMETHOD.

  METHOD data_render_tab.

    DATA lt_item TYPE string_table.
    DATA lv_no   TYPE i.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.
    FIELD-SYMBOLS <row> TYPE ANY.
        DATA temp16 LIKE LINE OF lt_item.
      DATA temp17 LIKE LINE OF lt_item.

    " IS ASSIGNED, not sy-subrc - the unassign_data rule: on some releases a
    " successful ASSIGN leaves sy-subrc as it was, and the caller chain
    " (box_resolve -> ui5_msg_box_format's DELETE ... WHERE with no hit ->
    " here) arrives with a stale 4, which rendered "Table with N entries"
    " over an empty body. The symbol is declared fresh and assigned once
    ASSIGN val TO <tab>.
    IF <tab> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    LOOP AT <tab> ASSIGNING <row>.
      lv_no = lv_no + 1.
      IF lv_no > cv_data_max_rows.
        temp16 = |<li><em>... { lines( <tab> ) - cv_data_max_rows } more entries</em></li>|.
        INSERT temp16
               INTO TABLE lt_item.
        EXIT.
      ENDIF.
      temp17 = |<li>{ data_render( val = <row>
depth = depth + 1 ) }</li>|.
      INSERT temp17 INTO TABLE lt_item.
    ENDLOOP.

    result = html_get_list( items   = lt_item
                            ordered = abap_true ).

  ENDMETHOD.

  METHOD data_render_struc.

    DATA lt_item TYPE string_table.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_component_tab.
    DATA temp18 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp18.

    TRY.
        lt_attri = rtti_get_t_attri_by_any( val ).
      CATCH cx_root.
        " a structure RTTI cannot describe still has a value - the caller
        " keeps the headline, the details stay empty
        RETURN.
    ENDTRY.

    LOOP AT lt_attri REFERENCE INTO lr_attri.
      lv_name = lr_attri->name.
      ASSIGN COMPONENT lv_name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      INSERT data_render_item( name  = lv_name
                               val   = <comp>
                               depth = depth ) INTO TABLE lt_item.
    ENDLOOP.

    result = html_get_list( lt_item ).

  ENDMETHOD.

  METHOD data_render_oref.

    DATA lo_obj  TYPE REF TO object.
    DATA lt_item TYPE string_table.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_attrdescr_tab.
    DATA temp19 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp19.

    TRY.
        lo_obj = val.
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lo_obj IS NOT BOUND.
      RETURN.
    ENDIF.

    " an exception carries its own text, and that text is the whole story -
    " its attributes are the placeholders that are already substituted in it
    result = data_get_exc_text( lo_obj ).
    IF result IS NOT INITIAL.
      result = c_escape_html( result ).
      RETURN.
    ENDIF.

    TRY.
        lt_attri = rtti_get_t_attri_by_oref( lo_obj ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    " the public state is what an object can show of itself; a constant is
    " the type's, not this instance's, and a class attribute is nobody's
    LOOP AT lt_attri REFERENCE INTO lr_attri      "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false
           AND is_class    = abap_false.
      lv_name = lr_attri->name.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - the loop-carried case, see
      " error_get_attributes for why the difference matters here
      UNASSIGN <comp>.
      ASSIGN lo_obj->(lv_name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      INSERT data_render_item( name  = lv_name
                               val   = <comp>
                               depth = depth ) INTO TABLE lt_item.
    ENDLOOP.

    result = html_get_list( lt_item ).

  ENDMETHOD.

  METHOD data_render_dref.

    DATA lr_data TYPE REF TO data.

    FIELD-SYMBOLS <val> TYPE any.

    TRY.
        lr_data = val.
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lr_data IS NOT BOUND.
      RETURN.
    ENDIF.

    " IS ASSIGNED, not sy-subrc - see data_render_tab and unassign_data
    ASSIGN lr_data->* TO <val>.
    IF <val> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " a reference is no level of its own for the reader, but it is one for
    " the recursion: a structure that points at itself would otherwise
    " never reach the depth limit
    result = data_render( val   = <val>
                          depth = depth + 1 ).

  ENDMETHOD.

  METHOD data_render_item.

    DATA lv_val TYPE string.
    lv_val = data_render( val   = val
                                depth = depth + 1 ).

    result = |<li><strong>{ c_escape_html( name ) }</strong>: { lv_val }</li>|.

  ENDMETHOD.

  METHOD data_get_headline.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        DATA lv_lines TYPE i.
            DATA lt_attri TYPE abap_component_tab.
        DATA lo_obj TYPE REF TO object.

    CASE rtti_get_type_kind( val ).

      WHEN cl_abap_datadescr=>typekind_table.
        " guarded like data_render_tab, and for the same caller chain: a
        " table the ASSIGN cannot take leaves the symbol unassigned, and
        " lines( ) on it is a GETWA_NOT_ASSIGNED dump - the headline of a
        " message box is no reason to end a request. No headline then; the
        " box falls back the way it does for an undescribable structure
        ASSIGN val TO <tab>.
        IF <tab> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        lv_lines = lines( <tab> ).
        IF lv_lines = 1.
          result = `Table with 1 entry`.
        ELSE.
          result = |Table with { lv_lines } entries|.
        ENDIF.

      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.
        TRY.
            lt_attri = rtti_get_t_attri_by_any( val ).
            result = |Structure with { lines( lt_attri ) } fields|.
          CATCH cx_root.
            result = `Structure`.
        ENDTRY.

      WHEN cl_abap_datadescr=>typekind_oref.
        TRY.
            lo_obj = val.
            result = |Object { rtti_get_classname_by_ref( lo_obj ) }|.
          CATCH cx_root.
            result = `Object`.
        ENDTRY.

      WHEN OTHERS.
        result = `Data`.

    ENDCASE.

  ENDMETHOD.

  METHOD data_get_string.

    " the plain assignment is what turns an elementary value into its text
    " - the same trick get_comp_str( ) uses. A value the runtime refuses to
    " convert must not be the reason a box does not appear
    TRY.
        " a number through a string template: the assignment puts the sign
        " BEHIND it - -5 came out as `5-`, a packed -12.50 as `12.50-`
        IF rtti_check_typekind_number( rtti_get_type_kind( val ) ) = abap_true.
          result = |{ val }|.
        ELSE.
          result = val.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " a number reaches a character target right-aligned in the length its
    " type needs (` 12` for an i on some runtimes), and a CHAR field brings
    " its padding along - neither is what the value says
    result = c_trim( result ).

  ENDMETHOD.

  METHOD data_get_exc_text.
        DATA temp20 TYPE REF TO cx_root.

    TRY.
        temp20 ?= val.
        result = temp20->get_text( ).
      CATCH cx_root ##NO_HANDLER.
        " not an exception, or one that cannot render itself
    ENDTRY.

  ENDMETHOD.

  METHOD html_get_list.

    IF items IS INITIAL.
      RETURN.
    ENDIF.

    IF ordered = abap_true.
      result = |<ol>{ concat_lines_of( items ) }</ol>|.
    ELSE.
      result = |<ul>{ concat_lines_of( items ) }</ul>|.
    ENDIF.

  ENDMETHOD.

  METHOD html_check.

    " a closing tag is the one shape a business text does not produce by
    " accident; the void elements are the ones that have none. Each name
    " ends at a tag boundary: a bare CS `<br` took `Amount <Gross> missing`
    " (and `<hrs>`, `<image_id>`) for markup, and the box then cut the
    " placeholder out of the text. Case ignored, so `</DIV>` and `<BR/>`
    " count as well
    DATA temp2 TYPE xsdboolean.
    temp2 = boolc( find( val = val
regex = `</[a-z]|<(br|hr|img)([\s/>]|$)`
case = abap_false ) >= 0 ).
    result = temp2 ##REGEX_POSIX.

  ENDMETHOD.

  METHOD html_get_plain.
    DATA lv_open TYPE i.

    " one pass over the text: every tag becomes a blank (so that
    " `<td>a</td><td>b</td>` does not read as `ab`), and an unclosed tag
    " takes the rest of the text with it. The loop this used to be re-sliced
    " the remainder once per tag - quadratic over a long body, in the path
    " that renders an HTML message for the box. A tag starts with a letter,
    " `/` or `!` after its `<` and holds no other `<`: a `<` of the text
    " (`1 < 2<br>3`) ran to the `>` of the next tag and took the text
    " between with it, and the cut below took everything after it
    result = val.
    result = replace( val   = result
                      regex = `<[a-zA-Z/!][^<>]*>`
                      with  = ` `
                      occ   = 0 ) ##REGEX_POSIX.
    lv_open = find( val   = result
                          regex = `<[a-zA-Z/!][^>]*$` ) ##REGEX_POSIX.
    IF lv_open >= 0.
      result = |{ substring( val = result
                             len = lv_open ) } |.
    ENDIF.

    " the entities the stripped text would otherwise show as written
    result = replace( val = result sub = `&nbsp;` with = ` ` occ = 0 ).
    result = replace( val = result sub = `&lt;` with = `<` occ = 0 ).
    result = replace( val = result sub = `&gt;` with = `>` occ = 0 ).
    result = replace( val = result sub = `&quot;` with = `"` occ = 0 ).
    result = replace( val = result sub = `&#39;` with = `'` occ = 0 ).
    " last: `&amp;quot;` is the text `&quot;`
    result = replace( val = result sub = `&amp;` with = `&` occ = 0 ).
    result = condense( result ).

    IF strlen( result ) > cv_data_max_text.
      result = |{ substring( val = result
                             len = cv_data_max_text ) }...|.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_table_standard.

    DATA lo_type TYPE REF TO cl_abap_typedescr.
        DATA temp21 TYPE REF TO cl_abap_tabledescr.
        DATA temp3 TYPE xsdboolean.
    lo_type = rtti_describe_by_data_ref( val ).
    IF lo_type IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        IF lo_type->kind <> cl_abap_typedescr=>kind_table.
          RETURN.
        ENDIF.
        temp21 ?= lo_type.
        temp3 = boolc( temp21->table_kind = cl_abap_tabledescr=>tablekind_std ).
        result = temp3.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_flat_components.

    DATA lo_type TYPE REF TO cl_abap_typedescr.
          DATA temp22 TYPE REF TO cl_abap_tabledescr.
        DATA temp23 TYPE REF TO cl_abap_structdescr.
        DATA lt_comp TYPE abap_component_view_tab.
        DATA temp24 LIKE LINE OF lt_comp.
        DATA lr_comp LIKE REF TO temp24.
          DATA temp25 TYPE ty_s_flat_comp.
          DATA ls_flat LIKE temp25.
    lo_type = rtti_describe_by_data_ref( val ).
    IF lo_type IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        IF lo_type->kind = cl_abap_typedescr=>kind_table.
          " a table of any kind: the row type is all that is asked here, and
          " a sorted or a hashed table has the same one. The answer was
          " empty for them until 2026-12, so a keyed table of thousands of
          " rows took the general road of its caller, or the caller asked
          " through a line of the table. What the answer does NOT say is
          " the table kind - a caller that types a field symbol for a
          " standard table asks rtti_check_table_standard
          temp22 ?= lo_type.
          lo_type = temp22->get_table_line_type( ).
        ENDIF.
        IF lo_type->kind <> cl_abap_typedescr=>kind_struct.
          RETURN.
        ENDIF.
        " the included view, not get_components( ): an include arrives
        " there as ONE component (as_include) that no cell can be read
        " by, and a row type with an include - an append, a reuse
        " structure, a DDIC table's .INCLUDE - is what many bound tables
        " are made of. The view lists every field under the name
        " ASSIGN COMPONENT takes, suffix applied and nested includes
        " resolved, and it is the very call ajson's convert_struc makes -
        " so the names are ajson's on every release, by construction. A
        " NESTED structure stays one component of a structure kind and
        " ends the fast path below, as before
        temp23 ?= lo_type.
        lt_comp = temp23->get_included_view( ).
        LOOP AT lt_comp REFERENCE INTO lr_comp.
          CLEAR temp25.
          temp25-name = lr_comp->name.
          ls_flat = temp25.
          IF lr_comp->type->kind <> cl_abap_typedescr=>kind_elem.
            CLEAR result.
            RETURN.
          ENDIF.
          ls_flat-json_kind = rtti_get_json_kind( lr_comp->type ).
          IF ls_flat-json_kind IS INITIAL.
            CLEAR result.
            RETURN.
          ENDIF.
          INSERT ls_flat INTO TABLE result.
        ENDLOOP.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_json_kind.
        DATA temp26 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_flat_comp-json_kind.

    " the same distinctions ajson's lcl_abap_to_json=>convert_value
    " makes, in the same order - a boolean by its type name first, so an
    " abap_bool (a CHAR 1) is not a string
    CASE val->absolute_name.
      WHEN `\TYPE-POOL=ABAP\TYPE=ABAP_BOOL` OR `\TYPE=ABAP_BOOLEAN` OR `\TYPE=XSDBOOLEAN`
          OR `\TYPE=FLAG` OR `\TYPE=XFELD`.
        result = `B`.
        RETURN.
      WHEN `\TYPE=TIMESTAMP`.
        result = `U`.
        RETURN.
      WHEN `\TYPE=TIMESTAMPL`.
        result = `L`.
        RETURN.
    ENDCASE.
    CASE val->type_kind.
      WHEN cl_abap_typedescr=>typekind_char OR cl_abap_typedescr=>typekind_num
          OR cl_abap_typedescr=>typekind_string OR cl_abap_typedescr=>typekind_hex
          OR cl_abap_typedescr=>typekind_xstring.
        result = `S`.
      WHEN cl_abap_typedescr=>typekind_date.
        result = `D`.
      WHEN cl_abap_typedescr=>typekind_time.
        result = `T`.
      WHEN cl_abap_typedescr=>typekind_int OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2 OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_packed OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34 OR `8`.
        " `8`: typekind_int8, a constant lower releases do not have
        IF rtti_check_wide_number( val ) = abap_true.
          temp26 = `P`.
        ELSE.
          temp26 = `N`.
        ENDIF.
        result = temp26.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_check_wide_number.
        DATA temp4 TYPE xsdboolean.

    CASE val->type_kind.
      WHEN cl_abap_typedescr=>typekind_packed.
        " 2n - 1 digits in n bytes: 8 bytes hold 15, 9 bytes 17. A
        " timestamp is wide by length and travels as ISO text - by name, as
        " ajson tells it apart
        temp4 = boolc( val->length > 8
AND val->absolute_name <> `\TYPE=TIMESTAMPL` ).
        result = temp4.
      WHEN cl_abap_typedescr=>typekind_decfloat16 OR cl_abap_typedescr=>typekind_decfloat34 OR `8`.
        " `8`: typekind_int8, a constant lower releases do not have
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  " ========== String Extras ==========

  METHOD c_truncate.
    DATA lv_ellipsis_len TYPE i.

    result = val.
    IF strlen( result ) <= max.
      RETURN.
    ENDIF.
    lv_ellipsis_len = strlen( ellipsis ).
    IF max > lv_ellipsis_len.
      result = substring( val = result
                          len = max - lv_ellipsis_len ) && ellipsis.
    ELSEIF max > 0.
      result = substring( val = result
                          len = max ).
    ELSE.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  " ========== Number Formatting ==========

  " ========== i18n / Text Resolution ==========

  " ========== Itab Extras ==========

  " ========== Validation Helpers ==========

  " ========== Deep Comparison ==========

  " ========== Stopwatch ==========

  " ========== Authorization Check ==========

  " ========== Enum/Domain Helpers ==========

  " ========== Deep Field Access ==========

  " ========== BAL Extensions ==========

  " ========== Transport Extensions ==========

  " ========== Lock Extensions ==========

  " ========== Number Range ==========

  " ========== Change Documents ==========

  " ========== Background Job ==========

  " ========== Email ==========

  METHOD sy_get.

    result-datum = sy-datum.
    result-uzeit = sy-uzeit.
    result-uname = sy-uname.
    result-sysid = sy-sysid.
    result-saprl = sy-saprl.

  ENDMETHOD.

  METHOD conv_get_string_by_xstring.

    DATA lv_invalid TYPE abap_bool.

    " UTF-8 through the code-page method: one implementation of the two
    " conversion APIs and their fallback, not two
    conv_get_string_by_xstring_cp( EXPORTING val      = val
                                             codepage = `UTF-8`
                                             encoding = `UTF-8`
                                   IMPORTING result   = result
                                             invalid  = lv_invalid ).
    IF lv_invalid = abap_true.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = `INVALID_UTF8 - the bytes are no valid UTF-8`.
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_xstring_by_string.

    DATA conv           TYPE REF TO object.
    DATA conv_codepage  TYPE c LENGTH 21.
    DATA conv_out_class TYPE c LENGTH 19.
    DATA lx_first       TYPE REF TO cx_root.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_out
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_OUT~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate, same as conv_get_string_by_xstring: the capture is the
        " handling, the fall-through is the point
    ENDTRY.

    " Guarded for the same reason as its counterpart above: an unguarded
    " fallback let a raw dynamic-call exception out of a utility method.
    TRY.

        conv_out_class = `CL_ABAP_CONV_OUT_CE`.
        CALL METHOD (conv_out_class)=>create
          EXPORTING
            encoding = `UTF-8`
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            data   = val
          IMPORTING
            buffer = result.

      CATCH cx_root.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_OUT_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD uuid_get_c32.
    DATA lv_uuid      TYPE c LENGTH 32.
    DATA lv_classname TYPE string.
    DATA lv_fm        TYPE string.
        DATA lx_uuid TYPE REF TO cx_root.

    TRY.

        TRY.

            lv_classname = `CL_SYSTEM_UUID`.
            CALL METHOD (lv_classname)=>if_system_uuid_static~create_uuid_c32
              RECEIVING
                uuid = lv_uuid.

          CATCH cx_root.

            lv_fm = `GUID_CREATE`.
            " error_message: a message the module sends would otherwise end
            " the request, which no CATCH reaches
            CALL FUNCTION lv_fm
              IMPORTING
                ev_guid_32    = lv_uuid
              EXCEPTIONS
                error_message = 1
                OTHERS        = 2.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
                EXPORTING
                  val = `GUID_CREATE_FAILED`.
            ENDIF.

        ENDTRY.

        result = lv_uuid.

      CATCH cx_root INTO lx_uuid.
        " both UUID mechanisms failed - raise the framework exception so the
        " consumer's single top-level catch can turn it into a handled error.
        " ASSERT would raise the uncatchable ASSERTION_FAILED and bypass that
        " catch (short dump instead of a handled error response).
        " zabapdoc_cx_adoc_label_error reads a uuid when it renders its full report,
        " so a renderer running while the raise below is on its way would
        " re-enter this method. gv_uuid_failed makes that nested call return an
        " empty UUID instead of raising again.
        IF gv_uuid_failed = abap_true.
          RETURN.
        ENDIF.
        gv_uuid_failed = abap_true.
        TRY.
            RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
              EXPORTING
                val = lx_uuid.
          CLEANUP.
            CLEAR gv_uuid_failed.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.

  METHOD msg_get_type_rank.

    DATA temp27 TYPE string.
    DATA temp1 TYPE string.
    temp27 = val.
    temp1 = to_upper( c_trim( temp27 ) ).
    CASE temp1.
      WHEN `E` OR `A` OR `X`.
        result = 4.
      WHEN `W`.
        result = 3.
      WHEN `S`.
        result = 2.
      WHEN `I`.
        result = 1.
      WHEN OTHERS.
        result = 0.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_internal.
        FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        DATA lt_attri TYPE abap_component_tab.
        DATA temp28 TYPE ty_s_msg.
        DATA ls_result LIKE temp28.
        DATA temp29 LIKE LINE OF lt_attri.
        DATA ls_attri LIKE REF TO temp29.
          FIELD-SYMBOLS <comp> TYPE any.
          DATA temp30 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_msg.

    CASE rtti_get_type_kind( val ).

      WHEN cl_abap_datadescr=>typekind_table.
        " guarded like data_render_tab and data_get_headline - handing an
        " UNASSIGNED symbol to the method below is a GETWA_NOT_ASSIGNED
        " dump. No messages then, which is what "nothing in here is a
        " message" means to the caller: it falls back to the data renderer
        ASSIGN val TO <tab>.
        IF <tab> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        result = msg_get_internal_tab( <tab> ).

      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.

        IF val IS INITIAL.
          RETURN.
        ENDIF.

        IF iv_check_rap = abap_true AND check_is_rap_struct( val ) = abap_true.
          result = msg_get_rap( val ).
          RETURN.
        ENDIF.

        lt_attri = rtti_get_t_attri_by_any( val ).

        CLEAR temp28.
        ls_result = temp28.
        LOOP AT lt_attri REFERENCE INTO ls_attri.
          ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <comp>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          " only an ITEM that can HOLD messages is the envelope's payload -
          " a table, a structure or an object (the BALI item). A plain
          " ITEM field (a position number) became the whole message and
          " dropped the structure's other fields
          IF ls_attri->name = `ITEM` AND check_msg_container( <comp> ) = abap_true.
            result = msg_get_internal( <comp> ).
            RETURN.
          ENDIF.
          ls_result = msg_map( name = ls_attri->name
                               val  = <comp>
                               msg  = ls_result ).

        ENDLOOP.
        " a T100 message is a class AND a number. A component called ID
        " alone is the key column of any business row - built into a
        " message, it gave `I:0001:` (a missing class still answers a text)
        " and the data never reached the data renderer it was meant for
        IF ls_result-text IS INITIAL AND ls_result-id IS NOT INITIAL AND ls_result-no IS NOT INITIAL.
          ls_result-id = to_upper( ls_result-id ).
          MESSAGE ID ls_result-id TYPE `I` NUMBER ls_result-no
                  WITH ls_result-v1 ls_result-v2 ls_result-v3 ls_result-v4
                  INTO ls_result-text.
        ENDIF.
        INSERT ls_result INTO TABLE result.

      WHEN cl_abap_datadescr=>typekind_oref.
        " an unbound reference carries no message - guarded like the struct
        " and table branches guard theirs. Unguarded it fell through the
        " three handlers of msg_get_by_oref into a describe on the null
        " reference, and message_box_display( unbound ) ended in a 500
        " instead of the documented silence
        IF val IS NOT INITIAL.
          result = msg_get_by_oref( val ).
        ENDIF.

      WHEN OTHERS.

        " skip an empty character value like the struct branch does -
        " otherwise msg_get_t's val2 fallback can never take over and the
        " caller renders a message box with blank text
        IF rtti_check_clike( val ) IS NOT INITIAL AND val IS NOT INITIAL.
          CLEAR temp30.
          temp30-text = val.
          INSERT temp30 INTO TABLE result.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_by_oref.
        DATA temp31 TYPE REF TO cx_root.
        DATA lx LIKE temp31.
        DATA temp32 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_msg.
    DATA obj TYPE REF TO object.
    DATA lr_tab TYPE REF TO data.
    FIELD-SYMBOLS <tab> TYPE any.
    DATA temp33 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_msg.

    " four shapes, tried in turn and each on its own level - the nested
    " TRY/CATCH pyramid this used to be carried the attribute mapping twice,
    " three CATCH blocks deep, one fix away from drifting. Every attempt
    " that fails falls through to the next; the last one cannot fail
    " quietly, it maps whatever public attributes the object has

    " 1. an exception: its text, and its public attributes over it
    TRY.
        temp31 ?= val.
        lx = temp31.
        CLEAR temp32.
        temp32-type = `E`.
        temp32-text = lx->get_text( ).
        INSERT msg_get_by_oref_attri( io_obj = lx
                                      is_msg = temp32 ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    obj = val.

    " 2. an application log (IF_BALI_LOG)
    TRY.
        CREATE DATA lr_tab TYPE (`if_bali_log=>ty_item_table`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`IF_BALI_LOG~GET_ALL_ITEMS`)
          RECEIVING
            item_table = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 3. a logger (ZIF_LOGGER)
    TRY.
        CREATE DATA lr_tab TYPE (`BAPIRETTAB`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`ZIF_LOGGER~EXPORT_TO_TABLE`)
          RECEIVING
            rt_bapiret = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 4. any object: whatever public attributes carry a message part
    CLEAR temp33.
    INSERT msg_get_by_oref_attri( io_obj = obj
                                  is_msg = temp33 ) INTO TABLE result.

  ENDMETHOD.

  METHOD msg_map.
    DATA lv_target TYPE string.

    result = msg.

    " the name first: most components of a business structure are no
    " message component, and the type of their value need not be asked
    lv_target = msg_map_target( name ).
    IF lv_target IS INITIAL.
      RETURN.
    ENDIF.

    " The value is a component of an ARBITRARY structure: msg_get_internal
    " walks whatever an app hands to message_box_display( ) and maps every
    " component BY NAME. A business structure with a component that happens
    " to be called TEXT, ID, TYPE or V1 and is a TABLE, a nested structure
    " or a reference is not a message part - and the assignments below are
    " no class-based exception for it, they are a MOVE type conflict
    " (OBJECTS_MOVE_NOT_SUPPORTED on a system, "table, no header line" in
    " the transpiled runtime). So the box that was supposed to REPORT a
    " problem was the crash: nothing between here and the app's own main( )
    " catches it, and the roundtrip ended as a 500.
    " Decided BEFORE anything is assigned, which is the same rule
    " z2ui5_cl_ui5_srv_model=>delta_apply_field follows for the same reason
    " - a runtime error cannot be caught after the fact. A skipped component
    " simply is not a message part: the entry ends up without a text,
    " ui5_msg_box_format drops it, and the caller falls back to the DATA
    " renderer, which shows the whole structure including that component
    IF rtti_check_printable( val ) = abap_false.
      RETURN.
    ENDIF.

    CASE lv_target.
      WHEN `ID`.
        result-id = val.
      WHEN `NO`.
        result-no = val.
      WHEN `TEXT`.
        result-text = val.
      WHEN `TYPE`.
        result-type = val.
      WHEN `V1`.
        result-v1 = val.
      WHEN `V2`.
        result-v2 = val.
      WHEN `V3`.
        result-v3 = val.
      WHEN `V4`.
        result-v4 = val.
      WHEN `TIMESTAMPL`.
        " the one target that is not a string: a printable but non-numeric
        " value (`2026-09-16 10:00` in a char field of that name) converts
        " into the packed timestamp with CX_SY_CONVERSION_NO_NUMBER, which
        " is catchable where the MOVE conflict above is not - caught, and
        " the entry keeps no timestamp rather than costing the whole box
        TRY.
            result-timestampl = val.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_map_target.

    CASE name.
      WHEN `ID` OR `MSGID` OR `ARBGB`.
        result = `ID`.
      WHEN `NO` OR `NUMBER` OR `MSGNO` OR `TXTNR`.
        result = `NO`.
      WHEN `MESSAGE` OR `TEXT`.
        result = `TEXT`.
      WHEN `TYPE` OR `MSGTY` OR `M_SEVERITY`.
        result = `TYPE`.
      WHEN `MESSAGE_V1` OR `MSGV1` OR `V1`.
        result = `V1`.
      WHEN `MESSAGE_V2` OR `MSGV2` OR `V2`.
        result = `V2`.
      WHEN `MESSAGE_V3` OR `MSGV3` OR `V3`.
        result = `V3`.
      WHEN `MESSAGE_V4` OR `MSGV4` OR `V4`.
        result = `V4`.
      WHEN `TIME_STMP`.
        result = `TIMESTAMPL`.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_check_struct.

    " the questions msg_get_internal and msg_map ask of every component of
    " every row, asked once of the components of one row: the name and the
    " kind of a component are the same in every row of a table
    DATA temp34 TYPE abap_component_tab.
    DATA temp8 LIKE LINE OF temp34.
    DATA lr_attri LIKE REF TO temp8.
      FIELD-SYMBOLS <comp> TYPE any.
    temp34 = rtti_get_t_attri_by_any( val ).
    LOOP AT temp34 REFERENCE INTO lr_attri.
      ASSIGN COMPONENT lr_attri->name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF lr_attri->name = `ITEM` AND check_msg_container( <comp> ) = abap_true.
        result = abap_true.
        RETURN.
      ENDIF.
      IF msg_map_target( lr_attri->name ) IS NOT INITIAL AND rtti_check_printable( <comp> ) = abap_true.
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_is_rap_struct.

    DATA lt_attri TYPE abap_component_tab.
    DATA temp35 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp35.
          DATA temp36 TYPE REF TO cl_abap_tabledescr.
          DATA lo_line TYPE REF TO cl_abap_datadescr.
          DATA temp37 TYPE REF TO cl_abap_structdescr.
          DATA lt_comps TYPE abap_component_tab.
          DATA temp38 LIKE LINE OF lt_comps.
          DATA ls_comp LIKE REF TO temp38.
    lt_attri = rtti_get_t_attri_by_any( val ).

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      CASE ls_attri->name.
        WHEN `%MSG` OR `%FAIL` OR `%OTHER`.
          result = abap_true.
          RETURN.
      ENDCASE.
    ENDLOOP.

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      " the component's descriptor is already in the attribute table - no
      " ASSIGN and no describe_by_data per component
      IF ls_attri->type->kind <> cl_abap_typedescr=>kind_table.
        CONTINUE.
      ENDIF.

      TRY.
          temp36 ?= ls_attri->type.
          lo_line = temp36->get_table_line_type( ).
          IF lo_line->kind <> cl_abap_typedescr=>kind_struct.
            CONTINUE.
          ENDIF.
          temp37 ?= lo_line.
          lt_comps = temp37->get_components( ).
          LOOP AT lt_comps REFERENCE INTO ls_comp.
            IF ls_comp->name = `%MSG` OR ls_comp->name = `%FAIL`.
              result = abap_true.
              RETURN.
            ENDIF.
          ENDLOOP.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap.

    DATA lv_kind TYPE string.
    DATA lv_is_row TYPE abap_bool.
    DATA lt_attri TYPE abap_component_tab.
    DATA temp39 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp39.
      FIELD-SYMBOLS <tab> TYPE any.
      FIELD-SYMBOLS <ftab> TYPE ANY TABLE.
      DATA temp40 TYPE REF TO cl_abap_tabledescr.
      DATA lo_line TYPE REF TO cl_abap_datadescr.
      FIELD-SYMBOLS <row> TYPE ANY.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    msg_get_rap_row( EXPORTING val         = val
                               entity_name = entity_name
                     IMPORTING messages    = result
                               is_row      = lv_is_row ).
    IF lv_is_row = abap_true.
      RETURN.
    ENDIF.

    lt_attri = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO ls_attri.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <tab>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF rtti_get_type_kind( <tab> ) <> cl_abap_datadescr=>typekind_table.
        CONTINUE.
      ENDIF.

      " guarded like data_render_tab, msg_get_internal and
      " data_get_headline - and here the symbol is LOOP-CARRIED, so an
      " ASSIGN that fails leaves it on the PREVIOUS component's table and
      " the rows below would be read out of that one
      UNASSIGN <ftab>.
      ASSIGN <tab> TO <ftab>.
      IF <ftab> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " the row kind is a property of the table TYPE - decided once per
      " table, not asked of every row (same idea as msg_get_internal_tab)
      temp40 ?= ls_attri->type.
      lo_line = temp40->get_table_line_type( ).
      LOOP AT <ftab> ASSIGNING <row>.
        IF lo_line->type_kind = cl_abap_datadescr=>typekind_oref.
          IF <row> IS NOT INITIAL.
            TRY.
                INSERT LINES OF msg_get_t( <row> ) INTO TABLE result.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
          ENDIF.
        ELSE.
          INSERT LINES OF msg_get_rap( val         = <row>
                                       entity_name = ls_attri->name ) INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_row.
    DATA lv_meta_built TYPE abap_bool.
    DATA lt_meta TYPE ty_t_name_value.
    FIELD-SYMBOLS <msg> TYPE any.
            DATA lt_one TYPE zabapdoc_cl_adoc_label_ctx=>ty_t_msg.
            FIELD-SYMBOLS <m> LIKE LINE OF lt_one.
    FIELD-SYMBOLS <fail> TYPE any.
      FIELD-SYMBOLS <cause> TYPE any.
        DATA lv_cause TYPE i.
        DATA lv_text TYPE string.
        DATA temp41 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_msg.
    CLEAR messages.
    is_row = abap_false.

    " the meta block is built LAZILY: msg_get_rap_meta walks the row's
    " components three times over (element/action/tky scans), and the
    " common row in a RAP response table carries neither a filled %MSG nor
    " a %FAIL - building the block up front threw that work away per row

    ASSIGN COMPONENT `%MSG` OF STRUCTURE val TO <msg>.
    IF sy-subrc = 0.
      is_row = abap_true.
      IF <msg> IS NOT INITIAL.
        lt_meta = msg_get_rap_meta( val ).
        lv_meta_built = abap_true.
        TRY.
            lt_one = msg_get_t( <msg> ).
            LOOP AT lt_one ASSIGNING <m>.
              <m>-t_meta = lt_meta.
            ENDLOOP.
            INSERT LINES OF lt_one INTO TABLE messages.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDIF.

    ASSIGN COMPONENT `%FAIL` OF STRUCTURE val TO <fail>.
    IF sy-subrc = 0.
      is_row = abap_true.
      ASSIGN COMPONENT `CAUSE` OF STRUCTURE <fail> TO <cause>.
      IF sy-subrc = 0.
        IF lv_meta_built = abap_false.
          lt_meta = msg_get_rap_meta( val ).
        ENDIF.
        " %FAIL-CAUSE is the enumeration IF_ABAP_BEHV=>T_FAIL_CAUSE (base
        " type i). An enumerated value does not convert to i - a plain MOVE
        " is the runtime error UC_OBJECTS_NOT_CONVERTIBLE - so it is read by
        " its name (a string template writes the name) and mapped to the
        " base value. Type kind `k` is the enumeration (literal: the
        " constant typekind_enum does not exist on 7.02).
        IF cl_abap_typedescr=>describe_by_data( <cause> )->type_kind = `k`.
          lv_cause = msg_get_rap_cause_value( |{ <cause> }| ).
        ELSE.
          lv_cause = <cause>.
        ENDIF.
        lv_text = msg_get_rap_fail_text( lv_cause ).
        IF entity_name IS NOT INITIAL.
          lv_text = |{ entity_name }: { lv_text }|.
        ENDIF.
        CLEAR temp41.
        temp41-type = `E`.
        temp41-text = lv_text.
        temp41-t_meta = lt_meta.
        INSERT temp41 INTO TABLE messages.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD get_comp_str.

    " printable first, then the assignment: the component comes out of a
    " structure this class did not declare, and a table or a nested
    " structure into a string is a MOVE type conflict, not an exception -
    " see msg_map, which learnt it the expensive way.
    " One chained AND and not the nested IFs z2ui5_cl_ui5_handler=>
    " request_context_info argues for: abaplint's if_in_if refuses the
    " nesting here (nothing sits between the two tests), and the second
    " operand is safe on a failed ASSIGN either way - ABAP evaluates a
    " logical expression left to right and stops once the result is decided
    FIELD-SYMBOLS <comp> TYPE any.
    ASSIGN COMPONENT comp OF STRUCTURE val TO <comp>.
    IF sy-subrc = 0 AND rtti_check_printable( <comp> ) = abap_true.
      result = <comp>.
    ENDIF.

  ENDMETHOD.

  METHOD scan_flag_prefix.

    DATA lv_kind TYPE string.
    DATA temp42 TYPE string.
    DATA lv_prefix LIKE temp42.
    DATA lv_off TYPE i.
      FIELD-SYMBOLS <sub> TYPE any.
    DATA lv_len TYPE i.
    DATA lt_attri TYPE abap_component_tab.
    DATA temp43 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp43.
      FIELD-SYMBOLS <flag> TYPE any.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    " a `-` in the prefix is a path, not part of a component name - no
    " component name can contain one: %ELEMENT-<field> and
    " %OP-%ACTION-<name> are components of the NESTED structures %ELEMENT
    " and %OP-%ACTION. Compared against the row's own component names, the
    " two RAP prefixes never matched, and no message ever carried its
    " element or action
    temp42 = prefix.
    lv_prefix = temp42.
    lv_off = find( val = lv_prefix
                         sub = `-` ).
    IF lv_off >= 0.
      ASSIGN COMPONENT lv_prefix(lv_off) OF STRUCTURE val TO <sub>.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      result = scan_flag_prefix( val    = <sub>
                                 prefix = substring( val = lv_prefix
                                                     off = lv_off + 1 ) ).
      RETURN.
    ENDIF.

    lv_len = strlen( lv_prefix ).
    lt_attri = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO ls_attri.
      IF strlen( ls_attri->name ) <= lv_len.
        CONTINUE.
      ENDIF.
      IF NOT ( lv_len = 0 OR ls_attri->name(lv_len) = lv_prefix ).
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <flag>.
      IF sy-subrc <> 0 OR <flag> IS INITIAL.
        CONTINUE.
      ENDIF.
      INSERT ls_attri->name+lv_len INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_element.

    DATA lt_suffix TYPE string_table.
    lt_suffix = scan_flag_prefix( val       = val
                                        prefix = `%ELEMENT-` ).
    result = concat_lines_of( table = lt_suffix
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_state_area.

    result = get_comp_str( val     = val
                           comp = `%STATE_AREA` ).

  ENDMETHOD.

  METHOD msg_get_rap_action.

    DATA lt_suffix TYPE string_table.
    DATA temp44 TYPE string.
    DATA temp45 TYPE string.
    lt_suffix = scan_flag_prefix( val       = val
                                        prefix = `%OP-%ACTION-` ).
    CLEAR temp44.
    READ TABLE lt_suffix INTO temp45 INDEX 1.
    IF sy-subrc = 0.
      temp44 = temp45.
    ENDIF.
    result = temp44.

  ENDMETHOD.

  METHOD msg_get_rap_pid.

    result = get_comp_str( val     = val
                           comp = `%PID` ).

  ENDMETHOD.

  METHOD msg_get_rap_cid.

    result = get_comp_str( val     = val
                           comp = `%CID` ).

  ENDMETHOD.

  METHOD msg_get_rap_tky.

    FIELD-SYMBOLS <tky> TYPE any.
    ASSIGN COMPONENT `%TKY` OF STRUCTURE val TO <tky>.
    IF sy-subrc <> 0 OR <tky> IS INITIAL.
      RETURN.
    ENDIF.
    result = msg_get_rap_flatten( <tky> ).

  ENDMETHOD.

  METHOD msg_get_rap_flatten.

    DATA lv_kind TYPE string.
    DATA lt_attri TYPE abap_component_tab.
    DATA lt_part TYPE string_table.
    DATA temp46 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp46.
      FIELD-SYMBOLS <comp> TYPE any.
      DATA lv_sub_kind TYPE string.
        DATA lv_sub TYPE string.
            DATA lv_str TYPE string.
            DATA temp47 LIKE LINE OF lt_part.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    lt_attri = rtti_get_t_attri_by_any( val ).

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      lv_sub_kind = rtti_get_type_kind( <comp> ).
      IF lv_sub_kind = cl_abap_datadescr=>typekind_struct1
          OR lv_sub_kind = cl_abap_datadescr=>typekind_struct2.
        lv_sub = msg_get_rap_flatten( <comp> ).
        IF lv_sub IS NOT INITIAL.
          INSERT lv_sub INTO TABLE lt_part.
        ENDIF.
      ELSEIF <comp> IS NOT INITIAL AND rtti_check_printable( <comp> ) = abap_true.
        " the printable test does what the TRY around this could not: a
        " TABLE component into the string below is a MOVE type conflict and
        " therefore a runtime error, which no CATCH takes (see msg_map). The
        " TRY stays for the conversions that ARE class-based - a character
        " value the packed/numeric target refuses
        TRY.
            lv_str = <comp>.
            temp47 = |{ ls_attri->name }={ lv_str }|.
            INSERT temp47 INTO TABLE lt_part.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDLOOP.

    result = concat_lines_of( table = lt_part
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_meta.

    DATA lv TYPE string.
      DATA temp48 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.
      DATA temp49 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.
      DATA temp50 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.
      DATA temp51 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.
      DATA temp52 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.
      DATA temp53 TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_name_value.

    lv = msg_get_rap_element( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp48.
      temp48-n = `element`.
      temp48-v = lv.
      INSERT temp48 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_state_area( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp49.
      temp49-n = `state_area`.
      temp49-v = lv.
      INSERT temp49 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_action( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp50.
      temp50-n = `action`.
      temp50-v = lv.
      INSERT temp50 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_pid( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp51.
      temp51-n = `pid`.
      temp51-v = lv.
      INSERT temp51 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_cid( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp52.
      temp52-n = `cid`.
      temp52-v = lv.
      INSERT temp52 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_tky( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp53.
      temp53-n = `tky`.
      temp53-v = lv.
      INSERT temp53 INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_rap_fail_text.
    " the base values of IF_ABAP_BEHV=>T_FAIL_CAUSE, read on an S/4HANA
    " system (2026-11-13) - HTTP-like codes, not a running number
    DATA temp54 TYPE string.
    CASE cause.
      WHEN 0.
        temp54 = `Operation failed`.
      WHEN 401.
        temp54 = `Authorization failure`.
      WHEN 404.
        temp54 = `Entity not found`.
      WHEN 409.
        temp54 = `Concurrent modification`.
      WHEN 423.
        temp54 = `Entity is locked`.
      WHEN 424.
        temp54 = `Dependent operation failed`.
      WHEN 501.
        temp54 = `Operation not implemented`.
      WHEN 4221.
        temp54 = `Operation disabled`.
      WHEN 4222.
        temp54 = `Entity is read-only`.
      WHEN OTHERS.
        temp54 = |Operation failed (cause code { cause })|.
    ENDCASE.
    result = temp54.
  ENDMETHOD.

  METHOD c_get_codepoints.

    DATA lv_x     TYPE xstring.
    DATA lv_byte  TYPE i.
    DATA lv_cp    TYPE i.
    DATA lv_more  TYPE i.
    DATA lv_off   TYPE i.
    DATA lv_high  TYPE i.
    DATA lv_lines TYPE i.

    " the UTF-8 bytes, decoded by hand: the one conversion every release
    " and the transpiler have, and no character-code API is needed
    DATA temp55 TYPE string.
    DATA lv_len TYPE i.
    temp55 = val.
    lv_x = conv_get_xstring_by_string( temp55 ).
    lv_len = xstrlen( lv_x ).

    WHILE lv_off < lv_len.

      lv_byte = lv_x+lv_off(1).
      lv_off = lv_off + 1.
      IF lv_byte < 128.
        lv_cp = lv_byte.
        lv_more = 0.
      ELSEIF lv_byte < 224.
        lv_cp = lv_byte MOD 32.
        lv_more = 1.
      ELSEIF lv_byte < 240.
        lv_cp = lv_byte MOD 16.
        lv_more = 2.
      ELSE.
        lv_cp = lv_byte MOD 8.
        lv_more = 3.
      ENDIF.

      DO lv_more TIMES.
        IF lv_off >= lv_len.
          EXIT.
        ENDIF.
        lv_byte = lv_x+lv_off(1).
        lv_off = lv_off + 1.
        lv_cp = lv_cp * 64 + ( lv_byte MOD 64 ).
      ENDDO.

      " a converter that writes a surrogate pair as two three-byte
      " sequences (CESU-8): the low half joins the high half before it
      IF lv_cp >= 56320 AND lv_cp <= 57343 AND lv_high > 0.
        lv_cp = 65536 + ( lv_high - 55296 ) * 1024 + ( lv_cp - 56320 ).
        lv_lines = lines( result ).
        DELETE result INDEX lv_lines.
      ENDIF.
      IF lv_cp >= 55296 AND lv_cp <= 56319.
        lv_high = lv_cp.
      ELSE.
        lv_high = 0.
      ENDIF.

      INSERT lv_cp INTO TABLE result.

    ENDWHILE.

  ENDMETHOD.

  METHOD c_escape_html.

    " the ampersand first: escaping it afterwards would hit the ones the
    " replacements below have just written. The common value carries none
    " of the five characters - skip the copies then
    result = val.
    IF result NA `&<>"'`.
      RETURN.
    ENDIF.
    result = replace( val = result sub = `&` with = `&amp;` occ = 0 ).
    result = replace( val = result sub = `<` with = `&lt;` occ = 0 ).
    result = replace( val = result sub = `>` with = `&gt;` occ = 0 ).
    result = replace( val = result sub = `"` with = `&quot;` occ = 0 ).
    result = replace( val = result sub = `'` with = `&#39;` occ = 0 ).

  ENDMETHOD.

  METHOD c_escape_xml.
          DATA temp56 TYPE xstring.
      DATA lv_off TYPE i.
      DATA lv_len TYPE i.

    " one CA scan up front: replace( occ = 0 ) copies the whole string on
    " every call even when nothing matches, and a value without any special
    " character is the COMMON case - that made every attribute value pay for
    " seven full copies. A value that does carry one still runs all seven
    " replaces below, unchanged
    IF gv_xml_escape_specials IS INITIAL.
      " the XML-illegal control characters as one string, so the CA scan
      " stays a single statement; built from their UTF-8 bytes. Behind them
      " the two non-characters U+FFFE and U+FFFF (EF BF BE, EF BF BF): a
      " legacy long text through a broken codepage conversion carries them,
      " and the XMLView parser refuses the whole document for one of them
      TRY.
          temp56 = `000102030405060708` && `0B0C` && `0E0F101112131415161718191A1B1C1D1E1F`
&& `EFBFBE` && `EFBFBF`.
          gv_xml_escape_controls = conv_get_string_by_xstring(
              temp56 ).
        CATCH zabapdoc_cx_adoc_label_error.
          " No codepage API here (UNSUPPORTED_CODEPAGE_API). Degrade instead of
          " failing: the set stays empty, the CA scan below then matches no
          " control character and the drop loop never runs, while `&`, `<`, `>`,
          " `"`, newline, CR and tab are escaped exactly as before. Dropping
          " those 30 exotic bytes is a repair for legacy long texts, not a
          " correctness requirement of the view - so losing it must not cost
          " the render. Before this, a missing class raised out of the utility
          " and took down every view on the first escape of the process.
          CLEAR gv_xml_escape_controls.
      ENDTRY.
      gv_xml_escape_specials = |&<>"{ cv_char_util_newline }{ cv_char_util_cr_lf(1) }{ cv_char_util_horizontal_tab }| &&
          gv_xml_escape_controls.
    ENDIF.
    result = val.
    IF result NA gv_xml_escape_specials.
      RETURN.
    ENDIF.

    result = replace( val  = result
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `"`
                      with = `&quot;`
                      occ  = 0 ).
    " whitespace as character references - a literal LF/CR/TAB in an attribute
    " value is turned into a plain space by XML attribute-value normalization,
    " so line breaks (e.g. a two-line noDataText) would silently disappear
    result = replace( val  = result
                      sub  = cv_char_util_newline
                      with = `&#xA;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_cr_lf(1)
                      with = `&#xD;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_horizontal_tab
                      with = `&#x9;`
                      occ  = 0 ).

    " what is left of the control range is illegal in XML 1.0 outright -
    " U+0000-U+0008, U+000B, U+000C, U+000E-U+001F cannot even be written
    " as character references, and UI5's XMLView parser rejects the whole
    " document over one such byte (a form feed or record separator out of a
    " legacy long text blanks the view). They carry no meaning in an
    " attribute value, so they are dropped. Only reached for a value that
    " passed the CA scan above - see gv_xml_escape_specials
    IF result CA gv_xml_escape_controls.
      " one replace per character, no regex: [[:cntrl:]] is not a class every
      " runtime this code runs on knows (the transpiled one left every byte
      " in place), and this branch is the rare one
      lv_off = 0.
      lv_len = strlen( gv_xml_escape_controls ).
      WHILE lv_off < lv_len.
        result = replace( val  = result
                          sub  = gv_xml_escape_controls+lv_off(1)
                          with = ``
                          occ  = 0 ).
        lv_off = lv_off + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD check_msg_container.

    DATA lv_kind TYPE string.
    DATA temp5 TYPE xsdboolean.
    lv_kind = rtti_get_type_kind( val ).
    temp5 = boolc( lv_kind = cl_abap_datadescr=>typekind_table
OR lv_kind = cl_abap_datadescr=>typekind_struct1
OR lv_kind = cl_abap_datadescr=>typekind_struct2
OR lv_kind = cl_abap_datadescr=>typekind_oref ).
    result = temp5.

  ENDMETHOD.

  METHOD msg_get_by_oref_attri.

    FIELD-SYMBOLS <comp> TYPE any.
    DATA lt_attri_o TYPE abap_attrdescr_tab.
    DATA temp57 LIKE LINE OF lt_attri_o.
    DATA ls_attri_o LIKE REF TO temp57.

    result = is_msg.
    lt_attri_o = rtti_get_t_attri_by_oref( io_obj ).
    " a constant is the class's, not this message's: one named TYPE or TEXT
    " replaced the severity and the text the exception itself gives
    LOOP AT lt_attri_o REFERENCE INTO ls_attri_o "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - the loop-carried case (see
      " error_get_attributes). Here a stale 0 maps the PREVIOUS attribute's
      " value onto this one's name, i.e. a message id, number or placeholder
      " taken from the wrong attribute
      UNASSIGN <comp>.
      ASSIGN io_obj->(ls_attri_o->name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      " an attribute that holds nothing says nothing: an exception class
      " with a public attribute TEXT or TYPE it does not fill (the text
      " comes from its T100 key or text id) lost the get_text( ) and the
      " severity handed in with is_msg to that empty value - a message box
      " with no text. A part nothing was handed in for stays initial either
      " way
      IF <comp> IS INITIAL.
        CONTINUE.
      ENDIF.
      result = msg_map( name = ls_attri_o->name
                        val  = <comp>
                        msg  = result ).
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_internal_tab.

    " the RAP shape is a property of the ROW TYPE: decided on the first
    " structured row and handed down, not asked of every row - the check
    " describes every table component of a row, which a business table of a
    " few thousand rows paid a few thousand times before the box even
    " decided it carries no message at all.
    " And so is "can a row carry a message": a row type without any of the
    " components msg_map looks for maps to an entry with nothing in it, row
    " by row - thousands of empty entries for a business table handed to a
    " message box, which every reader drops again before the data renderer
    " shows the first hundred rows. Such a table has no messages, and says
    " so before its first row is mapped
    DATA lv_rap LIKE abap_false.
    DATA lv_first LIKE abap_true.
    FIELD-SYMBOLS <row> TYPE ANY.
        DATA lv_row_kind TYPE string.
    lv_rap = abap_false.
    lv_first = abap_true.
    LOOP AT it_tab ASSIGNING <row>.
      IF lv_first = abap_true.
        lv_first = abap_false.
        lv_row_kind = rtti_get_type_kind( <row> ).
        IF lv_row_kind = cl_abap_datadescr=>typekind_struct1
            OR lv_row_kind = cl_abap_datadescr=>typekind_struct2.
          lv_rap = check_is_rap_struct( <row> ).
          IF lv_rap = abap_false AND msg_check_struct( <row> ) = abap_false.
            RETURN.
          ENDIF.
        ENDIF.
      ENDIF.
      IF lv_rap = abap_true AND <row> IS NOT INITIAL.
        INSERT LINES OF msg_get_rap( <row> ) INTO TABLE result.
      ELSE.
        INSERT LINES OF msg_get_internal( val          = <row>
                                          iv_check_rap = abap_false ) INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD time_get_iso_by_stamp.

    " the statements of ajson's format_timestamp, unchanged - the zone as
    " a C(6) constant, the date and the time initial before the
    " conversion, which leaves them alone for a time stamp it refuses
    CONSTANTS lc_utc TYPE c LENGTH 6 VALUE 'UTC'.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    CONVERT TIME STAMP val TIME ZONE lc_utc
      INTO DATE lv_date TIME lv_time.

    result = |{ lv_date+0(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }T{ lv_time+0(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }Z|.

  ENDMETHOD.

  METHOD time_get_iso_by_stampl.

    " the statements of ajson's format_timestampl, unchanged - see
    " time_get_iso_by_stamp; the fraction is taken from the rendered
    " number, not computed
    CONSTANTS lc_utc TYPE c LENGTH 6 VALUE 'UTC'.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.
    DATA lv_frac TYPE string.
    DATA lv_int  TYPE string.

    CONVERT TIME STAMP val TIME ZONE lc_utc
      INTO DATE lv_date TIME lv_time.

    SPLIT |{ val }| AT `.` INTO lv_int lv_frac.
    lv_frac = shift_right( val = lv_frac
                           sub = `0` ).
    lv_frac = shift_left( val = lv_frac
                          sub = ` ` ).
    IF lv_frac IS INITIAL.
      lv_frac = `0`.
    ENDIF.

    result = |{ lv_date+0(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }T{ lv_time+0(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }| &&
             |.{ lv_frac }Z|.

  ENDMETHOD.

  METHOD barcode_gs1_parse.

    DATA lv_gs TYPE string.
    DATA lv_value TYPE string.
    DATA lv_ai TYPE string.

    DATA temp58 TYPE xstring.
    DATA temp59 TYPE string.
    DATA lv_val LIKE temp59.
    DATA temp60 TYPE string.
    DATA lv_sep LIKE temp60.
    DATA temp61 TYPE d.
    DATA lv_ref_date LIKE temp61.
      TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp1.
      DATA lv_part LIKE LINE OF lt_part.
        DATA lv_close TYPE i.
        DATA ls_rule TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_gs1_rule.
    DATA lv_len TYPE i.
    DATA lv_pos TYPE i.
      DATA lv_rest TYPE string.
      DATA lv_data TYPE string.
        DATA lv_end TYPE i.
    temp58 = `1D`.
    lv_gs = conv_get_string_by_xstring( temp58 ).
    temp59 = val.
    lv_val = temp59.
    temp60 = separator.
    lv_sep = temp60.
    IF lv_sep IS NOT INITIAL.
      lv_val = replace( val  = lv_val
                        sub  = lv_sep
                        with = lv_gs
                        occ  = 0 ).
    ENDIF.
    " scanners in keyboard mode end the scan with CR/LF
    lv_val = replace( val  = lv_val
                      sub  = cv_char_util_cr_lf
                      with = ``
                      occ  = 0 ).
    lv_val = replace( val  = lv_val
                      sub  = cv_char_util_newline
                      with = ``
                      occ  = 0 ).
    lv_val = c_trim( lv_val ).

    " symbology identifier: ]C1 GS1-128, ]e0 DataBar, ]d2 DataMatrix, ]Q3 QR
    IF strlen( lv_val ) >= 3 AND lv_val(1) = `]`.
      lv_val = substring( val = lv_val
                          off = 3 ).
    ENDIF.

    IF ref_date IS INITIAL.
      temp61 = sy-datum.
    ELSE.
      temp61 = ref_date.
    ENDIF.
    lv_ref_date = temp61.

    IF strlen( lv_val ) > 0 AND lv_val(1) = `(`.

      " human-readable form (AI)value(AI)value
      SPLIT lv_val AT `(` INTO TABLE lt_part.
      LOOP AT lt_part INTO lv_part.
        IF lv_part IS INITIAL.
          CONTINUE.
        ENDIF.
        lv_close = find( val = lv_part
                               sub = `)` ).
        IF lv_close <= 0.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |GS1: missing closing bracket after ({ lv_part }|.
        ENDIF.
        lv_ai = lv_part(lv_close).
        lv_value = substring( val = lv_part
                              off = lv_close + 1 ).
        lv_value = replace( val  = lv_value
                            sub  = lv_gs
                            with = ``
                            occ  = 0 ).
        ls_rule = barcode_gs1_find_rule( lv_ai ).
        IF ls_rule IS INITIAL OR ls_rule-ai_len <> strlen( lv_ai ) OR lv_ai CN `0123456789`.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |GS1: unknown application identifier ({ lv_ai })|.
        ENDIF.
        IF ls_rule-var = abap_false AND strlen( lv_value ) <> ls_rule-len.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |GS1: AI ({ lv_ai }) needs exactly { ls_rule-len } characters|.
        ENDIF.
        INSERT barcode_gs1_get_element( rule        = ls_rule
                                        ai          = lv_ai
                                        value       = lv_value
                                        check_digit = check_digit
                                        ref_date    = lv_ref_date ) INTO TABLE result.
      ENDLOOP.
      RETURN.

    ENDIF.

    lv_len = strlen( lv_val ).
    lv_pos = 0.
    WHILE lv_pos < lv_len.

      " a separator at the start (FNC1 sent as GS) or after a fixed-length
      " field is allowed and carries no data
      IF substring( val = lv_val
                    off = lv_pos
                    len = 1 ) = lv_gs.
        lv_pos = lv_pos + 1.
        CONTINUE.
      ENDIF.

      lv_rest = substring( val = lv_val
                                 off = lv_pos ).
      ls_rule = barcode_gs1_find_rule( lv_rest ).
      IF ls_rule IS INITIAL OR strlen( lv_rest ) < ls_rule-ai_len.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |GS1: unknown application identifier at position { lv_pos + 1 }: { c_truncate( val = lv_rest
                                                                                              max = 8 ) }|.
      ENDIF.
      lv_ai = lv_rest(ls_rule-ai_len).
      IF lv_ai CN `0123456789`.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |GS1: unknown application identifier ({ lv_ai })|.
      ENDIF.
      lv_data = substring( val = lv_rest
                                 off = ls_rule-ai_len ).

      IF ls_rule-var = abap_false.
        IF strlen( lv_data ) < ls_rule-len.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
            EXPORTING
              val = |GS1: AI ({ lv_ai }) needs { ls_rule-len } characters, only { strlen( lv_data ) } left|.
        ENDIF.
        lv_value = lv_data(ls_rule-len).
      ELSE.
        lv_end = find( val = lv_data
                             sub = lv_gs ).
        IF lv_end < 0.
          lv_value = lv_data.
        ELSE.
          lv_value = lv_data(lv_end).
        ENDIF.
      ENDIF.

      INSERT barcode_gs1_get_element( rule        = ls_rule
                                      ai          = lv_ai
                                      value       = lv_value
                                      check_digit = check_digit
                                      ref_date    = lv_ref_date ) INTO TABLE result.
      lv_pos = lv_pos + ls_rule-ai_len + strlen( lv_value ).

    ENDWHILE.

  ENDMETHOD.

  METHOD barcode_gs1_get_element.

    DATA lv_len TYPE i.
    DATA lv_key LIKE value.
    lv_len = strlen( value ).
    IF lv_len = 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: AI ({ ai }) has no value|.
    ENDIF.
    IF lv_len > rule-len.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: AI ({ ai }) allows at most { rule-len } characters, got { lv_len }|.
    ENDIF.
    IF lv_len < rule-min.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: AI ({ ai }) needs at least { rule-min } characters, got { lv_len }|.
    ENDIF.
    IF rule-numeric = abap_true AND value CN `0123456789`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: AI ({ ai }) allows digits only: { value }|.
    ENDIF.
    lv_key = value.
    IF rule-key_len > 0.
      lv_key = value(rule-key_len).
    ENDIF.
    IF rule-check = abap_true AND check_digit = abap_true AND check_is_gs1_check_digit( lv_key ) = abap_false.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: wrong check digit in AI ({ ai }): { value }|.
    ENDIF.

    result-ai    = ai.
    result-title = rule-title.
    result-value = value.
    IF rule-decimals = abap_true.
      result-decimals = substring( val = ai
                                   off = 3
                                   len = 1 ).
    ENDIF.
    IF rule-is_date = abap_true.
      result-date = barcode_gs1_get_date( val      = value
                                          ref_date = ref_date ).
    ENDIF.

  ENDMETHOD.

  METHOD barcode_gs1_get_date.

    DATA lv_next TYPE d.

    DATA temp62 TYPE i.
    DATA lv_yy LIKE temp62.
    DATA temp63 TYPE i.
    DATA lv_mm LIKE temp63.
    DATA temp64 TYPE i.
    DATA lv_dd LIKE temp64.
    DATA temp65 TYPE i.
    DATA lv_ref_year LIKE temp65.
    DATA lv_century TYPE i.
    DATA lv_diff TYPE i.
    DATA lv_year TYPE i.
    DATA temp66 TYPE d.
    DATA lv_last LIKE temp66.
    DATA temp67 TYPE i.
    DATA lv_last_day LIKE temp67.
    temp62 = val(2).
    lv_yy = temp62.
    temp63 = val+2(2).
    lv_mm = temp63.
    temp64 = val+4(2).
    lv_dd = temp64.

    " GS1 General Specifications 7.12: a year more than 50 years ahead is in
    " the past century, one more than 49 years back in the next century
    temp65 = ref_date(4).
    lv_ref_year = temp65.
    lv_century = lv_ref_year - lv_ref_year MOD 100.
    lv_diff = lv_yy - lv_ref_year MOD 100.
    IF lv_diff >= 51.
      lv_century = lv_century - 100.
    ELSEIF lv_diff <= -50.
      lv_century = lv_century + 100.
    ENDIF.
    lv_year = lv_century + lv_yy.

    IF lv_mm < 1 OR lv_mm > 12.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: invalid date { val }|.
    ENDIF.

    " last day of the month = first day of the next month - 1
    IF lv_mm = 12.
      lv_next = |{ lv_year + 1 WIDTH = 4 ALIGN = RIGHT PAD = `0` }0101|.
    ELSE.
      lv_next = |{ lv_year WIDTH = 4 ALIGN = RIGHT PAD = `0` }{ lv_mm + 1 WIDTH = 2 ALIGN = RIGHT PAD = `0` }01|.
    ENDIF.
    temp66 = lv_next - 1.
    lv_last = temp66.
    temp67 = lv_last+6(2).
    lv_last_day = temp67.

    IF lv_dd = 0.
      result = lv_last.
    ELSEIF lv_dd > lv_last_day.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: invalid date { val }|.
    ELSE.
      result = |{ lv_year WIDTH = 4 ALIGN = RIGHT PAD = `0` }{ val+2(4) }|.
    ENDIF.

  ENDMETHOD.

  METHOD barcode_gs1_build.

    DATA lv_need_sep TYPE abap_bool.

    DATA temp68 TYPE string.
    DATA lv_sep LIKE temp68.
      DATA temp69 TYPE xstring.
    DATA ls_gs1 LIKE LINE OF t_gs1.
      DATA ls_rule TYPE zabapdoc_cl_adoc_label_ctx=>ty_s_gs1_rule.
      DATA temp70 TYPE i.
      DATA lv_key_len LIKE temp70.
      DATA temp6 TYPE xsdboolean.
    temp68 = separator.
    lv_sep = temp68.
    IF lv_sep IS INITIAL.
      temp69 = `1D`.
      lv_sep = conv_get_string_by_xstring( temp69 ).
    ENDIF.

    LOOP AT t_gs1 INTO ls_gs1.
      ls_rule = barcode_gs1_find_rule( ls_gs1-ai ).
      " a GDTI, GCN or GRAI may end with its key; behind the key of an ITIP
      " more has to follow, so one digit too few says nothing there
      IF ls_rule-key_len = 0.
        temp70 = ls_rule-len.
      ELSEIF ls_rule-var = abap_true.
        temp70 = ls_rule-key_len.
      ELSE.
        CLEAR temp70.
      ENDIF.
      lv_key_len = temp70.
      IF check_digit = abap_true AND ls_rule-check = abap_true AND ls_rule-ai_len = strlen( ls_gs1-ai )
          AND strlen( ls_gs1-value ) = lv_key_len - 1 AND ls_gs1-value CO `0123456789`.
        ls_gs1-value = ls_gs1-value && barcode_gs1_calc_check_digit( ls_gs1-value ).
      ENDIF.
      IF human_readable = abap_true.
        result = |{ result }({ ls_gs1-ai }){ ls_gs1-value }|.
        CONTINUE.
      ENDIF.
      IF ls_rule IS INITIAL OR ls_rule-ai_len <> strlen( ls_gs1-ai ).
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val = |GS1: unknown application identifier ({ ls_gs1-ai })|.
      ENDIF.
      IF lv_need_sep = abap_true.
        result = result && lv_sep.
      ENDIF.
      result = result && ls_gs1-ai && ls_gs1-value.
      " GS1 General Specifications 7.8.5: only the AIs that start with these
      " two digits go without a separator. A reader does not know the length
      " of any other, `(422)` with its three digits included
      temp6 = boolc( NOT ( ls_gs1-ai(2) BETWEEN `00` AND `04` OR ls_gs1-ai(2) BETWEEN `11` AND `20`
OR ls_gs1-ai(2) BETWEEN `31` AND `36` OR ls_gs1-ai(2) = `41` ) ).
      lv_need_sep = temp6.
    ENDLOOP.

  ENDMETHOD.

  METHOD barcode_gs1_calc_check_digit.

    DATA lv_sum TYPE i.

    DATA temp71 TYPE string.
    DATA lv_val TYPE string.
    DATA lv_weight TYPE i.
    DATA lv_pos TYPE i.
      DATA temp72 TYPE i.
    temp71 = val.
    lv_val = c_trim( temp71 ).
    IF lv_val IS INITIAL OR lv_val CN `0123456789`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
        EXPORTING
          val = |GS1: check digit needs digits only: { lv_val }|.
    ENDIF.

    " weights 3, 1, 3, 1, ... starting with the rightmost digit
    lv_weight = 3.
    lv_pos = strlen( lv_val ) - 1.
    WHILE lv_pos >= 0.
      temp72 = substring( val = lv_val
off = lv_pos
len = 1 ).
      lv_sum = lv_sum + temp72 * lv_weight.
      lv_weight = 4 - lv_weight.
      lv_pos = lv_pos - 1.
    ENDWHILE.

    result = |{ ( 10 - lv_sum MOD 10 ) MOD 10 }|.

  ENDMETHOD.

  METHOD check_is_gs1_check_digit.

    DATA temp73 TYPE string.
    DATA lv_val TYPE string.
    DATA lv_len TYPE i.
    DATA lv_body TYPE string.
    DATA lv_digit TYPE string.
    DATA temp7 TYPE xsdboolean.
    temp73 = val.
    lv_val = c_trim( temp73 ).
    lv_len = strlen( lv_val ).
    IF lv_len < 2 OR lv_val CN `0123456789`.
      result = abap_false.
      RETURN.
    ENDIF.

    lv_body = substring( val = lv_val
                               len = lv_len - 1 ).
    lv_digit = substring( val = lv_val
                                off = lv_len - 1 ).
    temp7 = boolc( barcode_gs1_calc_check_digit( lv_body ) = lv_digit ).
    result = temp7.

  ENDMETHOD.

  METHOD barcode_gs1_find_rule.
    DATA lv_len TYPE i.
        DATA lv_prefix TYPE string.

    IF gt_gs1_rule IS INITIAL.
      gt_gs1_rule = barcode_gs1_get_rules( ).
    ENDIF.

    " the longest prefix first: 4-digit AIs (7003), then the 3-digit ones and
    " the 3-digit prefixes of the measure AIs (310n), then the 2-digit AIs
    lv_len = 4.
    WHILE lv_len >= 2.
      IF strlen( val ) >= lv_len.
        lv_prefix = substring( val = val
                                     len = lv_len ).
        LOOP AT gt_gs1_rule INTO result WHERE prefix = lv_prefix.
          RETURN.
        ENDLOOP.
      ENDIF.
      lv_len = lv_len - 1.
    ENDWHILE.
    CLEAR result.

  ENDMETHOD.

  METHOD barcode_gs1_get_rules.

    " GS1 General Specifications, section 3 (application identifiers):
    " len = fixed length, or the maximum length with var = abap_true
    DATA temp74 TYPE zabapdoc_cl_adoc_label_ctx=>ty_t_gs1_rule.
    DATA temp75 LIKE LINE OF temp74.
    CLEAR temp74.
    CLEAR temp75.
    temp75-prefix = `00`.
    temp75-ai_len = 2.
    temp75-len = 18.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `SSCC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `01`.
    temp75-ai_len = 2.
    temp75-len = 14.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `GTIN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `02`.
    temp75-ai_len = 2.
    temp75-len = 14.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `CONTENT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `03`.
    temp75-ai_len = 2.
    temp75-len = 14.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `MTO GTIN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `10`.
    temp75-ai_len = 2.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `BATCH/LOT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `11`.
    temp75-ai_len = 2.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `PROD DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `12`.
    temp75-ai_len = 2.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `DUE DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `13`.
    temp75-ai_len = 2.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `PACK DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `15`.
    temp75-ai_len = 2.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `BEST BEFORE or BEST BY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `16`.
    temp75-ai_len = 2.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `SELL BY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `17`.
    temp75-ai_len = 2.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `USE BY or EXPIRY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `20`.
    temp75-ai_len = 2.
    temp75-len = 2.
    temp75-numeric = abap_true.
    temp75-title = `VARIANT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `21`.
    temp75-ai_len = 2.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `SERIAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `22`.
    temp75-ai_len = 2.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `CPV`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `235`.
    temp75-ai_len = 3.
    temp75-len = 28.
    temp75-var = abap_true.
    temp75-title = `TPX`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `240`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `ADDITIONAL ID`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `241`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `CUST. PART No.`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `242`.
    temp75-ai_len = 3.
    temp75-len = 6.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-title = `MTO VARIANT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `243`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `PCN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `250`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `SECONDARY SERIAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `251`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `REF. TO SOURCE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `253`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-check = abap_true.
    temp75-key_len = 13.
    temp75-min = 13.
    temp75-title = `GDTI`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `254`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `GLN EXTENSION COMPONENT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `255`.
    temp75-ai_len = 3.
    temp75-len = 25.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-key_len = 13.
    temp75-min = 13.
    temp75-title = `GCN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `30`.
    temp75-ai_len = 2.
    temp75-len = 8.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-title = `VAR. COUNT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `310`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET WEIGHT (kg)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `311`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (m)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `312`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (m)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `313`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (m)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `314`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (m2)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `315`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET VOLUME (l)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `316`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET VOLUME (m3)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `320`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET WEIGHT (lb)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `321`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (in)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `322`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (ft)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `323`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (yd)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `324`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (in)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `325`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (ft)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `326`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (yd)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `327`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (in)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `328`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (ft)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `329`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (yd)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `330`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `GROSS WEIGHT (kg)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `331`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (m), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `332`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (m), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `333`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (m), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `334`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (m2), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `335`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (l), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `336`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (m3), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `337`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `KG PER m2`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `340`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `GROSS WEIGHT (lb)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `341`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (in), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `342`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (ft), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `343`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `LENGTH (yd), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `344`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (in), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `345`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (ft), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `346`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `WIDTH (yd), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `347`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (in), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `348`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (ft), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `349`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `HEIGHT (yd), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `350`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (in2)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `351`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (ft2)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `352`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (yd2)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `353`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (in2), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `354`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (ft2), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `355`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AREA (yd2), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `356`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET WEIGHT (t oz)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `357`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET VOLUME (oz)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `360`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET VOLUME (qt)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `361`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `NET VOLUME (g)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `362`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (qt), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `363`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (g), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `364`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (in3)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `365`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (ft3)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `366`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (yd3)`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `367`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (in3), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `368`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (ft3), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `369`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `VOLUME (yd3), log`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `37`.
    temp75-ai_len = 2.
    temp75-len = 8.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-title = `COUNT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `390`.
    temp75-ai_len = 4.
    temp75-len = 15.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `AMOUNT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `391`.
    temp75-ai_len = 4.
    temp75-len = 18.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-min = 4.
    temp75-title = `AMOUNT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `392`.
    temp75-ai_len = 4.
    temp75-len = 15.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `PRICE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `393`.
    temp75-ai_len = 4.
    temp75-len = 18.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-min = 4.
    temp75-title = `PRICE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `394`.
    temp75-ai_len = 4.
    temp75-len = 4.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `PRCNT OFF`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `395`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-decimals = abap_true.
    temp75-title = `PRICE/UoM`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `400`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `ORDER NUMBER`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `401`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `GINC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `402`.
    temp75-ai_len = 3.
    temp75-len = 17.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `GSIN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `403`.
    temp75-ai_len = 3.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `ROUTE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `410`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `SHIP TO LOC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `411`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `BILL TO`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `412`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `PURCHASE FROM`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `413`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `SHIP FOR LOC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `414`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `LOC No.`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `415`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `PAY TO`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `416`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `PROD/SERV LOC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `417`.
    temp75-ai_len = 3.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `PARTY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `420`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `SHIP TO POST`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `421`.
    temp75-ai_len = 3.
    temp75-len = 12.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `SHIP TO POST`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `422`.
    temp75-ai_len = 3.
    temp75-len = 3.
    temp75-numeric = abap_true.
    temp75-title = `ORIGIN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `423`.
    temp75-ai_len = 3.
    temp75-len = 15.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-min = 3.
    temp75-title = `COUNTRY - INITIAL PROCESS.`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `424`.
    temp75-ai_len = 3.
    temp75-len = 3.
    temp75-numeric = abap_true.
    temp75-title = `COUNTRY - PROCESS.`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `425`.
    temp75-ai_len = 3.
    temp75-len = 15.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-min = 3.
    temp75-title = `COUNTRY - DISASSEMBLY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `426`.
    temp75-ai_len = 3.
    temp75-len = 3.
    temp75-numeric = abap_true.
    temp75-title = `COUNTRY - FULL PROCESS`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `427`.
    temp75-ai_len = 3.
    temp75-len = 3.
    temp75-var = abap_true.
    temp75-title = `ORIGIN SUBDIVISION`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4300`.
    temp75-ai_len = 4.
    temp75-len = 35.
    temp75-var = abap_true.
    temp75-title = `SHIP TO COMP`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4301`.
    temp75-ai_len = 4.
    temp75-len = 35.
    temp75-var = abap_true.
    temp75-title = `SHIP TO NAME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4302`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `SHIP TO ADD1`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4303`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `SHIP TO ADD2`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4304`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `SHIP TO SUB`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4305`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `SHIP TO LOC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4306`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `SHIP TO REG`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4307`.
    temp75-ai_len = 4.
    temp75-len = 2.
    temp75-title = `SHIP TO COUNTRY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4308`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `SHIP TO PHONE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4309`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-numeric = abap_true.
    temp75-title = `SHIP TO GEO`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4310`.
    temp75-ai_len = 4.
    temp75-len = 35.
    temp75-var = abap_true.
    temp75-title = `RTN TO COMP`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4311`.
    temp75-ai_len = 4.
    temp75-len = 35.
    temp75-var = abap_true.
    temp75-title = `RTN TO NAME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4312`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `RTN TO ADD1`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4313`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `RTN TO ADD2`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4314`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `RTN TO SUB`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4315`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `RTN TO LOC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4316`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `RTN TO REG`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4317`.
    temp75-ai_len = 4.
    temp75-len = 2.
    temp75-title = `RTN TO COUNTRY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4318`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `RTN TO POST`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4319`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `RTN TO PHONE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4320`.
    temp75-ai_len = 4.
    temp75-len = 35.
    temp75-var = abap_true.
    temp75-title = `SRV DESCRIPTION`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4321`.
    temp75-ai_len = 4.
    temp75-len = 1.
    temp75-numeric = abap_true.
    temp75-title = `DANGEROUS GOODS`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4322`.
    temp75-ai_len = 4.
    temp75-len = 1.
    temp75-numeric = abap_true.
    temp75-title = `AUTH LEAVE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4323`.
    temp75-ai_len = 4.
    temp75-len = 1.
    temp75-numeric = abap_true.
    temp75-title = `SIG REQUIRED`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4324`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-numeric = abap_true.
    temp75-title = `NBEF DEL DT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4325`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-numeric = abap_true.
    temp75-title = `NAFT DEL DT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4326`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `REL DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4330`.
    temp75-ai_len = 4.
    temp75-len = 7.
    temp75-var = abap_true.
    temp75-min = 6.
    temp75-title = `MAX TEMP F`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4331`.
    temp75-ai_len = 4.
    temp75-len = 7.
    temp75-var = abap_true.
    temp75-min = 6.
    temp75-title = `MAX TEMP C`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4332`.
    temp75-ai_len = 4.
    temp75-len = 7.
    temp75-var = abap_true.
    temp75-min = 6.
    temp75-title = `MIN TEMP F`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `4333`.
    temp75-ai_len = 4.
    temp75-len = 7.
    temp75-var = abap_true.
    temp75-min = 6.
    temp75-title = `MIN TEMP C`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7001`.
    temp75-ai_len = 4.
    temp75-len = 13.
    temp75-numeric = abap_true.
    temp75-title = `NSN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7002`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `MEAT CUT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7003`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-numeric = abap_true.
    temp75-title = `EXPIRY TIME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7004`.
    temp75-ai_len = 4.
    temp75-len = 4.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-title = `ACTIVE POTENCY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7005`.
    temp75-ai_len = 4.
    temp75-len = 12.
    temp75-var = abap_true.
    temp75-title = `CATCH AREA`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7006`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-is_date = abap_true.
    temp75-title = `FIRST FREEZE DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7007`.
    temp75-ai_len = 4.
    temp75-len = 12.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-min = 6.
    temp75-title = `HARVEST DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7008`.
    temp75-ai_len = 4.
    temp75-len = 3.
    temp75-var = abap_true.
    temp75-title = `AQUATIC SPECIES`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7009`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-var = abap_true.
    temp75-title = `FISHING GEAR TYPE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7010`.
    temp75-ai_len = 4.
    temp75-len = 2.
    temp75-var = abap_true.
    temp75-title = `PROD METHOD`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7011`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-min = 6.
    temp75-title = `TEST BY DATE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7020`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `REFURB LOT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7021`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `FUNC STAT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7022`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `REV STAT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7023`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `GIAI - ASSEMBLY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7030`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 0`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7031`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 1`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7032`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 2`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7033`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 3`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7034`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 4`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7035`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 5`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7036`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 6`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7037`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 7`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7038`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 8`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7039`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 4.
    temp75-title = `PROCESSOR # 9`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7040`.
    temp75-ai_len = 4.
    temp75-len = 4.
    temp75-title = `UIC+EXT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7041`.
    temp75-ai_len = 4.
    temp75-len = 4.
    temp75-var = abap_true.
    temp75-title = `UFRGT UNIT TYPE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `710`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN PZN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `711`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN CIP`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `712`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN CN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `713`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN DRN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `714`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN AIM`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `715`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN NDC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `716`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN AIC`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `717`.
    temp75-ai_len = 3.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `NHRN SRN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7230`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 0`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7231`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 1`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7232`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 2`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7233`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 3`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7234`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 4`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7235`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 5`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7236`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 6`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7237`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 7`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7238`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 8`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7239`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-min = 3.
    temp75-title = `CERT # 9`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7240`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `PROTOCOL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7241`.
    temp75-ai_len = 4.
    temp75-len = 2.
    temp75-numeric = abap_true.
    temp75-title = `AIDC MEDIA TYPE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7242`.
    temp75-ai_len = 4.
    temp75-len = 25.
    temp75-var = abap_true.
    temp75-title = `VCN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7250`.
    temp75-ai_len = 4.
    temp75-len = 8.
    temp75-numeric = abap_true.
    temp75-title = `DOB`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7251`.
    temp75-ai_len = 4.
    temp75-len = 12.
    temp75-numeric = abap_true.
    temp75-title = `DOB TIME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7252`.
    temp75-ai_len = 4.
    temp75-len = 1.
    temp75-numeric = abap_true.
    temp75-title = `BIO SEX`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7253`.
    temp75-ai_len = 4.
    temp75-len = 40.
    temp75-var = abap_true.
    temp75-title = `FAMILY NAME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7254`.
    temp75-ai_len = 4.
    temp75-len = 40.
    temp75-var = abap_true.
    temp75-title = `GIVEN NAME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7255`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-var = abap_true.
    temp75-title = `SUFFIX`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7256`.
    temp75-ai_len = 4.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `FULL NAME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7257`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `PERSON ADDR`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7258`.
    temp75-ai_len = 4.
    temp75-len = 3.
    temp75-title = `BIRTH SEQUENCE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `7259`.
    temp75-ai_len = 4.
    temp75-len = 40.
    temp75-var = abap_true.
    temp75-title = `BABY`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8001`.
    temp75-ai_len = 4.
    temp75-len = 14.
    temp75-numeric = abap_true.
    temp75-title = `DIMENSIONS`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8002`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `CMT No.`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8003`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-check = abap_true.
    temp75-key_len = 14.
    temp75-min = 14.
    temp75-title = `GRAI`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8004`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `GIAI`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8005`.
    temp75-ai_len = 4.
    temp75-len = 6.
    temp75-numeric = abap_true.
    temp75-title = `PRICE PER UNIT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8006`.
    temp75-ai_len = 4.
    temp75-len = 18.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-key_len = 14.
    temp75-title = `ITIP`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8007`.
    temp75-ai_len = 4.
    temp75-len = 34.
    temp75-var = abap_true.
    temp75-title = `IBAN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8008`.
    temp75-ai_len = 4.
    temp75-len = 12.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-min = 8.
    temp75-title = `PROD TIME`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8009`.
    temp75-ai_len = 4.
    temp75-len = 50.
    temp75-var = abap_true.
    temp75-title = `OPTSEN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8010`.
    temp75-ai_len = 4.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `CPID`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8011`.
    temp75-ai_len = 4.
    temp75-len = 12.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-title = `CPID SERIAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8012`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-title = `VERSION`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8013`.
    temp75-ai_len = 4.
    temp75-len = 25.
    temp75-var = abap_true.
    temp75-title = `GMN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8014`.
    temp75-ai_len = 4.
    temp75-len = 25.
    temp75-var = abap_true.
    temp75-title = `MUDI`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8017`.
    temp75-ai_len = 4.
    temp75-len = 18.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `GSRN - PROVIDER`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8018`.
    temp75-ai_len = 4.
    temp75-len = 18.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-title = `GSRN - RECIPIENT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8019`.
    temp75-ai_len = 4.
    temp75-len = 10.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-title = `SRIN`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8020`.
    temp75-ai_len = 4.
    temp75-len = 25.
    temp75-var = abap_true.
    temp75-title = `REF No.`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8026`.
    temp75-ai_len = 4.
    temp75-len = 18.
    temp75-numeric = abap_true.
    temp75-check = abap_true.
    temp75-key_len = 14.
    temp75-title = `ITIP CONTENT`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8030`.
    temp75-ai_len = 4.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `DIGSIG`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8040`.
    temp75-ai_len = 4.
    temp75-len = 15.
    temp75-numeric = abap_true.
    temp75-title = `IMEI`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8041`.
    temp75-ai_len = 4.
    temp75-len = 15.
    temp75-numeric = abap_true.
    temp75-title = `IMEI2`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8042`.
    temp75-ai_len = 4.
    temp75-len = 32.
    temp75-numeric = abap_true.
    temp75-title = `ESIM`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8043`.
    temp75-ai_len = 4.
    temp75-len = 20.
    temp75-var = abap_true.
    temp75-numeric = abap_true.
    temp75-min = 18.
    temp75-title = `PSIM`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8110`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `COUPON CODE`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8111`.
    temp75-ai_len = 4.
    temp75-len = 4.
    temp75-numeric = abap_true.
    temp75-title = `POINTS`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8112`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `COUPON POSITIVE OFFER`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `8200`.
    temp75-ai_len = 4.
    temp75-len = 70.
    temp75-var = abap_true.
    temp75-title = `PRODUCT URL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `90`.
    temp75-ai_len = 2.
    temp75-len = 30.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `91`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `92`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `93`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `94`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `95`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `96`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `97`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `98`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    CLEAR temp75.
    temp75-prefix = `99`.
    temp75-ai_len = 2.
    temp75-len = 90.
    temp75-var = abap_true.
    temp75-title = `INTERNAL`.
    INSERT temp75 INTO TABLE temp74.
    result = temp74.

  ENDMETHOD.

  METHOD msg_get_rap_cause_value.

    " the name of an IF_ABAP_BEHV=>T_FAIL_CAUSE value to its base value;
    " -1 for a name this release does not know, which the text keeps
    " the name in a variable: a SWITCH on to_upper( ) becomes a CASE on it
    " in the 7.02 downport, which 7.02 does not take
    DATA lv_cause TYPE string.
    DATA temp76 TYPE i.
    lv_cause = to_upper( name ).
    CASE lv_cause.
      WHEN `UNSPECIFIC`.
        temp76 = 0.
      WHEN `UNAUTHORIZED`.
        temp76 = 401.
      WHEN `NOT_FOUND`.
        temp76 = 404.
      WHEN `CONFLICT`.
        temp76 = 409.
      WHEN `LOCKED`.
        temp76 = 423.
      WHEN `DEPENDENCY`.
        temp76 = 424.
      WHEN `NOT_IMPLEMENTED`.
        temp76 = 501.
      WHEN `DISABLED`.
        temp76 = 4221.
      WHEN `READONLY`.
        temp76 = 4222.
      WHEN OTHERS.
        temp76 = -1.
    ENDCASE.
    result = temp76.

  ENDMETHOD.

  METHOD conv_get_string_by_xstring_cp.

    DATA conv          TYPE REF TO object.
    DATA conv_codepage TYPE c LENGTH 21.
    DATA conv_in_class TYPE c LENGTH 18.
    DATA lv_encoding   TYPE c LENGTH 20.
    DATA lx_first      TYPE REF TO cx_root.

    CLEAR result.
    invalid = abap_false.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_in
          EXPORTING
            codepage = codepage
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_IN~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_sy_conversion_codepage.
        " the API is there and the bytes are not valid in this code page -
        " the classic API would reject them too
        CLEAR result.
        invalid = abap_true.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate: capturing the cause IS the handling - it is chained into
        " UNSUPPORTED_CODEPAGE_API below if the classic API fails too. Falling
        " through is the point; the modern class is absent on older releases,
        " which is the whole reason both paths exist. A code page the modern
        " class does not know (CX_PARAMETER_INVALID_RANGE) falls through too
    ENDTRY.

    " The classic API. Guarded by its own TRY since 2026-09: it used to be the
    " BODY of the CATCH above, so when it failed too the dynamic-call
    " exception left this method raw. On a release that has neither class -
    " and in any runtime that is not an SAP system, where a dynamic
    " CALL METHOD resolves nothing - that reached the caller as
    " CX_SY_DYN_CALL_ILLEGAL_CLASS, which nothing here catches by name.
    " The view builder is one of those callers and builds its
    " control-character set through this method, so a missing codepage class
    " took down every view render with an exception that named a kernel
    " class rather than the framework.
    TRY.

        conv_in_class = `CL_ABAP_CONV_IN_CE`.
        lv_encoding = encoding.
        CALL METHOD (conv_in_class)=>create
          EXPORTING
            encoding = lv_encoding
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            input = val
          IMPORTING
            data  = result.

      CATCH cx_sy_conversion_codepage.
        CLEAR result.
        invalid = abap_true.

      CATCH cx_root.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_label_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_IN_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

ENDCLASS.
