/*******************************************************************************
  4-outliers.do  ·  HFC exercise
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Outliers | Variables = resp_age, hh_size,
  hh_children, storage_time, treat_chlorine, treat_boil, child_age_*,
  duration_min | Who acts = enumerator/supervisor callback to confirm.

  Method: Tukey fences. For each variable, flag values below Q1-1.5*IQR or
  above Q3+1.5*IQR. This catches values far outside the sample WITHOUT hard-
  coding a range (that is the constraints check, file 5).

  CAREFUL:  storage_time uses 99 = "more than 72 hours". A 99 is a VALID code,
            not an outlier — drop it before computing the fences and flagging.

  Output:  sheet 03_Outliers of the HFC excel — one row per flagged value:
           check, hh_id, enumerator, variable, value. That is a callback list.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* Look at the distributions before setting any bounds
	summarize resp_age hh_size hh_children storage_time ///
		treat_chlorine treat_boil duration_min child_age_*, detail

	tempfile base all
	save `base'

	local ovars resp_age hh_size hh_children storage_time treat_chlorine ///
		treat_boil duration_min child_age_1 child_age_2 child_age_3

	local first 1
	foreach v of local ovars {
		use `base', clear

		* storage_time: 99 is a valid code, exclude it from the fence + the flag
		if "`v'" == "storage_time" drop if `v' == 99

		quietly summarize `v', detail
		local iqr = r(p75) - r(p25)
		local lo  = r(p25) - 1.5*`iqr'
		local hi  = r(p75) + 1.5*`iqr'

		* Missing (.) counts as "greater than" any number in Stata — exclude it
		keep if !missing(`v') & (`v' < `lo' | `v' > `hi')
		keep hh_id enumerator `v'
		rename `v' value
		gen variable = "`v'"

		if _N > 0 {
			if `first' {
				save `all', replace
				local first 0
			}
			else {
				append using `all'
				save `all', replace
			}
		}
	}

* --- Export: one callback row per flagged value ------------------------------

	if `first' == 0 {
		use `all', clear
		gen check = "Outlier"
		order check hh_id enumerator variable value
		gsort variable -value
		export excel using "${hfc_excel}", sheet("data_03") ///
			firstrow(variables) sheetmodify
	}

	* >> Each row is a household to call back, not proof of an error: a hh_size
	*    of 25 might be real. The list is the conversation, the callback is the
	*    verdict.
