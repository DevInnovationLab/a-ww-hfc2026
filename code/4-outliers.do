/*******************************************************************************
  4-outliers.do  ·  HFC exercise                                    [YOUR TURN]
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Outliers | Variables = ___ (you decide,
  based on what's numeric and bounded in the questionnaire) |
  Who acts = enumerator/supervisor callback to confirm the figure.

  Candidates from the questionnaire: storage_time, hh_size, child_age_*
  (the children roster is WIDE: child_age_1, child_age_2, ...).

  CAREFUL:  storage_time uses 99 as a code for "more than 72 hours" — a 99
            is a VALID answer, not an outlier. Exclude it before flagging!

  Output:  sheet 03_Outliers of the HFC excel — one row per flagged value:
           hh_id, enumerator, variable, value. That's a callback list.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* Start here: look at the distributions before you set any bounds
	summarize storage_time hh_size child_age_*, detail

	* --- YOUR TURN ---
	* For at least one variable, list the households whose value looks
	* physically implausible or far outside the rest of the sample, and
	* export them so the supervisor has a callback list.
	*
	* Hint structure (replace ___ ):
	*   preserve
	*       keep if ___ > ___ & ___ != 99 & !missing(___)
	*       keep hh_id enumerator ___
	*       gen variable = "___"
	*       rename ___ value
	*       gen check = "Outlier"
	*       order check hh_id enumerator variable value
	*       export excel using "${hfc_excel}", sheet("data_03") ///
	*           firstrow(variables) sheetmodify
	*   restore
	*
	* (To flag SEVERAL variables in one sheet, build each flag list the same
	*  way, `append` them together, then export once — see the answer key.
	*  For the children roster, loop over child_age_1 to child_age_6.)
