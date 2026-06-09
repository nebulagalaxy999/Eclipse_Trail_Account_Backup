@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View - SO SCH'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSO_I_SCH
  as select from zso_sch_db
  association to parent ZSO_I_ITM as _SchToItm on $projection.ItemUuid = _SchToItm.ItemUuid
  association to ZSO_I_HDR as _SchToHdr on $projection.OrderUuid = _SchToHdr.OrderUuid
{
  key sch_uuid   as SchUuid,
      item_uuid  as ItemUuid,
      order_uuid as OrderUuid,
      vbeln      as Vbeln,
      posnr      as Posnr,
      etenr      as Etenr,
      ettyp      as Ettyp,
      edatu      as Edatu,
      @Semantics.quantity.unitOfMeasure: 'Meins'
      bmeng      as Bmeng,
      meins      as Meins,
      sch_status as SchStatus,
      sch_text   as SchText,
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
      
      _SchToItm,
      _SchToHdr
}
