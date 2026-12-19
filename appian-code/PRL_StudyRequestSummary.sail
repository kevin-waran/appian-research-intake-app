/* =====================================================================
   PRL_StudyRequestSummary  (Interface)  - the request's main page
   Shows: status badge, approval progress bar, study details,
   and every reviewer's note.
   Rule input:  record  (Record Type -> PRL Study Request)
   Test: record = a!queryRecordByIdentifier(recordType!PRL Study Request, 4)
   ===================================================================== */
a!localVariables(
  local!statusId: ri!record[recordType!PRL Study Request.fields.statusId],

  /* Progress bar steps: the route for this risk level, plus "Decided" */
  local!steps: append(
    rule!PRL_GetApprovalRoute(riskLevel: ri!record[recordType!PRL Study Request.fields.riskLevel]),
    "Decided"
  ),
  local!activeStep: a!match(
    value: local!statusId,
    equals: cons!PRL_STATUS_SUBMITTED,               then: 1,
    equals: cons!PRL_STATUS_RETURNED,                then: 1,
    equals: cons!PRL_STATUS_IN_SCIENTIFIC_REVIEW,    then: 2,
    equals: cons!PRL_STATUS_IN_ETHICS_REVIEW,        then: 3,
    equals: cons!PRL_STATUS_AWAITING_FINAL_APPROVAL, then: length(local!steps) - 1,
    default: length(local!steps)
  ),

  local!decisions: a!queryRecordType(
    recordType: recordType!PRL Review Decision,
    fields: {
      recordType!PRL Review Decision.fields.reviewStage,
      recordType!PRL Review Decision.fields.decision,
      recordType!PRL Review Decision.fields.comments,
      recordType!PRL Review Decision.fields.decidedBy,
      recordType!PRL Review Decision.fields.decidedOn
    },
    filters: a!queryFilter(
      field: recordType!PRL Review Decision.fields.studyRequestId,
      operator: "=",
      value: ri!record[recordType!PRL Study Request.fields.id]
    ),
    pagingInfo: a!pagingInfo(
      startIndex: 1,
      batchSize: 100,
      sort: a!sortInfo(field: recordType!PRL Review Decision.fields.decidedOn, ascending: true)
    )
  ).data,

  local!yesNo: a!forEach(
    items: {ri!record[recordType!PRL Study Request.fields.involvesMinors], ri!record[recordType!PRL Study Request.fields.usesPersonalData]},
    expression: if(a!defaultValue(fv!item, false), "Yes", "No")
  ),

  {
    /* ---------- Top: badge + who/when ---------- */
    a!sideBySideLayout(
      alignVertical: "MIDDLE",
      items: {
        a!sideBySideItem(
          width: "MINIMIZE",
          item: rule!PRL_StatusTag(statusId: local!statusId)
        ),
        a!sideBySideItem(
          item: a!richTextDisplayField(
            labelPosition: "COLLAPSED",
            value: {
              a!richTextItem(text: ri!record[recordType!PRL Study Request.fields.requestNumber], style: "STRONG"),
              "  ·  Submitted " & text(ri!record[recordType!PRL Study Request.fields.submittedOn], "mmm d, yyyy"),
              " by " & rule!PRL_GetUserName(user: ri!record[recordType!PRL Study Request.fields.submittedBy]),
              if(
                a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.assignedReviewer]),
                "",
                "  ·  Scientific reviewer: " & rule!PRL_GetUserName(user: ri!record[recordType!PRL Study Request.fields.assignedReviewer])
              )
            }
          )
        )
      }
    ),

    /* ---------- "Returned" warning ---------- */
    a!cardLayout(
      style: "WARN",
      showWhen: local!statusId = cons!PRL_STATUS_RETURNED,
      contents: a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: {
          a!richTextIcon(icon: "undo"),
          " This request was sent back to the researcher for changes. See the reviewer notes below."
        }
      )
    ),

    /* ---------- Progress bar ---------- */
    a!sectionLayout(
      label: "Approval progress",
      contents: a!milestoneField(
        labelPosition: "COLLAPSED",
        steps: local!steps,
        active: local!activeStep
      )
    ),

    /* ---------- Study details ---------- */
    a!sectionLayout(
      label: "Study details",
      contents: {
        a!paragraphField(label: "Summary", readOnly: true, value: ri!record[recordType!PRL Study Request.fields.studySummary]),
        a!columnsLayout(
          columns: {
            a!columnLayout(
              contents: {
                a!textField(label: "Department", readOnly: true, value: ri!record[recordType!PRL Study Request.fields.department]),
                a!textField(label: "Study type", readOnly: true, value: ri!record[recordType!PRL Study Request.fields.studyType]),
                a!textField(label: "Funding", readOnly: true, value: ri!record[recordType!PRL Study Request.fields.fundingSource])
              }
            ),
            a!columnLayout(
              contents: {
                a!textField(label: "Risk level", readOnly: true, value: ri!record[recordType!PRL Study Request.fields.riskLevel]),
                a!textField(label: "Participants", readOnly: true, value: ri!record[recordType!PRL Study Request.fields.participantCount]),
                a!textField(label: "Estimated budget", readOnly: true, value: dollar(ri!record[recordType!PRL Study Request.fields.estimatedBudget]))
              }
            ),
            a!columnLayout(
              contents: {
                a!textField(label: "Under-18s?", readOnly: true, value: local!yesNo[1]),
                a!textField(label: "Personal data?", readOnly: true, value: local!yesNo[2]),
                a!textField(
                  label: "Proposed dates",
                  readOnly: true,
                  value: text(ri!record[recordType!PRL Study Request.fields.proposedStartDate], "mmm d, yyyy") & "  to  " & text(ri!record[recordType!PRL Study Request.fields.proposedEndDate], "mmm d, yyyy")
                )
              }
            )
          }
        )
      }
    ),

    /* ---------- Reviewer notes ---------- */
    a!sectionLayout(
      label: "Reviewer notes (" & length(local!decisions) & ")",
      contents: a!gridField(
        labelPosition: "COLLAPSED",
        emptyGridMessage: "No reviewer notes yet.",
        data: local!decisions,
        pageSize: 20,
        columns: {
          a!gridColumn(label: "Stage", value: fv!row[recordType!PRL Review Decision.fields.reviewStage]),
          a!gridColumn(label: "Decision", value: a!richTextDisplayField(value: a!richTextItem(text: fv!row[recordType!PRL Review Decision.fields.decision], style: "STRONG"))),
          a!gridColumn(label: "Comments", value: fv!row[recordType!PRL Review Decision.fields.comments]),
          a!gridColumn(label: "By", value: rule!PRL_GetUserName(user: fv!row[recordType!PRL Review Decision.fields.decidedBy])),
          a!gridColumn(label: "When", value: text(fv!row[recordType!PRL Review Decision.fields.decidedOn], "mmm d, yyyy h:mm a"))
        }
      )
    )
  }
)
