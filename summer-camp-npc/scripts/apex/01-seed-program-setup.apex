// Seed script (demo data only - NOT part of the solution metadata).
// Creates the Summer Camps program skeleton on standard NPC objects.
Program prog = new Program(
    Name = 'Summer Camps 2027',
    Status = 'Active',
    StartDate = Date.newInstance(2026, 10, 1),
    EndDate = Date.newInstance(2027, 8, 31),
    UsageType = 'ProgramManagement',
    Summary = 'Summer camp intake cycle 2027 - applicants, interviews, decisions'
);
insert prog;

UnitOfMeasure uom = new UnitOfMeasure(Name = 'Interviews', UnitCode = 'interview', Type = 'Not Applicable');
insert uom;

BenefitType bt = new BenefitType(
    Name = 'Interview', UnitofMeasureId = uom.Id,
    ProcessType = 'ProgramManagement',
    Type = 'Service',
    Description = 'Screening interview (cross-program)'
);
insert bt;

Benefit personal = new Benefit(
    Name = 'Personal Interview', BenefitTypeId = bt.Id, ProgramId = prog.Id,
    IsActive = true, BenefitStatus = 'Active',
    Description = 'Required screening interview for every applicant'
);
Benefit grp = new Benefit(
    Name = 'Group Interview (CIT)', BenefitTypeId = bt.Id, ProgramId = prog.Id,
    IsActive = true, BenefitStatus = 'Active',
    Description = 'Second, group interview - Counselor-in-Training track only'
);
insert new List<Benefit>{ personal, grp };

List<String> regions = new List<String>{ 'North', 'Center', 'South', 'Jerusalem' };
List<ProgramCohort> cohorts = new List<ProgramCohort>();
for (String r : regions) {
    cohorts.add(new ProgramCohort(
        Name = 'Summer 2027 - ' + r, ProgramId = prog.Id, Status = 'Active',
        StartDate = Date.newInstance(2026, 10, 1), EndDate = Date.newInstance(2027, 3, 31),
        Description = 'Interview region: ' + r
    ));
}
insert cohorts;
System.debug('PROGRAM=' + prog.Id + ' PERSONAL=' + personal.Id + ' GROUP=' + grp.Id);
