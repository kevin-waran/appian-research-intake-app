/* =====================================================================
   PRL_BuildAuditEvent  (Expression Rule)
   Builds one "sticker" for the sticker chart (Audit Event record).
   Status names are saved as TEXT on purpose: a snapshot that never changes.
   Rule inputs:  request (Record Type: PRL Study Request),
                 oldStatusId (Number (Integer)), stage (Text),
                 decision (Text), actor (User)
   ===================================================================== */
a!localVariables(
  local!eventType: a!match(
    value: ri!stage,
    equals: "Submission",   then: "Submitted",
    equals: "Resubmission", then: if(tostring(ri!decision) = "Withdraw", "Withdrawn", "Resubmitted"),
    default: "Decision Recorded"
  ),
  recordType!PRL Audit Event(
    recordType!PRL Audit Event.fields.studyRequestId: ri!request[recordType!PRL Study Request.fields.id],
    recordType!PRL Audit Event.fields.eventType: local!eventType,
    recordType!PRL Audit Event.fields.oldStatus: rule!PRL_GetStatusName(statusId: ri!oldStatusId),
    recordType!PRL Audit Event.fields.newStatus: rule!PRL_GetStatusName(statusId: ri!request[recordType!PRL Study Request.fields.statusId]),
    recordType!PRL Audit Event.fields.eventDetails: a!match(
      value: local!eventType,
      equals: "Submitted",   then: "Request submitted by the researcher.",
      equals: "Resubmitted", then: "Researcher updated and resubmitted the request.",
      equals: "Withdrawn",   then: "Researcher withdrew the request.",
      default: ri!stage & ": " & ri!decision & "."
    ),
    recordType!PRL Audit Event.fields.performedBy: ri!actor,
    recordType!PRL Audit Event.fields.performedOn: now()
  )
)
