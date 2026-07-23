/*******************************************************************************
  3-missingness.do  ·  HFC exercise
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Missing values | Variables = consent (the
  response-rate gate) + every always-asked field + Section D conditional on
  its gate | Who acts = DMS programmer first, field trainer if the code is fine.

  Rule (from the DQAP coverage table):
    - always-asked fields count as missing on every consenting survey;
    - conditional fields count as missing only when their gate fired;
    - a refusal (consent == 0) is SUPPOSED to be blank, so exclude it;
    - -888 / -999 already recoded to missing in 1-import.do; -666 = "Other"
      is a real answer and is NOT missing.

  Output:  sheet 02_Missingness of the HFC excel — one row per enumerator,
           with the share of their surveys missing each key item.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* --- consent: the response-rate gate, should basically never be missing ---
	gen byte _miss_consent = missing(consent)
	tab _miss_consent

	* --- Always-asked fields: missing among CONSENTING surveys only -----------
	*     (A2 hh_id, A3 village_id, A4 gps, A5 starttime/endtime, C1-C7, D1,
	*      E1-E3, F1-F2, H2 duration_min)
	local always ///
		hh_id village_id gps starttime endtime ///
		resp_age resp_sex resp_hh_head resp_educ hh_size hh_children hh_watersource ///
		stored_yn treat_chlorine treat_boil treat_notablets ///
		water_safety water_satisfaction duration_min

	foreach v of local always {
		gen byte _miss_`v' = missing(`v') if consent == 1
	}

	* --- Section D storage module: conditional on the D1 gate (stored_yn==1) ---
	*     Blank is correct when stored_yn != 1, so only count those.
	local storage_d stored_container stored_covered stored_clean storage_time stored_chlorine
	foreach v of local storage_d {
		gen byte _miss_`v' = missing(`v') if consent == 1 & stored_yn == 1
	}

* --- Export: one row per enumerator, share missing on each item ---------------

	preserve
		gen byte _has_hhid = !missing(hh_id)
		keep if consent == 1
		collapse (count) n_surveys=_has_hhid (mean) _miss_*, by(enumerator)
		rename _miss_* pct_miss_*
		format pct_miss_* %9.3f
		export excel using "${hfc_excel}", sheet("data_02") ///
			firstrow(variables) sheetmodify
	restore

	* >> Which enumerator jumps out on pct_miss_stored_*? A whole module blank
	*    for one enumerator = broken form on their device (programming), not a
	*    field problem.
