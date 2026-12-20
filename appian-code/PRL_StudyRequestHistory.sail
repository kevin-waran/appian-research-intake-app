/* =====================================================================
   PRL_StudyRequestHistory  (Interface)  - audit history timeline
   A timeline of EVERYTHING that happened to one request:
   who did it, when, and how the status changed.
   Rule input:  record  (Record Type -> PRL Study Request)
   Test: record = a!queryRecordByIdentifier(recordType!PRL Study Request, 7)
   ===================================================================== */
a!localVariables(
  local!oldestFirst: true,
  local!events: a!queryRecordType(
    recordType: recordType!PRL Audit Event,
    fields: {
      recordType!PRL Audit Event.fields.eventType,
      recordType!PRL Audit Event.fields.oldStatus,
      recordType!PRL Audit Event.fields.newStatus,
      recordType!PRL Audit Event.fields.eventDetails,
      recordType!PRL Audit Event.fields.performedBy,
      recordType!PRL Audit Event.fields.performedOn
    },
    filters: a!queryFilter(
      field: recordType!PRL Audit Event.fields.studyRequestId,
      operator: "=",
      value: ri!record[recordType!PRL Study Request.fields.id]
    ),
    pagingInfo: a!pagingInfo(
      startIndex: 1,
      batchSize: 500,
      sort: a!sortInfo(field: recordType!PRL Audit Event.fields.performedOn, ascending: local!oldestFirst)
    )
  ).data,

  {
    a!sideBySideLayout(
      alignVertical: "MIDDLE",
      items: {
        a!sideBySideItem(
          item: a!richTextDisplayField(
            labelPosition: "COLLAPSED",
            value: {
              a!richTextItem(text: length(local!events) & " events", style: "STRONG"),
              "  ·  Every change is recorded and can't be edited."
            }
          )
        ),
        a!sideBySideItem(
          width: "MINIMIZE",
          item: a!radioButtonField(
            labelPosition: "COLLAPSED",
            choiceLabels: {"Oldest first", "Newest first"},
            choiceValues: {true, false},
            choiceLayout: "COMPACT",
            value: local!oldestFirst,
            saveInto: local!oldestFirst
          )
        )
      }
    ),

    a!richTextDisplayField(
      labelPosition: "COLLAPSED",
      value: "No history yet.",
      showWhen: length(local!events) = 0
    ),

    /* One card per event */
    a!forEach(
      items: local!events,
      expression: a!localVariables(
        local!type: fv!item[recordType!PRL Audit Event.fields.eventType],
        local!new: fv!item[recordType!PRL Audit Event.fields.newStatus],
        local!icon: if(
          local!type = "Submitted", {"paper-plane", "ACCENT"},
          if(local!type = "Resubmitted", {"redo", "ACCENT"},
          if(local!type = "Withdrawn", {"ban", "SECONDARY"},
          if(local!new = "Approved", {"check-circle", "POSITIVE"},
          if(local!new = "Rejected", {"times-circle", "NEGATIVE"},
          if(local!new = "Returned for Changes", {"undo", "NEGATIVE"},
          {"arrow-circle-right", "ACCENT"}))))))
        ,
        a!cardLayout(
          padding: "STANDARD",
          marginBelow: "STANDARD",
          contents: a!sideBySideLayout(
            alignVertical: "TOP",
            items: {
              a!sideBySideItem(
                width: "MINIMIZE",
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: a!richTextIcon(icon: local!icon[1], color: local!icon[2], size: "MEDIUM")
                )
              ),
              a!sideBySideItem(
                item: a!richTextDisplayField(
                  labelPosition: "COLLAPSED",
                  value: {
                    a!richTextItem(text: local!type, style: "STRONG"),
                    "   ",
                    if(
                      a!isNullOrEmpty(fv!item[recordType!PRL Audit Event.fields.oldStatus]),
                      "→ " & local!new,
                      fv!item[recordType!PRL Audit Event.fields.oldStatus] & " → " & local!new
                    ),
                    char(10),
                    fv!item[recordType!PRL Audit Event.fields.eventDetails],
                    char(10),
                    a!richTextItem(
                      text: rule!PRL_GetUserName(user: fv!item[recordType!PRL Audit Event.fields.performedBy]) & "  ·  " & text(fv!item[recordType!PRL Audit Event.fields.performedOn], "mmm d, yyyy h:mm a"),
                      color: "SECONDARY",
                      size: "SMALL"
                    )
                  }
                )
              )
            }
          )
        )
      )
    )
  }
)
