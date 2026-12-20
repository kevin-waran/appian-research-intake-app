/* =====================================================================
   PRL_AccessCheck  (Interface)  - "What can I see?" test page
   Shows who you are, which PRL roles you have, and how many records
   the security rules let you see. Log in as different test users and
   compare with the expected counts in docs/05-security.md (section 5.7).
   No rule inputs.
   ===================================================================== */
a!localVariables(
  local!roles: rule!PRL_GetCurrentUserRoles(),
  local!roleNames: {"Administrator", "Researcher", "Intake Coordinator", "Scientific Reviewer", "Ethics Chair"},
  local!roleFlags: {
    local!roles.isAdmin,
    local!roles.isResearcher,
    local!roles.isCoordinator,
    local!roles.isReviewer,
    local!roles.isChair
  },
  local!myRoles: index(local!roleNames, where(local!roleFlags), {}),

  local!requestCount: a!queryRecordType(
    recordType: recordType!PRL Study Request,
    fields: recordType!PRL Study Request.fields.id,
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!decisionCount: a!queryRecordType(
    recordType: recordType!PRL Review Decision,
    fields: recordType!PRL Review Decision.fields.id,
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!eventCount: a!queryRecordType(
    recordType: recordType!PRL Audit Event,
    fields: recordType!PRL Audit Event.fields.id,
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,

  a!sectionLayout(
    label: "Access check: what can I see?",
    contents: {
      a!richTextDisplayField(
        labelPosition: "COLLAPSED",
        value: {
          "Logged in as ",
          a!richTextItem(text: rule!PRL_GetUserName(user: loggedInUser()), style: "STRONG"),
          " (" & loggedInUser() & ")"
        }
      ),
      a!tagField(
        label: "My PRL roles",
        tags: a!forEach(
          items: local!myRoles,
          expression: a!tagItem(text: fv!item, backgroundColor: "#1D4ED8", textColor: "#FFFFFF")
        ),
        showWhen: length(local!myRoles) > 0
      ),
      a!cardLayout(
        style: "WARN",
        showWhen: length(local!myRoles) = 0,
        contents: a!richTextDisplayField(
          labelPosition: "COLLAPSED",
          value: "You are not in any PRL group, so you should see 0 records below."
        )
      ),
      a!columnsLayout(
        columns: {
          a!columnLayout(
            contents: a!cardLayout(
              contents: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                align: "CENTER",
                value: {
                  a!richTextItem(text: local!requestCount, size: "LARGE", style: "STRONG"),
                  char(10),
                  "Study requests I can see"
                }
              )
            )
          ),
          a!columnLayout(
            contents: a!cardLayout(
              contents: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                align: "CENTER",
                value: {
                  a!richTextItem(text: local!decisionCount, size: "LARGE", style: "STRONG"),
                  char(10),
                  "Reviewer notes I can see"
                }
              )
            )
          ),
          a!columnLayout(
            contents: a!cardLayout(
              contents: a!richTextDisplayField(
                labelPosition: "COLLAPSED",
                align: "CENTER",
                value: {
                  a!richTextItem(text: local!eventCount, size: "LARGE", style: "STRONG"),
                  char(10),
                  "Audit events I can see"
                }
              )
            )
          )
        }
      )
    }
  )
)
