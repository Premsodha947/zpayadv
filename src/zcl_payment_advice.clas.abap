CLASS zcl_payment_advice DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.

    INTERFACES if_oo_adt_classrun .
    CLASS-DATA : access_token TYPE string .
    CLASS-DATA : xml_file TYPE string .
    TYPES :
      BEGIN OF struct,
        xdp_template TYPE string,
        xml_data     TYPE string,
        form_type    TYPE string,
        form_locale  TYPE string,
        tagged_pdf   TYPE string,
        embed_font   TYPE string,
      END OF struct."

    CLASS-METHODS :

      create_client
        IMPORTING url           TYPE string
        RETURNING VALUE(result) TYPE REF TO if_web_http_client
        RAISING   cx_static_check,

      read_posts
        IMPORTING companycode     TYPE string
                  fiscalyear      TYPE string
                  documentno      TYPE string
                  supplier        TYPE string

        RETURNING VALUE(result12) TYPE string.
*        RAISING   cx_static_check .


    CLASS-DATA:subamt TYPE p DECIMALS 2,
               totamt TYPE p DECIMALS 2,
               xsml   TYPE string,
               n      TYPE p VALUE 0,
               total  TYPE p DECIMALS 2.

  PROTECTED SECTION.
  PRIVATE SECTION.

    CONSTANTS lc_ads_render TYPE string VALUE '/ads.restapi/v1/adsRender/pdf'.
    CONSTANTS lc_storage_name TYPE string VALUE 'templateSource=storageName'.
    CONSTANTS  lc_template_name TYPE string VALUE ''.

ENDCLASS.



CLASS ZCL_PAYMENT_ADVICE IMPLEMENTATION.


  METHOD create_client .
    DATA(dest) = cl_http_destination_provider=>create_by_url( url ).
    result = cl_web_http_client_manager=>create_by_http_destination( dest ).
  ENDMETHOD .


  METHOD if_oo_adt_classrun~main.

*  TRY.
    DATA(return_data) = read_posts( companycode  = ''  fiscalyear = ''  documentno = ''  supplier = '' ) .
*    CATCH cx_static_check.
    "handle exception

*  ENDTRY.

  ENDMETHOD.


  METHOD read_posts.

    DATA: lt_item TYPE TABLE OF zi_payment_item,
          ls_item TYPE zi_payment_item.

    DATA(ccode) = companycode.
    DATA(fyear) = fiscalyear.
    DATA(docno) = documentno.
    DATA: sup1(10) TYPE n.
    sup1 = supplier.

    SELECT SINGLE * FROM zi_payment_header AS _header WHERE _header~companycode = @ccode
                                                          AND _header~fiscalyear = @fyear AND _header~accountingdocument = @docno
                                                          AND _header~supplier = @sup1 INTO @DATA(ls_header).

    SELECT * FROM zi_journalentryitem_ledger AS _ledger WHERE _ledger~accountingdocument = @docno
                                                         AND  _ledger~companycode = @ccode
                                                         AND _ledger~fiscalyear = @fyear INTO TABLE @DATA(ledger).


    IF ledger IS NOT INITIAL.
      SELECT  * FROM zc_payment_item AS _item FOR ALL ENTRIES IN @ledger
         WHERE _item~companycode        = @ccode
           AND _item~fiscalyear         = @fyear
           AND _item~accountingdocument = @docno
           AND _item~ledgergllineitem   = @ledger-ledgergllineitem
         INTO TABLE @DATA(payment_item)  .         "#EC CI_NO_TRANSFORM
      IF sy-subrc = 0 .
        DELETE payment_item WHERE supplierinvoice IS INITIAL .
      ENDIF.
    ENDIF.

    IF sy-subrc = 0.
      DELETE payment_item WHERE supplierinvoice = docno  .
    ENDIF.

*SELECT * FROM ZI_Payment_Item as _item where _item~CompanyCode = @ccode AND _item~FiscalYear = @fyear and _item~AccountingDocument = @docno and _item~LedgerGLLineItem =
*SELECT SINGLE Supplier, SupplierName, BPAddrCityName from I_Supplier as _sup where _sup~supplier = @sup1 into @DATA(ls_Supplier).
*SELECT SINGLE BusinessPartner, BankName, BankAccount,BankNumber from I_BusinessPartnerBank as BPbank
*where BusinessPartner = @ls_Supplier-Supplier into @data(ls_bpbank).
*SELECT SINGLE BankInternalId, BankBranch from I_BankVH as Bank WHERE BankInternalId = @ls_bpbank-BankNumber into @data(ls_bank).

    DATA(lv_xml) =
  |<form1>| &&
  |<main>| &&
  |<pageno/>| &&
  |<Headerdata>| &&
  |<suppliername>{ ls_header-name }</suppliername>| &&
  |<address>{ ls_header-address }</address>| &&
  |<documentno>{  ls_header-accountingdocument }</documentno>| &&
  |<documentdate>{  ls_header-documentdate }</documentdate>| &&
  |<accno>{  ls_header-supplier }</accno>| &&
  |</Headerdata>| &&
  |<Table1>| &&
  |<HeaderRow/>|.
    DATA(lv_rows) = ``.

    LOOP AT payment_item INTO DATA(wa_data).
      DATA(lv_row) = |<Row1>| &&
                     |<Cell1>{ wa_data-supplierinvoice }</Cell1>| &&
                     |<Cell2>{ wa_data-yourdoc }</Cell2>| &&
                     |<Cell3>{ wa_data-postingdate }</Cell3>| &&
                     |<Cell4>{ wa_data-miroamt }</Cell4>| &&
                     |<Cell5>{ wa_data-deductionamt }</Cell5>| &&
                     |<amtpaid>{ wa_data-amtpaid }</amtpaid>| &&
                     |<debitcredit>{ wa_data-debitcreditcode }</debitcredit>| &&
                     |</Row1>|.

      lv_rows = |{ lv_rows }{ lv_row }|.
    ENDLOOP.
    DATA(lv_f) = |<total>| &&
             |<total>6.14</total>| &&
           |</total>| &&
          |</Table1>| &&
          |<Subform1/>| &&
       |</main>| &&
    |</form1>|.
    DATA(lv_last) = |{ lv_xml }{ lv_rows }{ lv_f }|.



*|<form1>| &&
*|<New>| &&
*|<Totalsum>{ sum }</Totalsum>| &&
*|</New>| &&
*|</form1>|.



    DATA : template TYPE string,
           header   TYPE string.
    template = 'ZPayment/ZPayment' .
    header = | ZPayment | .

    result12 =       zcl_form_call=>getpdf(
                    template = template
                           xmldata = lv_last )  .

  ENDMETHOD.
ENDCLASS.
