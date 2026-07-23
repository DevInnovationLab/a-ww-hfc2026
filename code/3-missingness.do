/*******************************************************************************
  3-missingness.do  ·  HFC exercise                                 [YOUR TURN]
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Missing values | Variables = consent (done
  for you) + the water-storage module, Section D (your turn) |
  Who acts = DMS programmer first, field trainer if the code turns out fine.

  Output:  sheet 02_Missingness of the HFC excel — one row per enumerator,
           with the share of their surveys missing each key item.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* --- COMPLETED: consent should basically never be missing ---
	* (all answers are numeric-coded, so "missing" = Stata's . missing)
	gen byte _miss_consent = missing(consent)
	tab _miss_consent

	* --- YOUR TURN ---
	* Your DQAP flagged the water-storage module, Section D (stored_yn,
	* stored_covered, stored_clean, storage_time, stored_chlorine). One
	* enumerator's surveys are almost entirely blank on this module. Write
	* the check that would catch it — look at missingness BY enumerator,
	* not just overall.
	*
	* NOTE: only count surveys with consent == 1 — a refusal is SUPPOSED to
	* be blank! (And remember: if stored_yn == 0, the rest of Section D is
	* also SUPPOSED to be blank — the gate question itself is the one that
	* should never be missing.)
	*
	* Hint structure (replace ___ ):
	*   gen byte _miss_storage = missing(___) if consent == ___

* --- Export: one row per enumerator (extend this with your new variable!) ---

	preserve
		gen byte _has_hhid = !missing(hh_id)
		keep if consent == 1
		collapse (count) n_surveys=_has_hhid (mean) pct_miss_consent=_miss_consent ///
			/* (mean) pct_miss_storage=_miss_storage */ , by(enumerator)
		* gsort -pct_miss_storage
		format pct_miss_* %9.2f
		export excel using "${hfc_excel}", sheet("data_02") ///
			firstrow(variables) sheetmodify
	restore

	* >> Once exported, which enumerator jumps out, and is this a programming
	*    problem (broken form on their device) or a field problem?
