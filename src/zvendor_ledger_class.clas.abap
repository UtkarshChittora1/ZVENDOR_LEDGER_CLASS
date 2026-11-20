CLASS zvendor_ledger_class DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC .

  PUBLIC SECTION.
    DATA:wa_final TYPE zvendor_ledger_final_cds,
         it_final TYPE TABLE OF zvendor_ledger_final_cds.


    INTERFACES if_rap_query_provider.
  PROTECTED SECTION.
  PRIVATE SECTION.
ENDCLASS.



CLASS ZVENDOR_LEDGER_CLASS IMPLEMENTATION.


  METHOD if_rap_query_provider~select.

    DATA: lt_response TYPE TABLE OF zvendor_ledger_final_cds.
    DATA:lt_current_output TYPE TABLE OF zvendor_ledger_final_cds.
    DATA:wa1 TYPE zvendor_ledger_final_cds.

    DATA(lt_clause)        = io_request->get_filter( )->get_as_sql_string( ).
    DATA(lv_top)           = io_request->get_paging( )->get_page_size( ).
    DATA(lv_skip)          = io_request->get_paging( )->get_offset( ).
    DATA(lt_fields)        = io_request->get_requested_elements( ).
    DATA(lt_sort)          = io_request->get_sort_elements( ).
    DATA(lt_filter)        = io_request->get_filter( )->get_as_sql_string( ).
    DATA(get_aggregation)        = io_request->get_aggregation( )."get_filter( )->get_as_sql_string( ).

 IF io_request->is_data_requested( ).
    TRY.
        DATA(lt_filter_cond) = io_request->get_filter( )->get_as_ranges( ).
      CATCH cx_rap_query_filter_no_range INTO DATA(lx_no_sel_option).
    ENDTRY.


    DATA(postingdate)  =  VALUE #( lt_filter_cond[ name =  'POSTINGDATE'  ]-range OPTIONAL ).
    DATA(status)       =  VALUE #( lt_filter_cond[ name =  'STATUS'  ]-range OPTIONAL ).
    DATA(supplier)     =  VALUE #( lt_filter_cond[ name =  'SUPPLIER'  ]-range OPTIONAL ).
    DATA(co_code)     =  VALUE #( lt_filter_cond[ name =  'COMPANYCODE'  ]-range OPTIONAL ).
    DATA(fiscal_year)     =  VALUE #( lt_filter_cond[ name =  'FISCALYEAR'  ]-range OPTIONAL ).
    DATA(ACCOUNTINGDOCUMENT)     =  VALUE #( lt_filter_cond[ name =  'ACCOUNTINGDOCUMENT'  ]-range OPTIONAL ).


*  LOOP at supplier ASSIGNING FIELD-SYMBOL(<gs>).
*  data c TYPE c LENGTH 10 .
*  c =  |{ <gs>-low ALPHA = IN }|.
*  <gs>-low   =  c.
*  ENDLOOP.



      DATA: sup(10) TYPE C,
            sup_TO(18) TYPE C,
            PLNT(4) TYPE C,
            COMPNY(4) TYPE C,
            dt TYPE d.

*     LOOP AT supplier INTO DATA(MM).
*     Clear: sup.
*       MM-sign = 'I'.
*        MM-option = 'EQ'.
*         sup = MM-low.
*          sup_TO = MM-high.
*          REPLACE ALL OCCURRENCES OF '*' IN sup WITH ''.
*          CONDENSE sup.
*           REPLACE ALL OCCURRENCES OF '*' IN sup_to WITH ''.
*           CONDENSE sup_to.
*            MM-low  = |{ sup ALPHA = IN }|.
*            MM-high = |{ sup_TO ALPHA = IN }|.
*            sup     = |{ sup ALPHA = IN }|.
*            sup_TO  = |{ sup_TO ALPHA = IN }|.
*             MODIFY  supplier FROM MM.
*              ENDLOOP.
********************************************************



    SELECT FROM i_operationalacctgdocitem  AS a
    LEFT OUTER JOIN i_supplier             AS b ON ( b~supplier = a~supplier )
    LEFT OUTER JOIN i_journalentry         AS c ON ( c~accountingdocument = a~accountingdocument
                                                AND c~fiscalyear     = a~fiscalyear
                                                AND c~companycode    = a~companycode )
    LEFT OUTER JOIN  ZFICLEARING as k on ( a~AccountingDocument = k~ClearingJournalEntry
                                                AND k~fiscalyear     = a~fiscalyear
                                                AND k~companycode    = a~companycode )
    FIELDS a~companycode,
           a~accountingdocument,
           a~fiscalyear,
           a~accountingdocumentitem,
           a~supplier,
           a~assignmentreference,
           a~documentdate,
           a~postingdate,
           a~accountingdocumenttype,
           a~companycodecurrency,
           a~amountincompanycodecurrency,
           a~housebankaccount,
           a~paymentmethod,
           a~invoicereference,
           a~specialglcode,
           a~withholdingtaxamount,
           a~cashdiscountamount,
           a~documentitemtext,
           a~ClearingJournalEntry,
           k~ClearingJournalEntry as ClearingJournalEntry11 ,
           '                         ' as AccountingDocument_Des,
           'x'   as taxcode,
           CASE WHEN a~debitcreditcode = 'S'
           THEN a~amountincompanycodecurrency ELSE NULL
           END                            AS debit,
           CASE WHEN a~debitcreditcode = 'H'
           THEN a~amountincompanycodecurrency ELSE NULL
           END                            AS credit,
           CASE WHEN a~clearingjournalentry IS INITIAL
           THEN 'open' ELSE ' '
           END                            AS status,
           b~SupplierName,
           c~documentreferenceid,
           a~debitcreditcode
       WHERE a~financialaccounttype = 'K'
         AND a~specialglcode <> 'F'
         AND c~isreversal = ''
         AND c~isreversed = ''
         AND a~postingdate   IN @postingdate
         AND a~supplier IN @supplier
         and a~CompanyCode in @co_code
         and a~FiscalYear in @fiscal_year
         AND a~ACCOUNTINGDOCUMENT IN @ACCOUNTINGDOCUMENT
         ORDER BY a~supplier,a~companycode,a~fiscalyear,a~accountingdocument,a~accountingdocumentitem
       INTO TABLE @DATA(i_data) .




       SELECT FROM i_operationalacctgdocitem  AS a
    LEFT OUTER JOIN i_supplier             AS b ON ( b~supplier = a~supplier )
    LEFT OUTER JOIN i_journalentry         AS c ON ( c~accountingdocument = a~accountingdocument
                                                AND c~fiscalyear     = a~fiscalyear
                                                AND c~companycode    = a~companycode )
    LEFT OUTER JOIN  i_operationalacctgdocitem as k on ( a~AccountingDocument = k~ClearingJournalEntry
                                                AND k~fiscalyear     = a~fiscalyear
                                                AND k~companycode    = a~companycode )
    FIELDS a~companycode,
           a~accountingdocument,
           a~fiscalyear,
           a~accountingdocumentitem,
           a~supplier,
           a~assignmentreference,
           a~documentdate,
           a~postingdate,
           a~accountingdocumenttype,
           a~companycodecurrency,
           a~amountincompanycodecurrency,
           a~housebankaccount,
           a~paymentmethod,
           a~invoicereference,
           a~specialglcode,
           a~withholdingtaxamount,
           a~cashdiscountamount,
           a~documentitemtext,
           a~ClearingJournalEntry,
           k~ClearingJournalEntry as ClearingJournalEntry11,
           '                         ' as AccountingDocument_Des,
                      'y'   as taxcode,
           CASE WHEN a~debitcreditcode = 'S'
           THEN a~amountincompanycodecurrency ELSE NULL
           END                            AS debit,
           CASE WHEN a~debitcreditcode = 'H'
           THEN a~amountincompanycodecurrency ELSE NULL
           END                            AS credit,
           CASE WHEN a~clearingjournalentry IS INITIAL
           THEN 'open' ELSE ' '
           END                            AS status,

           b~SupplierName,
           c~documentreferenceid,
           a~debitcreditcode
       WHERE a~financialaccounttype = 'K'
         AND a~specialglcode <> 'F'
         AND c~isreversal = ''
         AND c~isreversed = ''
         and ( a~withholdingtaxamount <> '' or a~withholdingtaxamount <> 0 )
         AND a~postingdate   IN @postingdate
         AND a~supplier IN @supplier
         and a~CompanyCode in @co_code
         and a~FiscalYear in @fiscal_year
         AND a~ACCOUNTINGDOCUMENT IN @ACCOUNTINGDOCUMENT
         ORDER BY a~supplier,a~companycode,a~fiscalyear,a~accountingdocument,a~accountingdocumentitem
       INTO TABLE @DATA(tds_data) .

 APPEND LINES OF tds_data TO i_data.



    IF i_data is not INITIAL .

      SELECT FROM @i_data AS a
      FIELDS a~companycode,
             a~accountingdocument,
             a~fiscalyear,
             SUM( a~amountincompanycodecurrency ) AS amountincompanycodecurrency
      WHERE a~status   IN @status
      GROUP BY a~companycode,
               a~accountingdocument,
               a~fiscalyear
      INTO TABLE @DATA(i_balance) .

      READ TABLE postingdate INTO DATA(w_postingdate) INDEX 1.
      IF sy-subrc = 0.

        SELECT FROM i_operationalacctgdocitem  AS a
        LEFT OUTER JOIN i_journalentry         AS b ON ( b~accountingdocument = a~accountingdocument
                                                    AND  b~fiscalyear     = a~fiscalyear
                                                    AND  b~companycode    = a~companycode )
        FIELDS SUM( a~amountincompanycodecurrency ) AS amountincompanycodecurrency,
               a~supplier AS supplier
        WHERE a~financialaccounttype = 'K'
          AND a~specialglcode <> 'F'
          AND b~isreversal = ''
          AND b~isreversed = ''
          AND a~postingdate LT @w_postingdate-low
          AND a~supplier IN @supplier
        GROUP BY a~supplier
        INTO TABLE @DATA(i_opening) .

      ENDIF.

    ENDIF.


    DATA:flag          TYPE c,
         supplier1(10) TYPE c.

 SORT i_data BY  documentdate AccountingDocument .

 DELETE i_data WHERE clearingjournalentry11 is not INITIAL and AccountingDocumentType <> 'KZ' .

* DELETE i_data WHERE AccountingDocumentType = 'KZ' and invoicereference is NOT INITIAL and ClearingJournalEntry is NOT INITIAL .


    LOOP AT i_data INTO DATA(w_data).

*      DATA(tabix) = sy-tabix.
*      READ TABLE i_balance INTO DATA(w_balance) WITH KEY accountingdocument = w_data-accountingdocument.
*      IF sy-subrc = 0 AND w_balance-amountincompanycodecurrency IS INITIAL.
*        CONTINUE.
*      ENDIF.
*      IF flag IS INITIAL.

      IF supplier1 <> w_data-supplier.
        READ TABLE i_opening INTO DATA(w_opening) WITH KEY supplier = w_data-supplier.
        IF sy-subrc = 0.

          wa_final-opening = w_opening-amountincompanycodecurrency.
          DATA(i_opening1) = w_opening-amountincompanycodecurrency.
        ENDIF.
        supplier1 = w_data-supplier.
      ENDIF.

*        flag = 'X'.
*      ENDIF.

if W_DATA-AccountingDocumentType = 'KZ' AND W_DATA-SpecialGLCode = 'A'.
W_DATA-AccountingDocument_Des = 'Supplier Down Payment'.

ELSEIF W_DATA-AccountingDocumentType = 'KZ' AND W_DATA-SpecialGLCode = 'F'.
W_DATA-AccountingDocument_Des = 'Supplier Down Payment Request'.

ELSEIF W_DATA-AccountingDocumentType = 'KZ' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Supplier Payment'.

ELSEIF W_DATA-AccountingDocumentType = 'KR' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Incoming Invoice'.

ELSEIF W_DATA-AccountingDocumentType = 'KG' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Supplier Debit Note'.

ELSEIF W_DATA-AccountingDocumentType = 'AA' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Asset Document'.

ELSEIF W_DATA-AccountingDocumentType = 'VC' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Supplier Credit Note'.

ELSEIF W_DATA-AccountingDocumentType = 'RE' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Supplier Invoice'.

ELSEIF W_DATA-AccountingDocumentType = 'ZA' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Supplier Debit Memo'.

ELSEIF W_DATA-AccountingDocumentType = 'DZ' AND W_DATA-SpecialGLCode = 'A'.
W_DATA-AccountingDocument_Des = 'Customer Down Payment'.

ELSEIF W_DATA-AccountingDocumentType = 'DZ' AND W_DATA-SpecialGLCode = 'F'.
W_DATA-AccountingDocument_Des = 'Customer Down Payment Request'.

ELSEIF W_DATA-AccountingDocumentType = 'DZ' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Customer Payment'.

ELSEIF W_DATA-AccountingDocumentType = 'DR' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Outgoing Invoice'.

ELSEIF W_DATA-AccountingDocumentType = 'DG' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Customer Credit Note'.

ELSEIF W_DATA-AccountingDocumentType = 'DN' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Customer Debit Note'.

ELSEIF W_DATA-AccountingDocumentType = 'RV' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Customer Sales Invoice'.

ELSEIF W_DATA-AccountingDocumentType = 'SA' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Journal Voucher'.

ELSEIF W_DATA-AccountingDocumentType = 'CP' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Cash Payment'.

ELSEIF W_DATA-AccountingDocumentType = 'CR' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Cash Receipt'.

ELSEIF W_DATA-AccountingDocumentType = 'PR' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Price Change'.

ELSEIF W_DATA-AccountingDocumentType = 'UE' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Data Transfer'.

ELSEIF W_DATA-AccountingDocumentType = 'WA' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Goods Issue'.

ELSEIF W_DATA-AccountingDocumentType = 'WE' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Goods Receipt'.

ELSEIF W_DATA-AccountingDocumentType = 'WI' AND W_DATA-SpecialGLCode = ' '.
W_DATA-AccountingDocument_Des = 'Inventory Document'.

ENDIF.


      wa_final-companycode                 = w_data-companycode                  .
      wa_final-SupplierName                = w_data-SupplierName                 .
      wa_final-accountingdocument          = w_data-accountingdocument           .
      wa_final-fiscalyear                  = w_data-fiscalyear                   .
      wa_final-accountingdocumentitem      = w_data-accountingdocumentitem       .
      wa_final-supplier                    = w_data-supplier                     .
      wa_final-assignmentreference         = w_data-assignmentreference          .
      wa_final-documentdate                = w_data-documentdate                 .
      wa_final-postingdate                 = w_data-postingdate                  .
      wa_final-accountingdocumenttype      = w_data-accountingdocumenttype       .
      wa_final-AccountingDocument_Des      = W_DATA-AccountingDocument_Des       .
      wa_final-companycodecurrency         = w_data-companycodecurrency          .
      wa_final-amountincompanycodecurrency = w_data-amountincompanycodecurrency  .
      wa_final-housebankaccount            = w_data-housebankaccount             .
      wa_final-paymentmethod               = w_data-paymentmethod                .
      wa_final-invoicereference            = w_data-invoicereference             .
      wa_final-specialglcode               = w_data-specialglcode                .
      if w_data-withholdingtaxamount LT 0.
      w_data-withholdingtaxamount       = w_data-withholdingtaxamount  * -1        .
      else.
      w_data-withholdingtaxamount        = w_data-withholdingtaxamount .
      ENDIF.
      wa_final-cashdiscountamount          = w_data-cashdiscountamount           .


      """"""""""""""""""""""""""""""""""""""""""""""""KR RE""""""""""""""""""""""""
      if wa_final-accountingdocumenttype = 'KR' or wa_final-accountingdocumenttype = 'RE'.
      if  w_data-taxcode = 'x'.
      wa_final-debit                       =  w_data-debit .
      ELSEIF w_data-taxcode = 'y'.
      wa_final-debit                       =  w_data-withholdingtaxamount.
      ENDIF.

      if  w_data-taxcode = 'x'.
      wa_final-credit                      = w_data-credit - w_data-withholdingtaxamount  .
      ELSEIF w_data-taxcode = 'y'.
      wa_final-credit                      = ''.
      ENDIF.

     """""""""""""""""""""""""""""""""""""""""""""""""KZ"""""""""""""""""""""""""""""""'
      ELSEIF wa_final-accountingdocumenttype = 'KZ'.
      if  w_data-taxcode = 'x'.
      wa_final-debit                       =  w_data-debit - w_data-withholdingtaxamount .
      ELSEIF w_data-taxcode = 'y'.
      wa_final-debit                       =  w_data-withholdingtaxamount.
      ENDIF.

      if  w_data-taxcode = 'x'.
      wa_final-credit                      = w_data-credit - w_data-withholdingtaxamount  .
      ELSEIF w_data-taxcode = 'y'.
      wa_final-credit                      = ''.
      ENDIF.

      ELSE.
      wa_final-debit                       =  w_data-debit.
      wa_final-credit                      = w_data-credit.

      ENDIF.
     """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""


      wa_final-status                      = w_data-status                       .
      wa_final-documentreferenceid         = w_data-documentreferenceid          .
      wa_final-debitcreditcode             = w_data-debitcreditcode              .
      wa_final-documentitemtext            = w_data-documentitemtext             .
      wa_final-balance                     = i_opening1 = i_opening1 + wa_final-debit + wa_final-credit .
      DATA n TYPE c LENGTH 10.
      n = n + 1.
      wa_final-sno = n.
      APPEND wa_final TO it_final.
      CLEAR:wa_final.

    ENDLOOP.


    MOVE-CORRESPONDING it_final TO lt_response.

    SORT lt_response ASCENDING by PostingDate.

    sort lt_response  ASCENDING by sno.

        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

    TRY.
        """""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""""

        DATA(lv_offset) = io_request->get_paging( )->get_offset( ).
        DATA(lv_page_size) = io_request->get_paging( )->get_page_size( ).
        DATA(lv_max_rows) = COND #( WHEN lv_page_size = if_rap_query_paging=>page_size_unlimited
                                    THEN 0
                                    ELSE lv_page_size ).
        " sorting
        DATA(sort_elements) = io_request->get_sort_elements( ).
        DATA(lt_sort_criteria) = VALUE string_table(
            FOR sort_element IN sort_elements
            ( sort_element-element_name && COND #( WHEN sort_element-descending = abap_true
                                                   THEN ` descending`
                                                   ELSE ` ascending` ) ) ).

        DATA lv_sort_string TYPE string .
        lv_sort_string  = COND #( WHEN lt_sort_criteria IS INITIAL THEN '                                   '
                                                                            ELSE concat_lines_of( table = lt_sort_criteria sep = `, ` ) ).
        " requested elements
        DATA(lt_req_elements) = io_request->get_requested_elements( ).
        " aggregate
        DATA(lt_aggr_element) = io_request->get_aggregation( )->get_aggregated_elements( ).

        IF lt_aggr_element IS NOT INITIAL.
          LOOP AT lt_aggr_element ASSIGNING FIELD-SYMBOL(<fs_aggr_element>).
            DELETE lt_req_elements WHERE table_line = <fs_aggr_element>-result_element.
            DATA(lv_aggregation) = |{ <fs_aggr_element>-aggregation_method }( { <fs_aggr_element>-input_element } ) as { <fs_aggr_element>-result_element }|.
            APPEND lv_aggregation TO lt_req_elements.
          ENDLOOP.
        ENDIF.
        DATA(lv_req_elements) = concat_lines_of( table = lt_req_elements
                                                 sep   = `, ` ).
        " grouping
        DATA(lt_grouped_element) = io_request->get_aggregation( )->get_grouped_elements( ).
        DATA(lv_grouping) = concat_lines_of( table = lt_grouped_element
                                             sep   = `, ` ).

 IF lv_sort_string IS INITIAL.
          if lv_grouping is not INITIAL .
            lv_sort_string = lv_grouping .
          else .
          lv_sort_string  = lv_req_elements .
          endif .
endif .

        SELECT (lv_req_elements) FROM @lt_response AS a
                                             WHERE (lt_clause)
                                              GROUP BY (lv_grouping)
                                              ORDER BY (lv_sort_string)
                                              INTO CORRESPONDING FIELDS OF TABLE @lt_current_output
                                              OFFSET @lv_offset
                                               UP TO @lv_max_rows ROWS.


  sort lt_current_output  ASCENDING by sno.


        IF io_request->is_total_numb_of_rec_requested(  ).
          io_response->set_total_number_of_records( lines( lt_response ) ).
        ENDIF.

        IF io_request->is_data_requested(  ).
          io_response->set_data( lt_current_output ).
        ENDIF.

      CATCH cx_root INTO DATA(lv_exception).

    ENDTRY.

ENDif.
  ENDMETHOD.
ENDCLASS.
