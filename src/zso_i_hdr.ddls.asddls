@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View - SO HDR'
@Metadata.ignorePropagatedAnnotations: true
define root view entity ZSO_I_HDR
  as select from zso_hdr_db

  composition [0..*] of ZSO_I_ITM as _HdrtoItem // header to Item
{
  key order_uuid   as OrderUuid,
      vbeln        as Vbeln,
      erdat        as Erdat,
      auart        as Auart,
      vkorg        as Vkorg,
      vtweg        as Vtweg,
      spart        as Spart,
      order_status as OrderStatus,
      order_text   as OrderText,
      kunnr        as kunnr,
      @Semantics.amount.currencyCode: 'Waerk'
      netwr        as Netwr,
      waerk        as Waerk,

      @Semantics.systemDateTime.createdAt: true
      createdat,
      @Semantics.user.createdBy: true
      createdby,
      @Semantics.user.lastChangedBy: true
      lastchangedby,
      // This is the TOTAL ETag (The Total ETag is unique to the Root Entity of a Draft-enabled Business Object. 
      //It tracks the state of the entire BO tree.)
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat,
      //The Instance ETag is used for Optimistic Concurrency Control.
      // It tracks changes to a specific record (a single row) within the BO.
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchanged,

      _HdrtoItem // association


}
