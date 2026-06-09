@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - SO HDR'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define root view entity ZSO_C_HDR
 provider contract transactional_query
  as projection on ZSO_I_HDR
{
  key OrderUuid,
      Vbeln,
      Erdat,
      Auart,
      Vkorg,
      Vtweg,
      Spart,
      OrderStatus,
      OrderText,
      kunnr,
      @Semantics.amount.currencyCode: 'Waerk'
      Netwr,
     Waerk,
      @Semantics.systemDateTime.createdAt: true
      createdat,
      @Semantics.user.createdBy: true
      createdby,
      @Semantics.user.lastChangedBy: true
      lastchangedby,
      @Semantics.systemDateTime.lastChangedAt: true
      lastchangedat,
      @Semantics.systemDateTime.localInstanceLastChangedAt: true
      locallastchanged,
      
      /* Associations */
      _HdrtoItem : redirected to composition child ZSO_C_ITM
}
