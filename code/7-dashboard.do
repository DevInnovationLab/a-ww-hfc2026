/*******************************************************************************
  7-dashboard.do  ·  HFC exercise             [COMPLETED EXAMPLE]
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Enumerator productivity / duration |
  Variables = enumerator, duration_min | Who acts = field supervisor
  (accompaniment / retraining), coordinator if it persists.

  Output:  sheet 06_EnumDashboard of the HFC excel — one row per enumerator
           with productivity, duration, and a short-duration flag.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	preserve
		gen byte _has_hhid = !missing(hh_id)
		collapse (mean) avg_duration=duration_min (count) n_surveys=_has_hhid, by(enumerator)
		egen team_median_duration = median(avg_duration)
		gen byte flag_short_duration = avg_duration < 0.5 * team_median_duration
		list enumerator n_surveys avg_duration flag_short_duration, sepby(enumerator)
		gsort -flag_short_duration avg_duration
		order enumerator n_surveys avg_duration team_median_duration flag_short_duration
		export excel using "${hfc_excel}", sheet("data_06") ///
			firstrow(variables) sheetmodify
	restore

	* >> An average duration far below the team median is the "46 surveys in
	*    one day" story from Part 1: real interviews take real time. The flag
	*    is a conversation starter, not a verdict — accompany the enumerator
	*    before assuming the worst.
