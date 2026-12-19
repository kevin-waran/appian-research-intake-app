/* =====================================================================
   PRL_PrepareNewRequest  (Expression Rule)
   Stamps WHO submitted and WHEN, before the request is first saved.
   Status stays empty for a moment; PRL_ApplyDecision sets it to "Submitted"
   right after, so the audit history shows  (blank) -> Submitted.
   Rule inputs:  request (Record Type: PRL Study Request),  submitter (User)
   ===================================================================== */
a!update(
  data: a!update(
    data: a!update(
      data: ri!request,
      index: recordType!PRL Study Request.fields.submittedBy,
      value: ri!submitter
    ),
    index: recordType!PRL Study Request.fields.submittedOn,
    value: now()
  ),
  index: recordType!PRL Study Request.fields.statusId,
  value: null
)
