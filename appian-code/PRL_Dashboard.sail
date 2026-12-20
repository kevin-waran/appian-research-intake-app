/* =====================================================================
   PRL_Dashboard  (Interface)  - the numbers and charts page
   No rule inputs.
   Every query and chart respects record-level security (docs/05-security.md):
   a researcher sees stats for THEIR requests; admins see everything.
   Charts: one colour, ranked bars with value labels, no pies.
   ===================================================================== */
a!localVariables(
  local!barColor: a!colorSchemeCustom(colors: {"#257de0"}),
  local!closedIds: {cons!PRL_STATUS_APPROVED, cons!PRL_STATUS_REJECTED, cons!PRL_STATUS_WITHDRAWN},

  local!total: a!queryRecordType(
    recordType: recordType!PRL Study Request,
    fields: recordType!PRL Study Request.fields.id,
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!inProgress: a!queryRecordType(
    recordType: recordType!PRL Study Request,
    fields: recordType!PRL Study Request.fields.id,
    filters: a!queryFilter(field: recordType!PRL Study Request.fields.statusId, operator: "not in", value: local!closedIds),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,
  local!approved: a!queryRecordType(
    recordType: recordType!PRL Study Request,
    fields: recordType!PRL Study Request.fields.id,
    filters: a!queryFilter(field: recordType!PRL Study Request.fields.statusId, operator: "=", value: cons!PRL_STATUS_APPROVED),
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1),
    fetchTotalCount: true
  ).totalCount,

  /* Average BUSINESS days from submitted to final decision */
  local!decided: a!queryRecordType(
    recordType: recordType!PRL Study Request,
    fields: {recordType!PRL Study Request.fields.submittedOn, recordType!PRL Study Request.fields.finalDecisionOn},
    filters: {
      a!queryFilter(field: recordType!PRL Study Request.fields.finalDecisionOn, operator: "not null"),
      a!queryFilter(field: recordType!PRL Study Request.fields.statusId, operator: "in", value: {cons!PRL_STATUS_APPROVED, cons!PRL_STATUS_REJECTED})
    },
    pagingInfo: a!pagingInfo(startIndex: 1, batchSize: 1000)
  ).data,
  local!avgDays: if(
    length(local!decided) = 0,
    "—",
    fixed(
      average(
        a!forEach(
          items: local!decided,
          expression: networkdays(
            todate(fv!item[recordType!PRL Study Request.fields.submittedOn]),
            todate(fv!item[recordType!PRL Study Request.fields.finalDecisionOn])
          )
        )
      ),
      1
    )
  ),

  {
    /* ---------- KPI tiles ---------- */
    a!columnsLayout(
      columns: {
        a!columnLayout(contents: rule!PRL_KpiTile(label: "TOTAL REQUESTS", value: local!total, caption: "that you can see")),
        a!columnLayout(contents: rule!PRL_KpiTile(label: "IN PROGRESS", value: local!inProgress, caption: "not yet decided")),
        a!columnLayout(contents: rule!PRL_KpiTile(label: "APPROVED", value: local!approved, caption: "ready to start")),
        a!columnLayout(contents: rule!PRL_KpiTile(label: "AVG. TIME TO DECISION", value: local!avgDays, caption: "business days, approved + rejected"))
      }
    ),

    /* ---------- Charts row 1 ---------- */
    a!columnsLayout(
      columns: {
        a!columnLayout(
          contents: a!barChartField(
            label: "Requests by status",
            data: recordType!PRL Study Request,
            config: a!barChartConfig(
              primaryGrouping: a!grouping(
                field: recordType!PRL Study Request.relationships.status.fields.statusName,
                alias: "status"
              ),
              measures: a!measure(
                function: "COUNT",
                field: recordType!PRL Study Request.fields.id,
                alias: "requests",
                label: "Requests"
              ),
              sort: a!sortInfo(field: "requests", ascending: false),
              dataLimit: 20
            ),
            colorScheme: local!barColor,
            showLegend: false,
            showDataLabels: true,
            showTooltips: true,
            height: "MEDIUM"
          )
        ),
        a!columnLayout(
          contents: a!barChartField(
            label: "Requests by department",
            data: recordType!PRL Study Request,
            config: a!barChartConfig(
              primaryGrouping: a!grouping(field: recordType!PRL Study Request.fields.department, alias: "department"),
              measures: a!measure(
                function: "COUNT",
                field: recordType!PRL Study Request.fields.id,
                alias: "requests",
                label: "Requests"
              ),
              sort: a!sortInfo(field: "requests", ascending: false),
              dataLimit: 20
            ),
            colorScheme: local!barColor,
            showLegend: false,
            showDataLabels: true,
            showTooltips: true,
            height: "MEDIUM"
          )
        )
      }
    ),

    /* ---------- Charts row 2 ---------- */
    a!columnsLayout(
      columns: {
        a!columnLayout(
          contents: a!barChartField(
            label: "Requests by risk level",
            data: recordType!PRL Study Request,
            config: a!barChartConfig(
              primaryGrouping: a!grouping(field: recordType!PRL Study Request.fields.riskLevel, alias: "risk"),
              measures: a!measure(
                function: "COUNT",
                field: recordType!PRL Study Request.fields.id,
                alias: "requests",
                label: "Requests"
              ),
              sort: a!sortInfo(field: "requests", ascending: false),
              dataLimit: 10
            ),
            colorScheme: local!barColor,
            showLegend: false,
            showDataLabels: true,
            showTooltips: true,
            height: "SHORT"
          )
        ),
        a!columnLayout(
          contents: a!columnChartField(
            label: "New requests per month",
            data: recordType!PRL Study Request,
            config: a!columnChartConfig(
              primaryGrouping: a!grouping(
                field: recordType!PRL Study Request.fields.submittedOn,
                interval: "MONTH_SHORT_TEXT",
                alias: "month"
              ),
              measures: a!measure(
                function: "COUNT",
                field: recordType!PRL Study Request.fields.id,
                alias: "requests",
                label: "Requests"
              ),
              showIntervalsWithNoData: true,
              dataLimit: 24
            ),
            colorScheme: local!barColor,
            showLegend: false,
            showDataLabels: true,
            showTooltips: true,
            height: "SHORT"
          )
        )
      }
    )
  }
)
