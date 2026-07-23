/*******************************************************************************
  2-duplicates.do  ·  HFC exercise                        [COMPLETED EXAMPLE]
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Duplicates | Variables = hh_id |
  Who acts = field supervisor confirms which visit was real.

  Output:  sheet 01_Duplicates of the HFC excel — every survey whose hh_id
           appears more than once, side by side, so the supervisor can see
           whether it is a re-submission or two different visits.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* Household ID should uniquely identify a submission. Does it?
	duplicates report hh_id

	* Tag and inspect every duplicated hh_id
	preserve
		duplicates tag hh_id, gen(_dup_hhid)
		keep if _dup_hhid > 0
		sort hh_id starttime
		list hh_id enumerator survey_date starttime endtime, sepby(hh_id)

		* One row per flagged submission, ready for the report
		keep hh_id enumerator survey_date starttime endtime duration_min village_id
		gen check = "Duplicate hh_id"
		order check hh_id enumerator survey_date starttime endtime duration_min village_id
		export excel using "${hfc_excel}", sheet("data_01") ///
			firstrow(variables) sheetmodify
	restore

	* >> Same enumerator + ~same timestamps = likely re-submission (programming/
	*    sync issue). Different enumerators or times = the same household may
	*    truly have been visited twice (field coordination issue).
