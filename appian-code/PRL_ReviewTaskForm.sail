/* =====================================================================
   PRL_ReviewTaskForm  (Interface)
   ONE form reused by every reviewer: Screening, Scientific Review,
   Ethics Review and Final Approval. The "stage" input changes the choices.

   Rule inputs (create in the Rule Inputs panel):
     request    Record Type -> PRL Study Request
     stage      Text
     decision   Text
     comments   Text
     actor      User
     reviewer   User
   ===================================================================== */
a!localVariables(
  local!choices: rule!PRL_GetDecisionChoices(stage: ri!stage),
  local!needsComment: contains({"Return for Changes", "Do Not Recommend", "Reject"}, tostring(ri!decision)),
  local!needsReviewer: and(ri!stage = "Screening", tostring(ri!decision) = "Pass"),
  local!yesNo: a!forEach(
    items: {ri!request[recordType!PRL Study Request.fields.involvesMinors], ri!request[recordType!PRL Study Request.fields.usesPersonalData]},
    expression: if(a!defaultValue(fv!item, false), "Yes", "No")
  ),

  a!formLayout(
    label: ri!stage & ": " & ri!request[recordType!PRL Study Request.fields.requestNumber],
    instructions: ri!request[recordType!PRL Study Request.fields.studyTitle],
    contents: {

      /* ---------- The request (read-only) ---------- */
      a!sectionLayout(
        label: "The request",
        contents: {
          a!columnsLayout(
            columns: {
              a!columnLayout(
                contents: {
                  a!textField(label: "Department", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.department]),
                  a!textField(label: "Study type", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.studyType]),
                  a!textField(label: "Funding", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.fundingSource]),
                  a!textField(
                    label: "Estimated budget",
                    readOnly: true,
                    value: dollar(ri!request[recordType!PRL Study Request.fields.estimatedBudget])
                  )
                }
              ),
              a!columnLayout(
                contents: {
                  a!textField(label: "Risk level", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.riskLevel]),
                  a!textField(label: "Participants", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.participantCount]),
                  a!textField(label: "Under-18s?", readOnly: true, value: local!yesNo[1]),
                  a!textField(label: "Personal data?", readOnly: true, value: local!yesNo[2])
                }
              ),
              a!columnLayout(
                contents: {
                  a!textField(
                    label: "Submitted by",
                    readOnly: true,
                    value: if(
                      a!isNullOrEmpty(ri!request[recordType!PRL Study Request.fields.submittedBy]),
                      "",
                      user(ri!request[recordType!PRL Study Request.fields.submittedBy], "firstName") & " " & user(ri!request[recordType!PRL Study Request.fields.submittedBy], "lastName")
                    )
                  ),
                  a!dateField(label: "Proposed start", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.proposedStartDate]),
                  a!dateField(label: "Proposed end", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.proposedEndDate])
                }
              )
            }
          ),
          a!paragraphField(label: "Summary", readOnly: true, value: ri!request[recordType!PRL Study Request.fields.studySummary])
        }
      ),

      /* ---------- Earlier reviewer notes ---------- */
      a!sectionLayout(
        label: "Earlier reviewer notes",
        isCollapsible: true,
        contents: {
          a!gridField(
            emptyGridMessage: "No reviews yet. You're the first!",
            data: a!recordData(
              recordType: recordType!PRL Review Decision,
              filters: a!queryFilter(
                field: recordType!PRL Review Decision.fields.studyRequestId,
                operator: "=",
                value: ri!request[recordType!PRL Study Request.fields.id]
              )
            ),
            initialSorts: a!sortInfo(field: recordType!PRL Review Decision.fields.decidedOn, ascending: true),
            pageSize: 10,
            columns: {
              a!gridColumn(label: "Stage", value: fv!row[recordType!PRL Review Decision.fields.reviewStage]),
              a!gridColumn(label: "Decision", value: fv!row[recordType!PRL Review Decision.fields.decision]),
              a!gridColumn(label: "Comments", value: fv!row[recordType!PRL Review Decision.fields.comments]),
              a!gridColumn(label: "By", value: fv!row[recordType!PRL Review Decision.fields.decidedBy]),
              a!gridColumn(label: "When", value: fv!row[recordType!PRL Review Decision.fields.decidedOn])
            }
          )
        }
      ),

      /* ---------- Your decision ---------- */
      a!sectionLayout(
        label: "Your decision",
        contents: {
          a!radioButtonField(
            label: "Decision",
            choiceLabels: local!choices,
            choiceValues: local!choices,
            choiceLayout: "COMPACT",
            value: ri!decision,
            saveInto: {
              ri!decision,
              /* Clear the reviewer if they switch away from "Pass" */
              a!save(ri!reviewer, if(and(ri!stage = "Screening", save!value = "Pass"), ri!reviewer, null))
            },
            required: true
          ),
          a!pickerFieldUsers(
            label: "Who should do the scientific review?",
            instructions: "Only members of PRL Scientific Reviewers are shown.",
            groupFilter: cons!PRL_GROUP_SCIENTIFIC_REVIEWERS,
            maxSelections: 1,
            value: ri!reviewer,
            saveInto: ri!reviewer,
            required: local!needsReviewer,
            showWhen: local!needsReviewer
          ),
          a!paragraphField(
            label: "Comments",
            instructions: if(
              local!needsComment,
              "Required: please explain your decision so the researcher knows what to do.",
              "Optional."
            ),
            value: ri!comments,
            saveInto: ri!comments,
            required: local!needsComment,
            characterLimit: 4000,
            height: "MEDIUM"
          )
        }
      )
    },

    buttons: a!buttonLayout(
      primaryButtons: {
        a!buttonWidget(
          label: "Submit decision",
          style: "SOLID",
          submit: true,
          loadingIndicator: true,
          /* Remember WHO clicked, for the audit history */
          saveInto: a!save(ri!actor, loggedInUser())
        )
      }
    )
  )
)
