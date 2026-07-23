# code/

One numbered do-file per check, run in order by `../main.do`:

| File | Status | Check | Report sheet |
|------|--------|-------|--------------|
| 1-import.do | completed | load csv, derive vars, coverage | data_00, data_00b |
| 2-duplicates.do | completed | duplicate hh_id | data_01 |
| 3-missingness.do | **YOUR TURN** | missing values by enumerator | data_02 |
| 4-outliers.do | **YOUR TURN** | implausible values | data_03 |
| 5-constraints.do | **YOUR TURN** | range + relational violations | data_04 |
| 6-surveylogic.do | **YOUR TURN** | skip patterns + inconsistencies | data_05 |
| 7-dashboard.do | completed | enumerator productivity/duration | data_06 |

`ado/` ships the user-written commands the project needs (`ieboilstart` etc.);
`main.do` points Stata's PLUS directory here so nothing needs installing.
