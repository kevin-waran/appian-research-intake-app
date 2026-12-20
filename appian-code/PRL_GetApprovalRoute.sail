/* =====================================================================
   PRL_GetApprovalRoute  (Expression Rule)
   Returns the review stages a study request will go through.
   Rule input:  riskLevel  (Text)
   Used by the request form (route preview) and the request summary (progress indicator).
   Test: riskLevel = "High"  ->  4 stages, including "Ethics Review"
         riskLevel = "Low"   ->  3 stages
   ===================================================================== */
{
  "Intake Screening",
  "Scientific Review",
  if(tostring(ri!riskLevel) = "High", "Ethics Review", {}),
  "Final Approval"
}
