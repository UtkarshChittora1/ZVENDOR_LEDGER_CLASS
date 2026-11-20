@AbapCatalog.sqlViewName: 'ZCLEAR'
@AbapCatalog.compiler.compareFilter: true
@AbapCatalog.preserveKey: true
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'clearing document'
@Metadata.ignorePropagatedAnnotations: true
define view ZFICLEARING as select from  I_OperationalAcctgDocItem 
{
ClearingJournalEntry   ,
FiscalYear ,   
CompanyCode    
    
}
group by
ClearingJournalEntry   ,
FiscalYear ,   
CompanyCode 
