/* =====================================================================
   PRL_DataLoader  -  loads FAKE Pinecone Research Lab sample data.
   Paste this into a new Interface. Click the 4 buttons ONCE each, in order.
   All people and studies here are made up.
   ===================================================================== */
a!localVariables(
  /* Users assigned to each role in the sample data. Defaults to the current user.
     After you create test users, you can swap in e.g. touser("ria.researcher"). */
  local!who: a!map(
    researcher: loggedInUser(),
    coordinator: loggedInUser(),
    reviewer: loggedInUser(),
    chair: loggedInUser()
  ),
  local!message: "Click the buttons in order: 1, 2, 3, 4. Click each one only once.",
  local!done: {},

  local!statuses: {
    a!map(statusName: "Submitted", sortOrder: 10, isClosed: false()),
    a!map(statusName: "Returned for Changes", sortOrder: 20, isClosed: false()),
    a!map(statusName: "In Scientific Review", sortOrder: 30, isClosed: false()),
    a!map(statusName: "In Ethics Review", sortOrder: 40, isClosed: false()),
    a!map(statusName: "Awaiting Final Approval", sortOrder: 50, isClosed: false()),
    a!map(statusName: "Approved", sortOrder: 60, isClosed: true()),
    a!map(statusName: "Rejected", sortOrder: 70, isClosed: true()),
    a!map(statusName: "Withdrawn", sortOrder: 80, isClosed: true())
  },

  local!requests: {
    a!map(requestNumber: "PRL-2026-0001", studyTitle: "Sleep Habits of Night-Shift Nurses", studySummary: "Anonymous survey on sleep length and quality among night-shift nursing staff.", department: "Public Health", studyType: "Survey", riskLevel: "Low", participantCount: 120, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Internal", estimatedBudget: 4500.00, proposedStartDate: date(2027, 2, 1), proposedEndDate: date(2027, 6, 30), statusId: 6, submittedBy: "researcher", submittedOn: datetime(2026, 10, 5, 10, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: datetime(2026, 10, 11, 19, 0, 0)),
    a!map(requestNumber: "PRL-2026-0002", studyTitle: "Step Counts and Mood in Office Workers", studySummary: "Volunteers wear a step counter for 8 weeks and log a daily mood score.", department: "Sports Medicine", studyType: "Observational", riskLevel: "Low", participantCount: 80, involvesMinors: false(), usesPersonalData: false(), fundingSource: "Foundation", estimatedBudget: 12000.00, proposedStartDate: date(2027, 3, 1), proposedEndDate: date(2027, 5, 31), statusId: 6, submittedBy: "researcher", submittedOn: datetime(2026, 10, 9, 11, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: datetime(2026, 10, 15, 20, 0, 0)),
    a!map(requestNumber: "PRL-2026-0003", studyTitle: "Teen Screen Time and Sleep Quality", studySummary: "Survey of teens (with parent consent) linking evening screen time to sleep quality.", department: "Pediatrics", studyType: "Survey", riskLevel: "Medium", participantCount: 200, involvesMinors: true(), usesPersonalData: true(), fundingSource: "Government Grant", estimatedBudget: 18000.00, proposedStartDate: date(2027, 4, 1), proposedEndDate: date(2027, 12, 31), statusId: 3, submittedBy: "researcher", submittedOn: datetime(2026, 10, 13, 12, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0004", studyTitle: "Tolerance Study of Compound PX-14", studySummary: "Small dose-escalation study of a fictional compound, PX-14, in adult volunteers.", department: "Oncology", studyType: "Clinical Trial", riskLevel: "High", participantCount: 40, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Industry Sponsor", estimatedBudget: 250000.00, proposedStartDate: date(2027, 6, 1), proposedEndDate: date(2028, 5, 31), statusId: 4, submittedBy: "researcher", submittedOn: datetime(2026, 10, 17, 13, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0005", studyTitle: "Heart Rate Variability During Meditation", studySummary: "Measures heart rate variability before and after a guided 20-minute meditation.", department: "Cardiology", studyType: "Observational", riskLevel: "Low", participantCount: 60, involvesMinors: false(), usesPersonalData: false(), fundingSource: "Internal", estimatedBudget: 6000.00, proposedStartDate: date(2027, 2, 15), proposedEndDate: date(2027, 4, 30), statusId: 5, submittedBy: "researcher", submittedOn: datetime(2026, 10, 21, 9, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0006", studyTitle: "Retrospective Review of Headache Clinic Visits", studySummary: "Looks back at de-identified clinic visit records to find common headache triggers.", department: "Neurology", studyType: "Data-Only Review", riskLevel: "Medium", participantCount: 1500, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Internal", estimatedBudget: 3000.00, proposedStartDate: date(2027, 1, 15), proposedEndDate: date(2027, 3, 31), statusId: 1, submittedBy: "researcher", submittedOn: datetime(2026, 10, 25, 10, 0, 0), assignedReviewer: null, finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0007", studyTitle: "Childhood Asthma Inhaler Coaching", studySummary: "Tests whether short coaching sessions improve how children use their inhalers.", department: "Pediatrics", studyType: "Clinical Trial", riskLevel: "High", participantCount: 90, involvesMinors: true(), usesPersonalData: true(), fundingSource: "Government Grant", estimatedBudget: 95000.00, proposedStartDate: date(2027, 5, 1), proposedEndDate: date(2028, 4, 30), statusId: 2, submittedBy: "researcher", submittedOn: datetime(2026, 10, 29, 11, 0, 0), assignedReviewer: null, finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0008", studyTitle: "Commute Type and Blood Pressure", studySummary: "Compares blood pressure of people who walk, cycle, drive or take transit to work.", department: "Public Health", studyType: "Observational", riskLevel: "Low", participantCount: 300, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Foundation", estimatedBudget: 22000.00, proposedStartDate: date(2027, 3, 1), proposedEndDate: date(2027, 11, 30), statusId: 7, submittedBy: "researcher", submittedOn: datetime(2026, 11, 2, 12, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: datetime(2026, 11, 8, 21, 0, 0)),
    a!map(requestNumber: "PRL-2026-0009", studyTitle: "Memory Games for Older Adults", studySummary: "Randomized study of daily tablet memory games for adults aged 65 and over.", department: "Neurology", studyType: "Clinical Trial", riskLevel: "Medium", participantCount: 150, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Foundation", estimatedBudget: 40000.00, proposedStartDate: date(2027, 4, 1), proposedEndDate: date(2028, 3, 31), statusId: 3, submittedBy: "researcher", submittedOn: datetime(2026, 11, 6, 13, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0010", studyTitle: "Cold-Water Recovery for Runners", studySummary: "Compares cold-water soaks with rest for muscle soreness after long runs.", department: "Sports Medicine", studyType: "Clinical Trial", riskLevel: "Medium", participantCount: 45, involvesMinors: false(), usesPersonalData: false(), fundingSource: "Internal", estimatedBudget: 8000.00, proposedStartDate: date(2027, 5, 15), proposedEndDate: date(2027, 8, 31), statusId: 1, submittedBy: "researcher", submittedOn: datetime(2026, 11, 10, 9, 0, 0), assignedReviewer: null, finalDecisionOn: null),
    a!map(requestNumber: "PRL-2026-0011", studyTitle: "Wearable ECG Patch Comfort Study", studySummary: "Volunteers rate the comfort of a fictional ECG patch worn for 7 days.", department: "Cardiology", studyType: "Observational", riskLevel: "Medium", participantCount: 70, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Industry Sponsor", estimatedBudget: 30000.00, proposedStartDate: date(2027, 3, 1), proposedEndDate: date(2027, 6, 30), statusId: 8, submittedBy: "researcher", submittedOn: datetime(2026, 11, 14, 10, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: datetime(2026, 11, 18, 16, 0, 0)),
    a!map(requestNumber: "PRL-2026-0012", studyTitle: "Return-to-Work Survey for Cancer Survivors", studySummary: "Survey about the supports that helped survivors return to work.", department: "Oncology", studyType: "Survey", riskLevel: "Low", participantCount: 250, involvesMinors: false(), usesPersonalData: true(), fundingSource: "Government Grant", estimatedBudget: 15000.00, proposedStartDate: date(2027, 2, 1), proposedEndDate: date(2027, 9, 30), statusId: 6, submittedBy: "researcher", submittedOn: datetime(2026, 11, 18, 11, 0, 0), assignedReviewer: "reviewer", finalDecisionOn: datetime(2026, 11, 24, 20, 0, 0))
  },

  local!decisions: {
    a!map(studyRequestId: 1, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 10, 7, 13, 0, 0)),
    a!map(studyRequestId: 1, reviewStage: "Scientific Review", decision: "Recommend", comments: "Design is sound and the sample size is reasonable.", decidedBy: "reviewer", decidedOn: datetime(2026, 10, 9, 16, 0, 0)),
    a!map(studyRequestId: 1, reviewStage: "Final Approval", decision: "Approve", comments: "Approved. Annual check-in required.", decidedBy: "chair", decidedOn: datetime(2026, 10, 11, 19, 0, 0)),
    a!map(studyRequestId: 2, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 10, 11, 14, 0, 0)),
    a!map(studyRequestId: 2, reviewStage: "Scientific Review", decision: "Recommend", comments: "Design is sound and the sample size is reasonable.", decidedBy: "reviewer", decidedOn: datetime(2026, 10, 13, 17, 0, 0)),
    a!map(studyRequestId: 2, reviewStage: "Final Approval", decision: "Approve", comments: "Approved. Annual check-in required.", decidedBy: "chair", decidedOn: datetime(2026, 10, 15, 20, 0, 0)),
    a!map(studyRequestId: 3, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 10, 15, 15, 0, 0)),
    a!map(studyRequestId: 4, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 10, 19, 16, 0, 0)),
    a!map(studyRequestId: 4, reviewStage: "Scientific Review", decision: "Recommend", comments: "Design is sound and the sample size is reasonable.", decidedBy: "reviewer", decidedOn: datetime(2026, 10, 21, 19, 0, 0)),
    a!map(studyRequestId: 5, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 10, 23, 12, 0, 0)),
    a!map(studyRequestId: 5, reviewStage: "Scientific Review", decision: "Recommend", comments: "Design is sound and the sample size is reasonable.", decidedBy: "reviewer", decidedOn: datetime(2026, 10, 25, 15, 0, 0)),
    a!map(studyRequestId: 7, reviewStage: "Screening", decision: "Return for Changes", comments: "Please add the parent consent form and a data storage plan.", decidedBy: "coordinator", decidedOn: datetime(2026, 10, 31, 14, 0, 0)),
    a!map(studyRequestId: 8, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 11, 4, 15, 0, 0)),
    a!map(studyRequestId: 8, reviewStage: "Scientific Review", decision: "Do Not Recommend", comments: "No control group; results would be hard to interpret.", decidedBy: "reviewer", decidedOn: datetime(2026, 11, 6, 18, 0, 0)),
    a!map(studyRequestId: 8, reviewStage: "Final Approval", decision: "Reject", comments: "Rejected based on the scientific review. Researcher may resubmit with a revised design.", decidedBy: "chair", decidedOn: datetime(2026, 11, 8, 21, 0, 0)),
    a!map(studyRequestId: 9, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 11, 8, 16, 0, 0)),
    a!map(studyRequestId: 11, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 11, 16, 13, 0, 0)),
    a!map(studyRequestId: 12, reviewStage: "Screening", decision: "Pass", comments: "All required sections are complete.", decidedBy: "coordinator", decidedOn: datetime(2026, 11, 20, 14, 0, 0)),
    a!map(studyRequestId: 12, reviewStage: "Scientific Review", decision: "Recommend", comments: "Design is sound and the sample size is reasonable.", decidedBy: "reviewer", decidedOn: datetime(2026, 11, 22, 17, 0, 0)),
    a!map(studyRequestId: 12, reviewStage: "Final Approval", decision: "Approve", comments: "Approved. Annual check-in required.", decidedBy: "chair", decidedOn: datetime(2026, 11, 24, 20, 0, 0))
  },

  local!events: {
    a!map(studyRequestId: 1, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 5, 10, 0, 0)),
    a!map(studyRequestId: 1, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 10, 7, 13, 0, 0)),
    a!map(studyRequestId: 1, eventType: "Decision Recorded", oldStatus: "In Scientific Review", newStatus: "Awaiting Final Approval", eventDetails: "Scientific Review: Recommend.", performedBy: "reviewer", performedOn: datetime(2026, 10, 9, 16, 0, 0)),
    a!map(studyRequestId: 1, eventType: "Decision Recorded", oldStatus: "Awaiting Final Approval", newStatus: "Approved", eventDetails: "Final Approval: Approve.", performedBy: "chair", performedOn: datetime(2026, 10, 11, 19, 0, 0)),
    a!map(studyRequestId: 2, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 9, 11, 0, 0)),
    a!map(studyRequestId: 2, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 10, 11, 14, 0, 0)),
    a!map(studyRequestId: 2, eventType: "Decision Recorded", oldStatus: "In Scientific Review", newStatus: "Awaiting Final Approval", eventDetails: "Scientific Review: Recommend.", performedBy: "reviewer", performedOn: datetime(2026, 10, 13, 17, 0, 0)),
    a!map(studyRequestId: 2, eventType: "Decision Recorded", oldStatus: "Awaiting Final Approval", newStatus: "Approved", eventDetails: "Final Approval: Approve.", performedBy: "chair", performedOn: datetime(2026, 10, 15, 20, 0, 0)),
    a!map(studyRequestId: 3, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 13, 12, 0, 0)),
    a!map(studyRequestId: 3, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 10, 15, 15, 0, 0)),
    a!map(studyRequestId: 4, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 17, 13, 0, 0)),
    a!map(studyRequestId: 4, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 10, 19, 16, 0, 0)),
    a!map(studyRequestId: 4, eventType: "Decision Recorded", oldStatus: "In Scientific Review", newStatus: "In Ethics Review", eventDetails: "Scientific Review: Recommend.", performedBy: "reviewer", performedOn: datetime(2026, 10, 21, 19, 0, 0)),
    a!map(studyRequestId: 5, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 21, 9, 0, 0)),
    a!map(studyRequestId: 5, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 10, 23, 12, 0, 0)),
    a!map(studyRequestId: 5, eventType: "Decision Recorded", oldStatus: "In Scientific Review", newStatus: "Awaiting Final Approval", eventDetails: "Scientific Review: Recommend.", performedBy: "reviewer", performedOn: datetime(2026, 10, 25, 15, 0, 0)),
    a!map(studyRequestId: 6, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 25, 10, 0, 0)),
    a!map(studyRequestId: 7, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 10, 29, 11, 0, 0)),
    a!map(studyRequestId: 7, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "Returned for Changes", eventDetails: "Screening: Return for Changes.", performedBy: "coordinator", performedOn: datetime(2026, 10, 31, 14, 0, 0)),
    a!map(studyRequestId: 8, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 11, 2, 12, 0, 0)),
    a!map(studyRequestId: 8, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 11, 4, 15, 0, 0)),
    a!map(studyRequestId: 8, eventType: "Decision Recorded", oldStatus: "In Scientific Review", newStatus: "Awaiting Final Approval", eventDetails: "Scientific Review: Do Not Recommend.", performedBy: "reviewer", performedOn: datetime(2026, 11, 6, 18, 0, 0)),
    a!map(studyRequestId: 8, eventType: "Decision Recorded", oldStatus: "Awaiting Final Approval", newStatus: "Rejected", eventDetails: "Final Approval: Reject.", performedBy: "chair", performedOn: datetime(2026, 11, 8, 21, 0, 0)),
    a!map(studyRequestId: 9, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 11, 6, 13, 0, 0)),
    a!map(studyRequestId: 9, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 11, 8, 16, 0, 0)),
    a!map(studyRequestId: 10, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 11, 10, 9, 0, 0)),
    a!map(studyRequestId: 11, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 11, 14, 10, 0, 0)),
    a!map(studyRequestId: 11, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 11, 16, 13, 0, 0)),
    a!map(studyRequestId: 11, eventType: "Withdrawn", oldStatus: "In Scientific Review", newStatus: "Withdrawn", eventDetails: "Researcher withdrew the request (sponsor changed plans).", performedBy: "researcher", performedOn: datetime(2026, 11, 18, 16, 0, 0)),
    a!map(studyRequestId: 12, eventType: "Submitted", oldStatus: "", newStatus: "Submitted", eventDetails: "Request submitted by researcher.", performedBy: "researcher", performedOn: datetime(2026, 11, 18, 11, 0, 0)),
    a!map(studyRequestId: 12, eventType: "Decision Recorded", oldStatus: "Submitted", newStatus: "In Scientific Review", eventDetails: "Screening: Pass.", performedBy: "coordinator", performedOn: datetime(2026, 11, 20, 14, 0, 0)),
    a!map(studyRequestId: 12, eventType: "Decision Recorded", oldStatus: "In Scientific Review", newStatus: "Awaiting Final Approval", eventDetails: "Scientific Review: Recommend.", performedBy: "reviewer", performedOn: datetime(2026, 11, 22, 17, 0, 0)),
    a!map(studyRequestId: 12, eventType: "Decision Recorded", oldStatus: "Awaiting Final Approval", newStatus: "Approved", eventDetails: "Final Approval: Approve.", performedBy: "chair", performedOn: datetime(2026, 11, 24, 20, 0, 0))
  },

  a!sectionLayout(
    label: "Pinecone Research Lab - fake data loader",
    contents: {
      a!richTextDisplayField(value: a!richTextItem(text: local!message, style: "STRONG")),
      a!buttonArrayLayout(
        align: "START",
        buttons: {
          a!buttonWidget(
            label: "1. Load statuses",
            style: "OUTLINE",
            disabled: contains(local!done, 1),
            saveInto: a!writeRecords(
              records: a!forEach(
                items: local!statuses,
                expression: recordType!PRL Request Status(
                  recordType!PRL Request Status.fields.statusName: fv!item.statusName,
                  recordType!PRL Request Status.fields.sortOrder: fv!item.sortOrder,
                  recordType!PRL Request Status.fields.isClosed: fv!item.isClosed
                )
              ),
              onSuccess: {
                a!save(local!done, append(local!done, 1)),
                a!save(local!message, "Step 1 done: " & length(fv!recordsUpdated) & " statuses saved.")
              },
              onError: a!save(local!message, "Step 1 failed. Check the record type and field names.")
            )
          ),
          a!buttonWidget(
            label: "2. Load study requests",
            style: "OUTLINE",
            disabled: or(not(contains(local!done, 1)), contains(local!done, 2)),
            saveInto: a!writeRecords(
              records: a!forEach(
                items: local!requests,
                expression: recordType!PRL Study Request(
                  recordType!PRL Study Request.fields.requestNumber: fv!item.requestNumber,
                  recordType!PRL Study Request.fields.studyTitle: fv!item.studyTitle,
                  recordType!PRL Study Request.fields.studySummary: fv!item.studySummary,
                  recordType!PRL Study Request.fields.department: fv!item.department,
                  recordType!PRL Study Request.fields.studyType: fv!item.studyType,
                  recordType!PRL Study Request.fields.riskLevel: fv!item.riskLevel,
                  recordType!PRL Study Request.fields.participantCount: fv!item.participantCount,
                  recordType!PRL Study Request.fields.involvesMinors: fv!item.involvesMinors,
                  recordType!PRL Study Request.fields.usesPersonalData: fv!item.usesPersonalData,
                  recordType!PRL Study Request.fields.fundingSource: fv!item.fundingSource,
                  recordType!PRL Study Request.fields.estimatedBudget: fv!item.estimatedBudget,
                  recordType!PRL Study Request.fields.proposedStartDate: fv!item.proposedStartDate,
                  recordType!PRL Study Request.fields.proposedEndDate: fv!item.proposedEndDate,
                  recordType!PRL Study Request.fields.statusId: fv!item.statusId,
                  recordType!PRL Study Request.fields.submittedBy: if(a!isNullOrEmpty(fv!item.submittedBy), null, index(local!who, fv!item.submittedBy, loggedInUser())),
                  recordType!PRL Study Request.fields.submittedOn: fv!item.submittedOn,
                  recordType!PRL Study Request.fields.assignedReviewer: if(a!isNullOrEmpty(fv!item.assignedReviewer), null, index(local!who, fv!item.assignedReviewer, loggedInUser())),
                  recordType!PRL Study Request.fields.finalDecisionOn: fv!item.finalDecisionOn
                )
              ),
              onSuccess: {
                a!save(local!done, append(local!done, 2)),
                a!save(local!message, "Step 2 done: " & length(fv!recordsUpdated) & " study requests saved.")
              },
              onError: a!save(local!message, "Step 2 failed. Check the record type and field names.")
            )
          ),
          a!buttonWidget(
            label: "3. Load review decisions",
            style: "OUTLINE",
            disabled: or(not(contains(local!done, 2)), contains(local!done, 3)),
            saveInto: a!writeRecords(
              records: a!forEach(
                items: local!decisions,
                expression: recordType!PRL Review Decision(
                  recordType!PRL Review Decision.fields.studyRequestId: fv!item.studyRequestId,
                  recordType!PRL Review Decision.fields.reviewStage: fv!item.reviewStage,
                  recordType!PRL Review Decision.fields.decision: fv!item.decision,
                  recordType!PRL Review Decision.fields.comments: fv!item.comments,
                  recordType!PRL Review Decision.fields.decidedBy: if(a!isNullOrEmpty(fv!item.decidedBy), null, index(local!who, fv!item.decidedBy, loggedInUser())),
                  recordType!PRL Review Decision.fields.decidedOn: fv!item.decidedOn
                )
              ),
              onSuccess: {
                a!save(local!done, append(local!done, 3)),
                a!save(local!message, "Step 3 done: " & length(fv!recordsUpdated) & " review decisions saved.")
              },
              onError: a!save(local!message, "Step 3 failed. Check the record type and field names.")
            )
          ),
          a!buttonWidget(
            label: "4. Load audit history",
            style: "SOLID",
            disabled: or(not(contains(local!done, 3)), contains(local!done, 4)),
            saveInto: a!writeRecords(
              records: a!forEach(
                items: local!events,
                expression: recordType!PRL Audit Event(
                  recordType!PRL Audit Event.fields.studyRequestId: fv!item.studyRequestId,
                  recordType!PRL Audit Event.fields.eventType: fv!item.eventType,
                  recordType!PRL Audit Event.fields.oldStatus: fv!item.oldStatus,
                  recordType!PRL Audit Event.fields.newStatus: fv!item.newStatus,
                  recordType!PRL Audit Event.fields.eventDetails: fv!item.eventDetails,
                  recordType!PRL Audit Event.fields.performedBy: if(a!isNullOrEmpty(fv!item.performedBy), null, index(local!who, fv!item.performedBy, loggedInUser())),
                  recordType!PRL Audit Event.fields.performedOn: fv!item.performedOn
                )
              ),
              onSuccess: {
                a!save(local!done, append(local!done, 4)),
                a!save(local!message, "All done: " & length(fv!recordsUpdated) & " audit events saved. Go look at your records!")
              },
              onError: a!save(local!message, "Step 4 failed. Check the record type and field names.")
            )
          )
        }
      )
    }
  )
)
