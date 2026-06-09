@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - SO ITM'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZSO_C_ITM
  as projection on ZSO_I_ITM
{
  key ItemUuid,
      OrderUuid,
      Vbeln,
      Posnr,
      Matnr,
      Matkl,
      @Semantics.quantity.unitOfMeasure: 'Meins'
      OrderQnty,
      Meins,
      @Semantics.amount.currencyCode: 'Waerk'
      Netwr,
      @Semantics.amount.currencyCode: 'Waerk'
      Netpr,
      Waerk,
      ItemStatus,
      ItemText,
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
      _ItmToHdr : redirected to parent ZSO_C_HDR,
      _ItmToSch : redirected to composition child ZSO_C_SCH
}
