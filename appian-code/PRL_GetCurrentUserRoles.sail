/* =====================================================================
   PRL_GetCurrentUserRoles  (Expression Rule)  - current user's PRL roles
   No rule inputs. Returns true/false for each PRL role of the person
   looking at the screen. Use it to show/hide buttons and pages.
   Example:  rule!PRL_GetCurrentUserRoles().isAdmin
   ===================================================================== */
a!localVariables(
  local!me: loggedInUser(),
  a!map(
    isAdmin:       a!isUserMemberOfGroup(username: local!me, groups: cons!PRL_GROUP_ADMINISTRATORS),
    isResearcher:  a!isUserMemberOfGroup(username: local!me, groups: cons!PRL_GROUP_RESEARCHERS),
    isCoordinator: a!isUserMemberOfGroup(username: local!me, groups: cons!PRL_GROUP_INTAKE_COORDINATORS),
    isReviewer:    a!isUserMemberOfGroup(username: local!me, groups: cons!PRL_GROUP_SCIENTIFIC_REVIEWERS),
    isChair:       a!isUserMemberOfGroup(username: local!me, groups: cons!PRL_GROUP_ETHICS_CHAIRS)
  )
)
