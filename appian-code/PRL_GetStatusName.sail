/* =====================================================================
   PRL_GetStatusName  (Expression Rule)
   Turns a status number into its name, e.g. 6 -> "Approved".
   Rule input:  statusId  (Number (Integer))
   Test: statusId = 6 -> "Approved";  statusId = null -> ""
   ===================================================================== */
if(
  a!isNullOrEmpty(ri!statusId),
  "",
  a!queryRecordByIdentifier(
    recordType: recordType!PRL Request Status,
    identifier: ri!statusId,
    fields: recordType!PRL Request Status.fields.statusName
  )[recordType!PRL Request Status.fields.statusName]
)
