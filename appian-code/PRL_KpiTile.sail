/* =====================================================================
   PRL_KpiTile  (Interface)  - one big-number tile for the dashboard
   Rule inputs:  label (Text), value (Text), caption (Text)
   Test: label "Approved", value "3", caption "decided yes"
   ===================================================================== */
a!cardLayout(
  padding: "STANDARD",
  height: "AUTO",
  contents: a!richTextDisplayField(
    labelPosition: "COLLAPSED",
    value: {
      a!richTextItem(text: ri!label, color: "SECONDARY", size: "SMALL", style: "STRONG"),
      char(10),
      a!richTextItem(text: ri!value, size: "LARGE", style: "STRONG"),
      char(10),
      a!richTextItem(text: ri!caption, color: "SECONDARY", size: "SMALL")
    }
  )
)
