// Seed script (demo data only). One interview schedule per Benefit x region, with dated sessions.
// Personal interviews: Sundays + Tuesdays 16:00-20:00. Group (CIT) interviews: Fridays 10:00-13:00.
// Window: 2026-11-01 .. 2027-02-26 (intake deadline 2027-03-31).
Program prog = [SELECT Id FROM Program WHERE Name = 'Summer Camps 2027' LIMIT 1];
prog.Intake_Deadline__c = Date.newInstance(2027, 3, 31);
update prog;

List<ProgramCohort> cohorts = [SELECT Id, Name FROM ProgramCohort WHERE ProgramId = :prog.Id];
for (ProgramCohort c : cohorts) { c.Interview_Coordinator__c = UserInfo.getUserId(); }
update cohorts;

Benefit personal = [SELECT Id FROM Benefit WHERE Name = 'Personal Interview' AND ProgramId = :prog.Id];
Benefit grp = [SELECT Id FROM Benefit WHERE Name = 'Group Interview (CIT)' AND ProgramId = :prog.Id];

Date startD = Date.newInstance(2026, 11, 1);   // a Sunday
Date endD = Date.newInstance(2027, 2, 26);

List<BenefitSchedule> schedules = new List<BenefitSchedule>();
Map<String, ProgramCohort> cohortByKey = new Map<String, ProgramCohort>();
for (ProgramCohort c : cohorts) {
    String region = c.Name.substringAfter(' - ');
    schedules.add(new BenefitSchedule(Name = 'Personal Interview - ' + region, BenefitId = personal.Id,
        Program_Cohort__c = c.Id, DefaultBenefitQuantity = 1, MaximumParticipantCount = 40,
        FirstSessionStartDateTime = DateTime.newInstance(startD, Time.newInstance(16, 0, 0, 0)),
        FirstSessionEndDateTime = DateTime.newInstance(startD, Time.newInstance(20, 0, 0, 0)),
        Description = 'Personal screening interviews - ' + region));
    schedules.add(new BenefitSchedule(Name = 'Group Interview (CIT) - ' + region, BenefitId = grp.Id,
        Program_Cohort__c = c.Id, DefaultBenefitQuantity = 1, MaximumParticipantCount = 30,
        FirstSessionStartDateTime = DateTime.newInstance(startD.addDays(5), Time.newInstance(10, 0, 0, 0)),
        FirstSessionEndDateTime = DateTime.newInstance(startD.addDays(5), Time.newInstance(13, 0, 0, 0)),
        Description = 'Group interviews for Counselor-in-Training applicants - ' + region));
}
insert schedules;

List<BenefitSession> sessions = new List<BenefitSession>();
for (BenefitSchedule s : schedules) {
    Boolean isGroup = s.Name.startsWith('Group');
    for (Date d = startD; d <= endD; d = d.addDays(1)) {
        Integer dow = Math.mod(startD.daysBetween(d), 7); // 0 = Sunday
        Boolean include = isGroup ? (dow == 5) : (dow == 0 || dow == 2);
        if (!include) continue;
        Time st = isGroup ? Time.newInstance(10, 0, 0, 0) : Time.newInstance(16, 0, 0, 0);
        Time en = isGroup ? Time.newInstance(13, 0, 0, 0) : Time.newInstance(20, 0, 0, 0);
        DateTime sdt = DateTime.newInstance(d, st);
        sessions.add(new BenefitSession(
            Name = s.Name + ' - ' + sdt.format('yyyy-MM-dd'),
            BenefitScheduleId = s.Id,
            StartDateTime = sdt, EndDateTime = DateTime.newInstance(d, en),
            Status = (d < Date.today()) ? 'Completed' : 'Scheduled'));
    }
}
insert sessions;
System.debug('SCHEDULES=' + schedules.size() + ' SESSIONS=' + sessions.size());
