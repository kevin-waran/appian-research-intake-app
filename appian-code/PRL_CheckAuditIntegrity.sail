/* =====================================================================
   PRL_CheckAuditIntegrity  (Expression Rule)  - "does the history add up?"
   No rule inputs.
   For every study request, checks that:
     1. it has at least one audit event, and
     2. the LATEST audit event's newStatus matches the request's status now.
   Returns a list of problems. An EMPTY list ({}) means everything matches.
   Run it as an administrator (so record-level security shows all rows).
   ===================================================================== */
a!localVariables(
  local!requests: a!queryRecordType(
    recordType: recordType!PRL Study Request,
    fields: {recordType!PRL Study Request.fields.id, recordType!PRL Study Request.fields.requestNumber, recordType!PRL Study Request.fields.statusId},
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 5000)
  ).data,
  local!statuses: a!queryRecordType(
    recordType: recordType!PRL Request Status,
    fields: {recordType!PRL Request Status.fields.id, recordType!PRL Request Status.fields.statusName},
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 100)
  ).data,
  /* Newest first, so the first match for a request is its latest event */
  local!events: a!queryRecordType(
    recordType: recordType!PRL Audit Event,
    fields: {recordType!PRL Audit Event.fields.studyRequestId, recordType!PRL Audit Event.fields.newStatus, recordType!PRL Audit Event.fields.performedOn},
    pagingInfo: a!pagingInfo(
      startIndex: 1,
      batchSize: 5000,
      sort: {
        a!sortInfo(field: recordType!PRL Audit Event.fields.performedOn, ascending: false),
        a!sortInfo(field: recordType!PRL Audit Event.fields.id, ascending: false)
      }
    )
  ).data,
  local!eventRequestIds: tointeger(local!events[recordType!PRL Audit Event.fields.studyRequestId]),
  local!statusIds: tointeger(local!statuses[recordType!PRL Request Status.fields.id]),

  local!messages: a!forEach(
    items: local!requests,
    expression: a!localVariables(
      local!matches: wherecontains(tointeger(fv!item[recordType!PRL Study Request.fields.id]), local!eventRequestIds),
      local!expected: index(
        local!statuses[recordType!PRL Request Status.fields.statusName],
        index(wherecontains(tointeger(fv!item[recordType!PRL Study Request.fields.statusId]), local!statusIds), 1, 0),
        ""
      ),
      local!latest: if(
        length(local!matches) = 0,
        "",
        index(local!events[recordType!PRL Audit Event.fields.newStatus], local!matches[1], "")
      ),
      if(
        length(local!matches) = 0,
        fv!item[recordType!PRL Study Request.fields.requestNumber] & ": has NO audit history",
        if(
          local!latest = local!expected,
          "",
          fv!item[recordType!PRL Study Request.fields.requestNumber] & ": status is '" & local!expected & "' but history ends at '" & local!latest & "'"
        )
      )
    )
  ),
  index(local!messages, where(len(local!messages) > 0), {})
)
