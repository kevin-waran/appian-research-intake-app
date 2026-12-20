/* =====================================================================
   PRL_ApplyDecision  (Expression Rule)  - status transition logic
   Given a request + who decided what at which stage, returns the request
   with its NEW status (and reviewer / final-decision date when relevant).
   All routing rules live here, in one place you can test.

   Rule inputs:
     request   Record Type: PRL Study Request
     stage     Text   ("Submission", "Screening", "Resubmission",
                       "Scientific Review", "Ethics Review", "Final Approval")
     decision  Text   ("Submit", "Pass", "Return for Changes", "Resubmit",
                       "Withdraw", "Recommend", "Do Not Recommend",
                       "Approve", "Reject")
     reviewer  User   (only used at Screening: who does the science review)
   ===================================================================== */
a!localVariables(
  local!isHighRisk: tostring(ri!request[recordType!PRL Study Request.fields.riskLevel]) = "High",
  local!newStatusId: a!match(
    value: ri!stage & "|" & ri!decision,
    equals: "Submission|Submit",                  then: cons!PRL_STATUS_SUBMITTED,
    equals: "Screening|Pass",                     then: cons!PRL_STATUS_IN_SCIENTIFIC_REVIEW,
    equals: "Screening|Return for Changes",       then: cons!PRL_STATUS_RETURNED,
    equals: "Resubmission|Resubmit",              then: cons!PRL_STATUS_SUBMITTED,
    equals: "Resubmission|Withdraw",              then: cons!PRL_STATUS_WITHDRAWN,
    equals: "Scientific Review|Recommend",        then: if(local!isHighRisk, cons!PRL_STATUS_IN_ETHICS_REVIEW, cons!PRL_STATUS_AWAITING_FINAL_APPROVAL),
    equals: "Scientific Review|Do Not Recommend", then: cons!PRL_STATUS_AWAITING_FINAL_APPROVAL,
    equals: "Ethics Review|Recommend",            then: cons!PRL_STATUS_AWAITING_FINAL_APPROVAL,
    equals: "Ethics Review|Do Not Recommend",     then: cons!PRL_STATUS_AWAITING_FINAL_APPROVAL,
    equals: "Final Approval|Approve",             then: cons!PRL_STATUS_APPROVED,
    equals: "Final Approval|Reject",              then: cons!PRL_STATUS_REJECTED,
    default: ri!request[recordType!PRL Study Request.fields.statusId]
  ),
  local!isFinished: contains(
    {cons!PRL_STATUS_APPROVED, cons!PRL_STATUS_REJECTED, cons!PRL_STATUS_WITHDRAWN},
    local!newStatusId
  ),
  a!update(
    data: a!update(
      data: a!update(
        data: ri!request,
        index: recordType!PRL Study Request.fields.statusId,
        value: local!newStatusId
      ),
      index: recordType!PRL Study Request.fields.assignedReviewer,
      value: if(
        a!isNullOrEmpty(ri!reviewer),
        ri!request[recordType!PRL Study Request.fields.assignedReviewer],
        ri!reviewer
      )
    ),
    index: recordType!PRL Study Request.fields.finalDecisionOn,
    value: if(local!isFinished, now(), null)
  )
)
