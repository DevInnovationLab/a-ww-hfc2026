/*******************************************************************************
  5-constraints.do  ·  HFC exercise                                 [YOUR TURN]
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Constraint violations | Variables = ___
  (anything with a defined valid range in the questionnaire) |
  Who acts = DMS programmer adds a hard constraint to the form.

  Reminder of the questionnaire's valid ranges:
    resp_age          18-100
    hh_size            1-20
    hh_children        0 - hh_size   (relational: cannot exceed hh_size!)
    treat_chlorine     0-7
    treat_boil         0-7
    storage_time       0-72, or exactly 99 ("more than 72 hours" code)
    child_age_*        0-60 months

  Output:  sheet 04_Constraints of the HFC excel — one row per violation:
           hh_id, enumerator, variable, value, valid_range.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* --- YOUR TURN ---
	* Pick at least two of the ranges above, list any rows that violate them,
	* and export the violations. (Careful: missing (.) counts as "greater
	* than" any number in Stata — exclude it! And remember storage_time's
	* valid 99 code.)
	*
	* Hint structure (replace ___ ):
	*   preserve
	*       keep if (___ < ___ | ___ > ___) & !missing(___)
	*       keep hh_id enumerator ___
	*       gen variable = "___"
	*       rename ___ value
	*       gen valid_range = "[___, ___]"
	*       gen check = "Constraint violation"
	*       order check hh_id enumerator variable value valid_range
	*       export excel using "${hfc_excel}", sheet("data_04") ///
	*           firstrow(variables) sheetmodify
	*   restore
	*
	* (Same trick as 03: build one flag list per variable, `append`, export
	*  once. The answer key shows a loop that does all ranges at once — plus
	*  the RELATIONAL check hh_children <= hh_size, which no single-variable
	*  range can catch.)
