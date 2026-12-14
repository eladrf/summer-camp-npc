// Seed script (demo data only). Run once per region: the runner replaces __REGION__ and __COUNT__.
// Builds realistic scenarios relative to today:
//   ~5%  assigned but never scheduled (no BenefitScheduleAssignment)
//   past session + attended   -> BenefitDisbursement (Completed, linked to the session)
//   past session + no-show    -> nothing recorded (Option A)
//   future session            -> scheduled, not due yet
// 25% of applicants are CIT track and get a second, group interview assignment.
String region = '__REGION__';
Integer n = __COUNT__;

Program prog = [SELECT Id FROM Program WHERE Name = 'Summer Camps 2027' LIMIT 1];
ProgramCohort cohort = [SELECT Id FROM ProgramCohort WHERE ProgramId = :prog.Id AND Name = :('Summer 2027 - ' + region)];
Benefit personal = [SELECT Id FROM Benefit WHERE Name = 'Personal Interview' AND ProgramId = :prog.Id];
Benefit grp = [SELECT Id FROM Benefit WHERE Name = 'Group Interview (CIT)' AND ProgramId = :prog.Id];
Id personRt = [SELECT Id FROM RecordType WHERE SobjectType = 'Account' AND IsPersonType = true LIMIT 1].Id;

Map<Id, List<BenefitSession>> pastBySchedule = new Map<Id, List<BenefitSession>>();
Map<Id, List<BenefitSession>> futureBySchedule = new Map<Id, List<BenefitSession>>();
Map<Id, Id> scheduleByBenefit = new Map<Id, Id>();
for (BenefitSchedule s : [SELECT Id, BenefitId, (SELECT Id, StartDateTime, EndDateTime FROM BenefitSessions ORDER BY StartDateTime)
                          FROM BenefitSchedule WHERE Program_Cohort__c = :cohort.Id]) {
    scheduleByBenefit.put(s.BenefitId, s.Id);
    pastBySchedule.put(s.Id, new List<BenefitSession>());
    futureBySchedule.put(s.Id, new List<BenefitSession>());
    for (BenefitSession bs : s.BenefitSessions) {
        if (bs.StartDateTime < DateTime.now()) pastBySchedule.get(s.Id).add(bs);
        else futureBySchedule.get(s.Id).add(bs);
    }
}

List<String> firsts = new List<String>{'Noa','Yonatan','Maya','Itay','Shira','Omer','Tamar','Ariel','Yael','Eitan','Roni','Daniel','Michal','Amit','Lior','Gal','Hila','Ido','Neta','Yuval','Adi','Ben','Talia','Nadav','Avigail','Elad','Shir','Uri','Dana','Eyal'};
List<String> lasts = new List<String>{'Cohen','Levi','Mizrahi','Peretz','Biton','Dahan','Avraham','Friedman','Malka','Azulay','Katz','Yosef','David','Amar','Ohana','Hadad','Gabay','Ben-David','Shapira','Golan','Rosen','Klein','Weiss','Baruch','Segal'};

Integer seq = Integer.valueOf(Math.random() * 100000);
List<Account> accts = new List<Account>();
List<Boolean> isCit = new List<Boolean>();
for (Integer i = 0; i < n; i++) {
    accts.add(new Account(RecordTypeId = personRt,
        FirstName = firsts[Math.mod(i * 7 + seq, firsts.size())],
        LastName = lasts[Math.mod(i * 3 + seq / 7, lasts.size())] + ' (' + region.left(3).toUpperCase() + '-' + String.valueOf(i + 1).leftPad(4, '0') + ')'));
    isCit.add(Math.random() < 0.25);
}
insert accts;

List<ProgramEnrollment> pes = new List<ProgramEnrollment>();
for (Integer i = 0; i < n; i++) {
    Date applied = Date.newInstance(2026, 9, 15).addDays(Integer.valueOf(Math.random() * 46));
    pes.add(new ProgramEnrollment(Name = accts[i].FirstName + ' ' + accts[i].LastName + ' - Summer 2027',
        ProgramId = prog.Id, AccountId = accts[i].Id, Status = 'Applied', ApplicationDate = applied));
}
insert pes;

List<ProgramCohortMember> members = new List<ProgramCohortMember>();
List<BenefitAssignment> bas = new List<BenefitAssignment>();
for (Integer i = 0; i < n; i++) {
    members.add(new ProgramCohortMember(ProgramCohortId = cohort.Id, ProgramEnrollmentId = pes[i].Id));
    bas.add(new BenefitAssignment(BenefitId = personal.Id, EnrolleeId = accts[i].Id, ParentRecordId = pes[i].Id,
        ProgramEnrollmentId = pes[i].Id, Status = 'Enrolled', AssignmentDate = pes[i].ApplicationDate.addDays(3)));
    if (isCit[i]) {
        bas.add(new BenefitAssignment(BenefitId = grp.Id, EnrolleeId = accts[i].Id, ParentRecordId = pes[i].Id,
            ProgramEnrollmentId = pes[i].Id, Status = 'Enrolled', AssignmentDate = pes[i].ApplicationDate.addDays(3)));
    }
}
insert members;
insert bas;

List<BenefitScheduleAssignment> bsas = new List<BenefitScheduleAssignment>();
List<BenefitDisbursement> disbs = new List<BenefitDisbursement>();
Integer unscheduled = 0, attended = 0, noShow = 0, future = 0;
for (BenefitAssignment ba : bas) {
    if (Math.random() < 0.05) { unscheduled++; continue; }
    Id schedId = scheduleByBenefit.get(ba.BenefitId);
    List<BenefitSession> past = pastBySchedule.get(schedId);
    List<BenefitSession> fut = futureBySchedule.get(schedId);
    Boolean usePast = !past.isEmpty() && (fut.isEmpty() || Math.random() < 0.6);
    List<BenefitSession> pool = usePast ? past : fut;
    BenefitSession bs = pool[Integer.valueOf(Math.floor(Math.random() * pool.size()))];
    bsas.add(new BenefitScheduleAssignment(BenefitScheduleId = schedId, BenefitAssignmentId = ba.Id,
        StartDateTime = bs.StartDateTime, EndDateTime = bs.EndDateTime));
    if (!usePast) { future++; continue; }
    if (Math.random() < 0.75) {
        attended++;
        disbs.add(new BenefitDisbursement(BenefitAssignmentId = ba.Id, RecipientId = ba.EnrolleeId,
            ProgramEnrollmentId = ba.ProgramEnrollmentId, BenefitSessionId = bs.Id,
            StartDate = bs.StartDateTime, EndDate = bs.EndDateTime, ActualCompletionDate = bs.EndDateTime,
            DisbursementStatus = 'Completed', DisbursedQuantity = 1, RecipientType = 'Program Enrollment'));
    } else {
        noShow++;
    }
}
insert bsas;
insert disbs;
System.debug('SEED ' + region + ': applicants=' + n + ' assignments=' + bas.size() + ' unscheduled=' + unscheduled
    + ' attended=' + attended + ' noShow=' + noShow + ' future=' + future);
