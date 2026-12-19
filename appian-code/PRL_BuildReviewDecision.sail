/* =====================================================================
   PRL_BuildReviewDecision  (Expression Rule)
   Builds one "grown-up's note" (Review Decision record) ready to save.
   Rule inputs:  request (Record Type: PRL Study Request), stage (Text),
                 decision (Text), comments (Text), actor (User)
   ===================================================================== */
recordType!PRL Review Decision(
  recordType!PRL Review Decision.fields.studyRequestId: ri!request[recordType!PRL Study Request.fields.id],
  recordType!PRL Review Decision.fields.reviewStage: ri!stage,
  recordType!PRL Review Decision.fields.decision: ri!decision,
  recordType!PRL Review Decision.fields.comments: ri!comments,
  recordType!PRL Review Decision.fields.decidedBy: ri!actor,
  recordType!PRL Review Decision.fields.decidedOn: now()
)
