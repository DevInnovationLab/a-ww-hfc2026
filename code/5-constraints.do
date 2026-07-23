/*******************************************************************************
  5-constraints.do  ·  HFC exercise
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Constraint violations | Variables = every
  field with a defined valid range + the relational hh_children <= hh_size |
  Who acts = DMS programmer adds a hard constraint to the form.

  Valid ranges (from the questionnaire):
    hh_id          > 0
    resp_age       18-100
    hh_size         1-20
    hh_children     0 - hh_size   (relational: cannot exceed hh_size!)
    treat_chlorine  0-7
    treat_boil      0-7
    storage_time    0-72, or exactly 99 ("more than 72 hours" code)
    child_age_*     0-60 months

  CAREFUL:  missing (.) counts as "greater than" any number in Stata — exclude
            it. storage_time's 99 is valid. -888/-999 already recoded missing.

  Output:  sheet 04_Constraints of the HFC excel — one row per violation:
           check, hh_id, enumerator, variable, value, valid_range.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	tempfile base all
	save `base'
	local first 1

	* --- Fixed single-variable ranges: name:lo:hi -----------------------------
	local specs resp_age:18:100 hh_size:1:20 treat_chlorine:0:7 treat_boil:0:7 ///
		child_age_1:0:60 child_age_2:0:60 child_age_3:0:60 hh_id:1:9999999999

	foreach s of local specs {
		tokenize "`s'", parse(":")
		local v `1'
		local lo `3'
		local hi `5'

		use `base', clear
		keep if !missing(`v') & (`v' < `lo' | `v' > `hi')
		keep hh_id enumerator `v'
		rename `v' value
		gen variable    = "`v'"
		gen valid_range = "[`lo', `hi']"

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

	* --- storage_time: 0-72 OR the valid 99 code -----------------------------
	use `base', clear
	keep if !missing(storage_time) & storage_time != 99 & ///
		(storage_time < 0 | storage_time > 72)
	keep hh_id enumerator storage_time
	rename storage_time value
	gen variable    = "storage_time"
	gen valid_range = "[0, 72] or 99"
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

	* --- Relational: hh_children must not exceed hh_size ----------------------
	*     No single-variable range can catch this one.
	use `base', clear
	keep if !missing(hh_children) & !missing(hh_size) & ///
		(hh_children < 0 | hh_children > hh_size)
	keep hh_id enumerator hh_children hh_size
	rename hh_children value
	gen variable    = "hh_children"
	gen valid_range = "[0, hh_size=" + string(hh_size) + "]"
	keep hh_id enumerator value variable valid_range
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
		gen check = "Constraint violation"
		order check hh_id enumerator variable value valid_range
		sort variable hh_id
		export excel using "${hfc_excel}", sheet("data_04") ///
			firstrow(variables) sheetmodify
	}

	* >> These are hard errors the form should have blocked at entry. Every row
	*    here is a constraint the DMS programmer should add before tomorrow.
