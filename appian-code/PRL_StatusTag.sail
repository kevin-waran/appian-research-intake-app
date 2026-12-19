/* =====================================================================
   PRL_StatusTag  (Interface)  - a small reusable "status badge"
   Green = Approved, Red = Rejected, Grey = Withdrawn,
   Amber = Returned, Blue = still moving through review.
   Rule input:  statusId  (Number (Integer))
   Test: statusId = 6 -> a green APPROVED badge
   ===================================================================== */
a!localVariables(
  local!name: rule!PRL_GetStatusName(statusId: ri!statusId),
  local!color: a!match(
    value: ri!statusId,
    equals: cons!PRL_STATUS_APPROVED,  then: "#117A3D",
    equals: cons!PRL_STATUS_REJECTED,  then: "#B42318",
    equals: cons!PRL_STATUS_WITHDRAWN, then: "#6B7280",
    equals: cons!PRL_STATUS_RETURNED,  then: "#B54708",
    default: "#1D4ED8"
  ),
  a!tagField(
    labelPosition: "COLLAPSED",
    tags: a!tagItem(
      text: upper(local!name),
      backgroundColor: local!color,
      textColor: "#FFFFFF"
    )
  )
)
