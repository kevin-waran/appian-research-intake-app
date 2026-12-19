/* =====================================================================
   PRL_GetApprovalRoute  (Expression Rule)
   Returns the review stages a study request will go through.
   Rule input:  riskLevel  (Text)
   Used by the form now ("What happens next") and by the process in Step 4.
   Test: riskLevel = "High"  ->  4 stages, including "Ethics Review"
         riskLevel = "Low"   ->  3 stages
   ===================================================================== */
{
  "Intake Screening",
  "Scientific Review",
  if(tostring(ri!riskLevel) = "High", "Ethics Review", {}),
  "Final Approval"
}
