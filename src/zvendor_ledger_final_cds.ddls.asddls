@EndUserText.label: 'RESPONCE CDS'
@Metadata.allowExtensions: true
@ObjectModel: {
    query: {
        implementedBy: 'ABAP:ZVENDOR_LEDGER_CLASS'
    }
}

define custom entity ZVENDOR_LEDGER_FINAL_CDS

{   

   @UI.lineItem             : [{ position: 10 }]
      @UI.selectionField       : [{position: 10}]
      
      @EndUserText.label          : 'Supplier'
      @Consumption.valueHelpDefinition: [
        { entity:  { name:    'I_Supplier_VH', 
                     element: 'Supplier' }
        }]
  key Supplier                    : abap.numc( 10 );

      @UI.lineItem                : [{ position: 20 }]
      @EndUserText.label          : 'Supplier Name'
  key suppliername                : abap.char( 40 );
 
      @UI.lineItem                : [{ position: 30 }]
      @UI.selectionField          : [{ position: 20 }]
      @EndUserText.label          : 'CompanyCode'
  key CompanyCode                 : abap.char( 4 );
    
      @UI.lineItem                : [{ position: 40 }]
      @UI.selectionField          : [{ position: 30 }]
      @EndUserText.label          : 'FiscalYear'
  key FiscalYear                  : abap.char( 4 );
    
      @UI.lineItem                : [{ position: 50 }]
      @UI.selectionField          : [{ position: 40 }]
      @EndUserText.label          : 'AccountingDocument'
  key AccountingDocument          : abap.char( 10 );
    
      //      @UI.hidden                  : true
      @EndUserText.label          : 'AccountingDocumentItem'
      @UI.lineItem                : [{ position: 60 }]
  key AccountingDocumentItem      : abap.char( 6 );
    
      @UI.lineItem                : [{ position: 70 }]
      @EndUserText.label          : 'AssignmentReference'
  key    AssignmentReference         : abap.char( 18 );
    
      @UI.lineItem                : [{ position: 80 }]
      @EndUserText.label          : 'DocumentDate'
  key    DocumentDate                : abap.datn;
     
      @UI.lineItem                : [{ position: 90 }]
      @Search.ranking             : #HIGH
      @Consumption.filter.multipleSelections:  true
      @UI.selectionField          : [{ position: 1 }]
      @EndUserText.label          : 'PostingDate'
   key   PostingDate                 : abap.datn;

      @UI.lineItem                : [{ position: 100 }]
      @EndUserText.label          : 'AccountingDocumentType'
   key   AccountingDocumentType      : abap.char( 4 ); 
      
      @UI.lineItem                : [{ position: 110 }]
      @EndUserText.label          : 'AccountingDocument_Des'
   key   AccountingDocument_Des      : abap.char( 30 );
      
      @UI.lineItem                : [{ position: 120 }]
      @EndUserText.label          : 'CompanyCodeCurrency'
   key   CompanyCodeCurrency         : abap.cuky( 5 );
     
      @UI.lineItem                : [{ position: 130 }]
      @Aggregation.default        : #SUM
      @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
      @EndUserText.label          : 'AmountInCompanyCodeCurrency'
   key   AmountInCompanyCodeCurrency : abap.curr( 30, 2 );
     
      @UI.lineItem                : [{ position: 140 }]
      @EndUserText.label          : 'HouseBankAccount'
   key   HouseBankAccount            : abap.char( 10 );
     
      @UI.lineItem                : [{ position: 150 }]
      @EndUserText.label          : 'PaymentMethod'
   key   PaymentMethod               : abap.char( 10 );
     
      @UI.lineItem                : [{ position: 160 }]
      @EndUserText.label          : 'InvoiceReference'
    key  InvoiceReference            : abap.char( 18 );
     
      @UI.lineItem                : [{ position: 170 }]
      @EndUserText.label          : 'SpecialGLCode'
   key   SpecialGLCode               : abap.char( 10 );
     
//       @UI.lineItem                : [{ position: 17 }]
//      @Aggregation.default        : #SUM
//      @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
//   key   WithholdingTaxAmount        : abap.curr( 30, 2 );
     
      @UI.lineItem                : [{ position: 180 }]
      @Aggregation.default        : #SUM
      @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
      @EndUserText.label          : 'CashDiscountAmount'
    key  CashDiscountAmount          : abap.curr( 30, 2 );
     
      @UI.lineItem                : [{ position: 190 }]
      @Aggregation.default        : #SUM
      @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
      @EndUserText.label          : 'Debit'
   key   debit                       : abap.curr( 30, 2 );
     
      @UI.lineItem                : [{ position: 200 }]
      @Aggregation.default        : #SUM
      @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
      @EndUserText.label          : 'Credit'
   key   Credit                      : abap.curr( 30, 2 );
     
      @UI.lineItem                : [{ position: 210 }]
      @UI.selectionField          : [{ position: 1 }]
      @EndUserText.label          : 'Status'
   key   Status                      : abap.char( 10 );
     
      @UI.lineItem                : [{ position: 220 }]
      @EndUserText.label          : 'DocumentReferenceID'
   key   DocumentReferenceID         : abap.char( 18 );
     
      @UI.lineItem                : [{ position: 230 }]
      @EndUserText.label          : 'DebitCreditCode'
   key   DebitCreditCode             : abap.char( 2 );
     
      @UI.lineItem                : [{ position: 240 }]
          //  @Aggregation.default        : #MAX
            @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
      @EndUserText.label          : 'Balance'
   key   balance                     : abap.dec( 30, 2 );
     
      @UI.lineItem                : [{ position: 250 }]
      @EndUserText.label          : 'documentitemtext'
   key   documentitemtext            : abap.char( 50 );
     
      @UI.lineItem                : [{ position: 260 }]
      @Aggregation.default        : #SUM
      @Semantics                  : { amount : {currencyCode: 'CompanyCodeCurrency'} }
      @EndUserText.label          : 'Opening'
    key  opening                     : abap.curr( 30, 2 );
     @UI.lineItem                : [{ position: 270 }]
     key sno                    : abap.int4;

}
