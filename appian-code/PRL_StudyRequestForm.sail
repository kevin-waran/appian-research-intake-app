/* =====================================================================
   PRL_StudyRequestForm  (Interface)
   Intake form used to submit (and resubmit) a study request.

   Rule inputs (create these first, in the Rule Inputs panel):
     record   Type: Record Type -> PRL Study Request
     cancel   Type: Boolean

   Fields that are NOT on this form (status, request number, submittedBy,
   submittedOn, assigned reviewer) are set by the approval workflow (docs/03-approval-workflow.md).
   ===================================================================== */
a!localVariables(
  local!confirmed: false,
  local!route: rule!PRL_GetApprovalRoute(riskLevel: ri!record[recordType!PRL Study Request.fields.riskLevel]),

  a!formLayout(
    label: if(
      a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.id]),
      "New Study Request",
      "Update and resubmit: " & ri!record[recordType!PRL Study Request.fields.requestNumber]
    ),
    instructions: "Pinecone Research Lab (fictional). Fields marked with * are required.",
    contents: {

      /* ---------- 1. About the study ---------- */
      a!sectionLayout(
        label: "1. About the study",
        contents: {
          a!textField(
            label: "Study title",
            value: ri!record[recordType!PRL Study Request.fields.studyTitle],
            saveInto: ri!record[recordType!PRL Study Request.fields.studyTitle],
            required: true,
            characterLimit: 255
          ),
          a!paragraphField(
            label: "Short summary",
            instructions: "In plain language: what will you do, and why? At least " & cons!PRL_SUMMARY_MIN_LENGTH & " characters.",
            value: ri!record[recordType!PRL Study Request.fields.studySummary],
            saveInto: ri!record[recordType!PRL Study Request.fields.studySummary],
            required: true,
            characterLimit: 4000,
            height: "MEDIUM",
            validations: if(
              a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.studySummary]),
              null,
              if(
                len(ri!record[recordType!PRL Study Request.fields.studySummary]) < cons!PRL_SUMMARY_MIN_LENGTH,
                "Please write at least " & cons!PRL_SUMMARY_MIN_LENGTH & " characters (you have " & len(ri!record[recordType!PRL Study Request.fields.studySummary]) & ").",
                null
              )
            )
          ),
          a!columnsLayout(
            columns: {
              a!columnLayout(
                contents: {
                  a!dropdownField(
                    label: "Department",
                    placeholder: "Choose a department",
                    choiceLabels: cons!PRL_DEPARTMENTS,
                    choiceValues: cons!PRL_DEPARTMENTS,
                    value: ri!record[recordType!PRL Study Request.fields.department],
                    saveInto: ri!record[recordType!PRL Study Request.fields.department],
                    required: true
                  ),
                  a!dropdownField(
                    label: "Study type",
                    placeholder: "Choose a study type",
                    choiceLabels: cons!PRL_STUDY_TYPES,
                    choiceValues: cons!PRL_STUDY_TYPES,
                    value: ri!record[recordType!PRL Study Request.fields.studyType],
                    saveInto: ri!record[recordType!PRL Study Request.fields.studyType],
                    required: true
                  )
                }
              ),
              a!columnLayout(
                contents: {
                  a!dropdownField(
                    label: "Funding source",
                    placeholder: "Choose a funding source",
                    choiceLabels: cons!PRL_FUNDING_SOURCES,
                    choiceValues: cons!PRL_FUNDING_SOURCES,
                    value: ri!record[recordType!PRL Study Request.fields.fundingSource],
                    saveInto: ri!record[recordType!PRL Study Request.fields.fundingSource],
                    required: true
                  ),
                  a!floatingPointField(
                    label: "Estimated budget ($)",
                    value: ri!record[recordType!PRL Study Request.fields.estimatedBudget],
                    saveInto: ri!record[recordType!PRL Study Request.fields.estimatedBudget],
                    required: true,
                    validations: if(
                      a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.estimatedBudget]),
                      null,
                      if(ri!record[recordType!PRL Study Request.fields.estimatedBudget] < 0, "Budget can't be negative.", null)
                    )
                  )
                }
              )
            }
          )
        }
      ),

      /* ---------- 2. Participants and risk ---------- */
      a!sectionLayout(
        label: "2. Participants and risk",
        contents: {
          a!columnsLayout(
            columns: {
              a!columnLayout(
                contents: {
                  a!integerField(
                    label: "Number of participants",
                    instructions: "For a data-only review, use the number of records.",
                    value: ri!record[recordType!PRL Study Request.fields.participantCount],
                    saveInto: ri!record[recordType!PRL Study Request.fields.participantCount],
                    required: true,
                    validations: if(
                      a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.participantCount]),
                      null,
                      if(
                        ri!record[recordType!PRL Study Request.fields.participantCount] < 1,
                        "Must be at least 1.",
                        if(ri!record[recordType!PRL Study Request.fields.participantCount] > 100000, "That's more than 100,000. Please check the number.", null)
                      )
                    )
                  ),
                  a!radioButtonField(
                    label: "Will anyone under 18 take part?",
                    choiceLabels: {"Yes", "No"},
                    choiceValues: {true, false},
                    choiceLayout: "COMPACT",
                    value: ri!record[recordType!PRL Study Request.fields.involvesMinors],
                    saveInto: ri!record[recordType!PRL Study Request.fields.involvesMinors],
                    required: true
                  ),
                  a!radioButtonField(
                    label: "Will you collect personal data (names, health info, etc.)?",
                    choiceLabels: {"Yes", "No"},
                    choiceValues: {true, false},
                    choiceLayout: "COMPACT",
                    value: ri!record[recordType!PRL Study Request.fields.usesPersonalData],
                    saveInto: ri!record[recordType!PRL Study Request.fields.usesPersonalData],
                    required: true
                  )
                }
              ),
              a!columnLayout(
                contents: {
                  a!radioButtonField(
                    label: "Risk level",
                    instructions: "High risk adds an extra Ethics Review step.",
                    choiceLabels: cons!PRL_RISK_LEVELS,
                    choiceValues: cons!PRL_RISK_LEVELS,
                    choiceLayout: "COMPACT",
                    value: ri!record[recordType!PRL Study Request.fields.riskLevel],
                    saveInto: ri!record[recordType!PRL Study Request.fields.riskLevel],
                    required: true,
                    validations: {
                      if(
                        and(a!defaultValue(ri!record[recordType!PRL Study Request.fields.involvesMinors], false), tostring(ri!record[recordType!PRL Study Request.fields.riskLevel]) = "Low"),
                        "Studies with people under 18 can't be Low risk. Choose Medium or High.",
                        null
                      ),
                      if(
                        and(tostring(ri!record[recordType!PRL Study Request.fields.studyType]) = "Clinical Trial", tostring(ri!record[recordType!PRL Study Request.fields.riskLevel]) = "Low"),
                        "Clinical trials can't be Low risk. Choose Medium or High.",
                        null
                      )
                    }
                  ),
                  /* Live preview of the route this request will take */
                  a!cardLayout(
                    style: "INFO",
                    padding: "STANDARD",
                    contents: {
                      a!richTextDisplayField(
                        labelPosition: "COLLAPSED",
                        value: {
                          a!richTextItem(text: "What happens after you submit", style: "STRONG"),
                          a!richTextNumberedList(
                            items: a!forEach(items: local!route, expression: a!richTextListItem(text: fv!item))
                          )
                        }
                      )
                    }
                  )
                }
              )
            }
          )
        }
      ),

      /* ---------- 3. Timeline ---------- */
      a!sectionLayout(
        label: "3. Timeline",
        contents: {
          a!columnsLayout(
            columns: {
              a!columnLayout(
                contents: {
                  a!dateField(
                    label: "Proposed start date",
                    instructions: "At least " & cons!PRL_MIN_LEAD_DAYS & " days from today, so reviewers have time.",
                    value: ri!record[recordType!PRL Study Request.fields.proposedStartDate],
                    saveInto: ri!record[recordType!PRL Study Request.fields.proposedStartDate],
                    required: true,
                    validations: if(
                      a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.proposedStartDate]),
                      null,
                      if(
                        ri!record[recordType!PRL Study Request.fields.proposedStartDate] < today() + cons!PRL_MIN_LEAD_DAYS,
                        "Start date must be on or after " & text(today() + cons!PRL_MIN_LEAD_DAYS, "mmm d, yyyy") & ".",
                        null
                      )
                    )
                  )
                }
              ),
              a!columnLayout(
                contents: {
                  a!dateField(
                    label: "Proposed end date",
                    value: ri!record[recordType!PRL Study Request.fields.proposedEndDate],
                    saveInto: ri!record[recordType!PRL Study Request.fields.proposedEndDate],
                    required: true,
                    validations: if(
                      or(a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.proposedStartDate]), a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.proposedEndDate])),
                      null,
                      if(
                        ri!record[recordType!PRL Study Request.fields.proposedEndDate] <= ri!record[recordType!PRL Study Request.fields.proposedStartDate],
                        "End date must be after the start date.",
                        null
                      )
                    )
                  )
                }
              )
            }
          )
        }
      ),

      /* ---------- 4. Confirm ---------- */
      a!sectionLayout(
        label: "4. Confirm",
        contents: {
          a!checkboxField(
            label: "Confirmation",
            labelPosition: "COLLAPSED",
            choiceLabels: {"I confirm this information is accurate and complete."},
            choiceValues: {true},
            value: if(local!confirmed, true, null),
            saveInto: a!save(local!confirmed, a!isNotNullOrEmpty(save!value)),
            required: true,
            requiredMessage: "Please tick the box to confirm."
          )
        }
      )
    },

    buttons: a!buttonLayout(
      primaryButtons: {
        a!buttonWidget(
          label: "Submit request",
          style: "SOLID",
          submit: true,
          loadingIndicator: true
        )
      },
      secondaryButtons: {
        a!buttonWidget(
          /* New request: "Cancel".  Returned request in the resubmission task: "Withdraw request" */
          label: if(a!isNullOrEmpty(ri!record[recordType!PRL Study Request.fields.id]), "Cancel", "Withdraw request"),
          style: "LINK",
          value: true,
          saveInto: ri!cancel,
          submit: true,
          validate: false
        )
      }
    )
  )
)
