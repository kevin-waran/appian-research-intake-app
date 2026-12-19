/* =====================================================================
   PRL_GetDecisionChoices  (Expression Rule)
   Which buttons each reviewer gets to choose from.
   Rule input:  stage  (Text)
   Test: stage = "Screening" -> {"Pass", "Return for Changes"}
   ===================================================================== */
a!match(
  value: ri!stage,
  equals: "Screening",         then: {"Pass", "Return for Changes"},
  equals: "Scientific Review", then: {"Recommend", "Do Not Recommend"},
  equals: "Ethics Review",     then: {"Recommend", "Do Not Recommend"},
  equals: "Final Approval",    then: {"Approve", "Reject"},
  default: {}
)
