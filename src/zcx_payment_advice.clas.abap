CLASS zcx_payment_advice DEFINITION
  PUBLIC
  INHERITING FROM cx_static_check
  CREATE PUBLIC .

  PUBLIC SECTION.

    " Message ID (textid) definition
*    CONSTANTS: textid_default TYPE scx_textid VALUE 'DEFAULT'.

    " Optional attributes to hold additional error info
     DATA: mv_message     TYPE string,
          mv_companycode TYPE bukrs,
          mv_documentno  TYPE belnr_d,
          mv_fiscalyear  TYPE gjahr,
          mv_supplier    TYPE lifnr.

    " Constructor
    METHODS: constructor
      IMPORTING
        !iv_companycode TYPE bukrs OPTIONAL
        !iv_documentno  TYPE belnr_d OPTIONAL
        !iv_fiscalyear  TYPE gjahr OPTIONAL
        !iv_supplier    TYPE lifnr OPTIONAL
        !iv_msg         TYPE string OPTIONAL
        !io_previous    TYPE REF TO cx_root OPTIONAL.

      METHODS: get_text REDEFINITION.
*      RETURNING VALUE(rv_msg) TYPE string.


  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZCX_PAYMENT_ADVICE IMPLEMENTATION.


 METHOD constructor ##ADT_SUPPRESS_GENERATION.
    super->constructor( previous = io_previous ).

    mv_message     = iv_msg.
    mv_companycode = iv_companycode.
    mv_documentno  = iv_documentno.
    mv_fiscalyear  = iv_fiscalyear.
    mv_supplier    = iv_supplier.
  ENDMETHOD.


  METHOD get_text.
*    rv_text = mv_message.
  ENDMETHOD.
ENDCLASS.
