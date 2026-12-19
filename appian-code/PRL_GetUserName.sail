/* =====================================================================
   PRL_GetUserName  (Expression Rule)
   Turns a user into a friendly name, e.g. "Ria Researcher".
   Rule input:  user  (User)
   Test: user = loggedInUser() -> your first and last name
   ===================================================================== */
if(
  a!isNullOrEmpty(ri!user),
  "",
  user(ri!user, "firstName") & " " & user(ri!user, "lastName")
)
