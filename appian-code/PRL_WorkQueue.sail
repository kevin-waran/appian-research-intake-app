/* =====================================================================
   PRL_WorkQueue  (Interface)  - the Home page: "What's waiting for me?"
   No rule inputs. Builds ONE list from the user's roles:
     Researcher          -> my requests that were Returned for Changes
     Intake Coordinator  -> requests waiting for Screening
     Scientific Reviewer -> requests In Scientific Review assigned to me
     Ethics Chair        -> requests In Ethics Review / Awaiting Final Approval
   (Open the actual task from the Tasks inbox.)
   ===================================================================== */
a!localVariables(
  local!roles: rule!PRL_GetCurrentUserRoles(),
  local!me: loggedInUser(),

  local!conditions: {
    if(
      local!roles.isResearcher,
      a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: recordType!PRL Study Request.fields.submittedBy, operator: "=", value: local!me),
          a!queryFilter(field: recordType!PRL Study Request.fields.statusId, operator: "=", value: cons!PRL_STATUS_RETURNED)
        }
      ),
      {}
    ),
    if(
      local!roles.isCoordinator,
      a!queryLogicalExpression(
        operator: "AND",
        filters: a!queryFilter(field: recordType!PRL Study Request.fields.statusId, operator: "=", value: cons!PRL_STATUS_SUBMITTED)
      ),
      {}
    ),
    if(
      local!roles.isReviewer,
      a!queryLogicalExpression(
        operator: "AND",
        filters: {
          a!queryFilter(field: recordType!PRL Study Request.fields.assignedReviewer, operator: "=", value: local!me),
          a!queryFilter(field: recordType!PRL Study Request.fields.statusId, operator: "=", value: cons!PRL_STATUS_IN_SCIENTIFIC_REVIEW)
        }
      ),
      {}
    ),
    if(
      local!roles.isChair,
      a!queryLogicalExpression(
        operator: "AND",
        filters: a!queryFilter(
          field: recordType!PRL Study Request.fields.statusId,
          operator: "in",
          value: {cons!PRL_STATUS_IN_ETHICS_REVIEW, cons!PRL_STATUS_AWAITING_FINAL_APPROVAL}
        )
      ),
      {}
    )
  },

  {
    a!richTextDisplayField(
      labelPosition: "COLLAPSED",
      value: {
        a!richTextItem(text: "Hi " & user(local!me, "firstName") & "! ", size: "MEDIUM_PLUS", style: "STRONG"),
        char(10),
        a!richTextItem(
          text: "Here's what's waiting for you or your team. Open the task itself from your Tasks inbox.",
          color: "SECONDARY"
        )
      }
    ),
    a!cardLayout(
      showWhen: length(local!conditions) = 0,
      contents: a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: "You don't have a PRL reviewer or researcher role, so there's nothing in your queue."
      )
    ),
    a!gridField(
      label: "Waiting for you",
      showWhen: length(local!conditions) > 0,
      emptyGridMessage: "🎉 Nothing waiting. All caught up!",
      data: a!recordData(
        recordType: recordType!PRL Study Request,
        filters: a!queryLogicalExpression(
          operator: "OR",
          logicalExpressions: local!conditions
        )
      ),
      initialSorts: a!sortInfo(field: recordType!PRL Study Request.fields.submittedOn, ascending: true),
      pageSize: 10,
      columns: {
        a!gridColumn(
          label: "Request #",
          sortField: recordType!PRL Study Request.fields.requestNumber,
          value: a!linkField(
            links: a!recordLink(
              label: fv!row[recordType!PRL Study Request.fields.requestNumber],
              recordType: recordType!PRL Study Request,
              identifier: fv!identifier
            )
          )
        ),
        a!gridColumn(label: "Title", sortField: recordType!PRL Study Request.fields.studyTitle, value: fv!row[recordType!PRL Study Request.fields.studyTitle]),
        a!gridColumn(label: "Status", value: rule!PRL_StatusTag(statusId: fv!row[recordType!PRL Study Request.fields.statusId])),
        a!gridColumn(label: "Risk", sortField: recordType!PRL Study Request.fields.riskLevel, value: fv!row[recordType!PRL Study Request.fields.riskLevel]),
        a!gridColumn(
          label: "Waiting since",
          sortField: recordType!PRL Study Request.fields.submittedOn,
          value: text(fv!row[recordType!PRL Study Request.fields.submittedOn], "mmm d, yyyy")
        )
      }
    )
  }
)
