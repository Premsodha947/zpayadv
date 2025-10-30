class ZCL_FI_PAYMENT definition
  public
  create public .

public section.

  interfaces IF_HTTP_SERVICE_EXTENSION .
protected section.
private section.
ENDCLASS.



CLASS ZCL_FI_PAYMENT IMPLEMENTATION.


   method IF_HTTP_SERVICE_EXTENSION~HANDLE_REQUEST.

  DATA(req) = request->get_form_fields(  ).
  response->set_header_field( i_name = 'Access-Control-Allow-Origin' i_value = '*' ).
  response->set_header_field( i_name = 'Access-Control-Allow-Credentials' i_value = 'true' ).
  DATA(companycode) = VALUE #( req[ name = 'companycode' ]-value OPTIONAL ) .
  DATA(fiscalyear) = VALUE #( req[ name = 'fiscalyear' ]-value OPTIONAL ) .
  DATA(documentno) = VALUE #( req[ name = 'accountingdocument' ]-value OPTIONAL ) .
  DATA(supplier) = VALUE #( req[ name = 'supplier' ]-value OPTIONAL ) .

   DATA(pdf2) = zcl_payment_advice=>read_posts(  companycode = companycode fiscalyear = fiscalyear
    documentno = documentno  supplier = supplier ) .
*    TRY.
*    DATA(pdf2) = zcl_payment_advice=>read_posts(
*      companycode = companycode
*      fiscalyear = fiscalyear
*      documentno = documentno
*      supplier = supplier ).
*  CATCH zcx_payment_advice INTO DATA(lx_advice).
*    " Handle or log the exception here
*    MESSAGE lx_advice->get_text( ) TYPE 'E'.
*ENDTRY.

   response->set_text( pdf2 ) .

  endmethod.
ENDCLASS.
