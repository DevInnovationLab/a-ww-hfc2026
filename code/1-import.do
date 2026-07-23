/*******************************************************************************
  1-import.do  ·  HFC exercise                                [COMPLETED]
--------------------------------------------------------------------------------
  Summary:  Load the fake raw dataset, take a first look, and start today's
            HFC excel report with a coverage summary (sheet 00_Summary).
            On a real project this file would import the daily SurveyCTO
            export, fix formats, and save a clean "use" file.

  NOTE:     The data follows the SurveyCTO form exactly ("Household Water
            Questionnaire - V1", in documentation/): form variable names,
            numeric-coded answers (1/0, -666, -888, -999) with value labels,
            and the children roster in WIDE format (child_age_1, child_age_2,
            ... one column set per repeat).
*******************************************************************************/

	import delimited "${data}/raw/${data_hwq}.csv", clear varnames(1) bindquote(strict)

	* If you have the .dta instead:
	// use "${data}/raw/${data_hwq}.dta", clear

	describe, short
	count

	* Derived variables the checks rely on (defensive: only if not in the file)
	capture confirm variable survey_date
	
	gen double clockvar = clock(starttime, "MDYhms")
	gen survey_date = dofc(clockvar)
	format survey_date %td

	capture confirm variable duration_min
	if _rc gen duration_min = duration / 60

	* --- Sentinel codes ---------------------------------------------------------
	* -888 (refused) and -999 (don't know) are MISSING for every downstream check.
	* Recode them to Stata missing once, here, so `missing()` catches them.
	* -666 is DIFFERENT: on hh_watersource (C7) and stored_container (D2) it is
	* the valid "Other" answer that gates the _o specify field, so leave it.
	ds, has(type numeric)
	mvdecode `r(varlist)', mv(-888 -999)

	save "${data}/raw/${data_hwq}_use.dta", replace

	* How many surveys per day? Per enumerator? Get a feel for the data first.
	tab survey_date
	tab enumerator

* --- Export: coverage by enumerator + by day (feed sheet 00 and the Dashboard) ---
*     Raw data goes to the hidden data_* sheets; the visible sheets format it.

	preserve
		gen byte _has_hhid = !missing(hh_id)
		gen byte _consented = (consent == 1)
		collapse (count) n_surveys=_has_hhid (sum) n_consented=_consented ///
			(mean) avg_duration_min=duration_min, by(enumerator)
		export excel using "${hfc_excel}", sheet("data_00") ///
			firstrow(variables) sheetmodify
	restore

	preserve
		gen byte _one = 1
		collapse (count) n_surveys=_one, by(survey_date)
		export excel using "${hfc_excel}", sheet("data_00b") ///
			firstrow(variables) sheetmodify
	restore
