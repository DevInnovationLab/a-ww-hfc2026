/*******************************************************************************
  6-surveylogic.do  ·  HFC exercise
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Logical inconsistencies / skip-pattern
  violations | Who acts = both — supervisor callback today, programmer fixes
  the constraint before tomorrow's batch.

  Skip patterns & logic checked here (from the DQAP coverage table):
    1. consent == 0  -> interview ends; later sections must be blank.
    2. stored_yn == 0 -> rest of Section D (container/covered/clean/
       storage_time/chlorine) must be blank.
    3. hh_children == 0 -> Section G roster must be empty.
    4. hh_watersource == -666 (Other) <-> hh_watersource_o filled  (C7->C8).
    5. stored_container == -666 (Other) <-> stored_container_o filled (D2->D3).
    6. diarrhea_7d only asked when diarrhea_2d == 0 -> 2d==1 & 7d filled breaks
       the reverse skip (WIDE roster: check each child 1..3).
    7. roster count of children must equal hh_children.
    8. plain logic: a household head (resp_hh_head==1) younger than 18.

  Output:  sheet 05_SurveyLogic of the HFC excel — one row per violation:
           check, hh_id, enumerator, issue, detail.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	tempfile base all
	save `base'
	local first 1

	* Helper macro tail: append current data to `all'. Requires columns
	* check hh_id enumerator issue detail. Run via -include- by copy below.

* --- 1. consent == 0 but downstream fields filled ----------------------------
	use `base', clear
	gen byte _bad = consent == 0 & ///
		(!missing(resp_age) | !missing(hh_size) | !missing(hh_watersource))
	keep if _bad
	gen issue  = "Consent=No but survey continued"
	gen detail = "consent=0 but resp_age=" + string(resp_age) + ", hh_size=" + string(hh_size)
	keep hh_id enumerator issue detail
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

* --- 2. stored_yn == 0 but Section D filled ----------------------------------
	use `base', clear
	gen byte _bad = stored_yn == 0 & ///
		(!missing(stored_container) | !missing(stored_covered) | ///
		 !missing(stored_clean) | !missing(storage_time) | !missing(stored_chlorine))
	keep if _bad
	gen issue  = "stored_yn=No but Section D filled"
	gen detail = "stored_yn=0 but stored_container=" + string(stored_container) + ///
		", storage_time=" + string(storage_time)
	keep hh_id enumerator issue detail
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

* --- 3. hh_children == 0 but roster filled -----------------------------------
	use `base', clear
	gen byte _bad = hh_children == 0 & ///
		(!missing(child_name_1) & child_name_1 != "" | !missing(child_age_1))
	keep if _bad
	gen issue  = "hh_children=0 but roster filled"
	gen detail = "hh_children=0 but child_name_1=" + child_name_1 + ", child_age_1=" + string(child_age_1)
	keep hh_id enumerator issue detail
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

* --- 4. hh_watersource Other (-666) <-> hh_watersource_o -----------------------
	use `base', clear
	gen byte _bad = (hh_watersource == -666 & (missing(hh_watersource_o) | hh_watersource_o == "")) | ///
		(hh_watersource != -666 & !missing(hh_watersource) & hh_watersource_o != "")
	keep if _bad
	gen issue  = "hh_watersource Other/specify mismatch"
	gen detail = "hh_watersource=" + string(hh_watersource) + " but hh_watersource_o=" + `"""' + hh_watersource_o + `"""'
	keep hh_id enumerator issue detail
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

* --- 5. stored_container Other (-666) <-> stored_container_o --------------------
	use `base', clear
	gen byte _bad = (stored_container == -666 & (missing(stored_container_o) | stored_container_o == "")) | ///
		(stored_container != -666 & !missing(stored_container) & stored_container_o != "")
	keep if _bad
	gen issue  = "stored_container Other/specify mismatch"
	gen detail = "stored_container=" + string(stored_container) + " but stored_container_o=" + `"""' + stored_container_o + `"""'
	keep hh_id enumerator issue detail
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

* --- 6. diarrhea reverse skip: 2d==1 but 7d filled (each child) ---------------
	forvalues i = 1/3 {
		use `base', clear
		capture confirm variable diarrhea_2d_`i'
		if _rc continue
		gen byte _bad = diarrhea_2d_`i' == 1 & !missing(diarrhea_7d_`i')
		keep if _bad
		gen issue  = "diarrhea_7d asked when diarrhea_2d=Yes (child `i')"
		gen detail = "diarrhea_2d_`i'=1 but diarrhea_7d_`i'=" + string(diarrhea_7d_`i')
		keep hh_id enumerator issue detail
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

* --- 7. roster count != hh_children ------------------------------------------
	use `base', clear
	egen _nchild = rownonmiss(child_age_1 child_age_2 child_age_3)
	gen byte _bad = consent == 1 & !missing(hh_children) & hh_children <= 3 & _nchild != hh_children
	keep if _bad
	gen issue  = "Roster count != hh_children"
	gen detail = "hh_children=" + string(hh_children) + " but roster has " + string(_nchild) + " children"
	keep hh_id enumerator issue detail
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

* --- 8. logical: household head younger than 18 ------------------------------
	use `base', clear
	gen byte _bad = resp_hh_head == 1 & !missing(resp_age) & resp_age < 18
	keep if _bad
	gen issue  = "Household head under 18"
	gen detail = "resp_hh_head=1 but resp_age=" + string(resp_age)
	keep hh_id enumerator issue detail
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

* --- Export: one row per violation -------------------------------------------

	if `first' == 0 {
		use `all', clear
		gen check = "Survey logic"
		order check hh_id enumerator issue detail
		sort issue hh_id
		export excel using "${hfc_excel}", sheet("data_05") ///
			firstrow(variables) sheetmodify
	}

	* >> Skip-pattern breaks (2, 4, 5, 6) are programming bugs — the form let a
	*    field through it should have hidden. Logic breaks (1, 3, 7, 8) are
	*    callbacks first: confirm with the enumerator before assuming the worst.
