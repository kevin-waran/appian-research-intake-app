/* =====================================================================
   PRL_FormatRequestNumber  (Expression Rule)
   Makes a friendly request number, e.g. id 13 in 2026 -> "PRL-2026-0013".
   Rule inputs:  id (Number (Integer)),  submittedOn (Date and Time)
   ===================================================================== */
"PRL-" & year(a!defaultValue(ri!submittedOn, now())) & "-" & text(ri!id, "0000")
