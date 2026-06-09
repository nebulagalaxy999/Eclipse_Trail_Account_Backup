@AbapCatalog.viewEnhancementCategory: [#NONE]
@AccessControl.authorizationCheck: #NOT_REQUIRED
@EndUserText.label: 'Interface View - SO ITM'
@Metadata.ignorePropagatedAnnotations: true
define view entity ZSO_I_ITM
  as select from zso_itm_db
  composition [0..*] of ZSO_I_SCH as _ItmToSch
  association to parent ZSO_I_HDR as _ItmToHdr on $projection.OrderUuid = _ItmToHdr.OrderUuid
{
  key item_uuid   as ItemUuid,
      order_uuid  as OrderUuid,
      vbeln       as Vbeln,
      posnr       as Posnr,
      matnr       as Matnr,
      matkl       as Matkl,
      @Semantics.quantity.unitOfMeasure: 'Meins'
      order_qnty  as OrderQnty,
      meins       as Meins,
      @Semantics.amount.currencyCode: 'Waerk'
      netwr       as Netwr,
      @Semantics.amount.currencyCode: 'Waerk'
      netpr       as Netpr,
      waerk       as Waerk,
      item_status as ItemStatus,
      item_text   as ItemText,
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

      _ItmToSch,
      _ItmToHdr
}
