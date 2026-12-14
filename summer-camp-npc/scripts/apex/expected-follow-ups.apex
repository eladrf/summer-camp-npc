// Test oracle: independently computes what the daily flow SHOULD do today, to compare with its actual result.
Interview_Follow_Up_Setting__mdt cfg = Interview_Follow_Up_Setting__mdt.getInstance('Default');
Date today = Date.today();
Integer completed = 0, notDue = 0, coord = 0, esc = 0, unscheduled = 0;
Set<Id> attended = new Set<Id>();
for (BenefitDisbursement d : [SELECT BenefitAssignmentId FROM BenefitDisbursement WHERE DisbursementStatus = 'Completed']) attended.add(d.BenefitAssignmentId);
Map<Id, DateTime> latestInvite = new Map<Id, DateTime>();
for (BenefitScheduleAssignment b : [SELECT BenefitAssignmentId, StartDateTime FROM BenefitScheduleAssignment
        WHERE BenefitAssignment.Benefit.BenefitType.Name = :cfg.Benefit_Type_Name__c ORDER BY StartDateTime ASC]) {
    latestInvite.put(b.BenefitAssignmentId, b.StartDateTime);
}
for (BenefitAssignment ba : [SELECT Id, AssignmentDate, CreatedDate, Follow_Up_Stage__c, ProgramEnrollment.Program.Intake_Deadline__c
        FROM BenefitAssignment WHERE Benefit.BenefitType.Name = :cfg.Benefit_Type_Name__c
        AND Status NOT IN ('Completed','Withdrawn') AND ProgramEnrollmentId != null]) {
    if (attended.contains(ba.Id)) { completed++; continue; }
    DateTime inv = latestInvite.get(ba.Id);
    Date ref = inv == null ? (ba.AssignmentDate != null ? ba.AssignmentDate : ba.CreatedDate.dateGmt()) : inv.dateGmt();
    if (inv == null) unscheduled++;
    Integer days = ref.daysBetween(today);
    Date dl = ba.ProgramEnrollment.Program.Intake_Deadline__c;
    Integer toDl = dl == null ? 99999 : today.daysBetween(dl);
    Boolean needC = days >= cfg.Coordinator_Days__c;
    Boolean needE = days >= cfg.Escalation_Days__c || (needC && toDl <= cfg.Deadline_Buffer_Days__c);
    if (needE) esc++; else if (needC) coord++; else notDue++;
}
System.debug('EXPECTED completed(close)=' + completed + ' escalate=' + esc + ' coordinatorOnly=' + coord + ' notDue=' + notDue + ' (unscheduled among pending=' + unscheduled + ')');
