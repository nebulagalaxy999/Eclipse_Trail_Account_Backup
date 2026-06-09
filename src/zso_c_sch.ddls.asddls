@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Projection View - SO SCH'
@Metadata.ignorePropagatedAnnotations: true
@Metadata.allowExtensions: true
define view entity ZSO_C_SCH
  as projection on ZSO_I_SCH
{
  key SchUuid,
      ItemUuid,
      OrderUuid,
      Vbeln,
      Posnr,
      Etenr,
      Ettyp,
      Edatu,
      @Semantics.quantity.unitOfMeasure: 'Meins'
      Bmeng,
      Meins,
      SchStatus,
      SchText,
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
      _SchToItm : redirected to parent ZSO_C_ITM,
      _SchToHdr : redirected to ZSO_C_HDR
}
