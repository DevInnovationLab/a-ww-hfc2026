/*******************************************************************************
  6-surveylogic.do  ·  HFC exercise                                [YOUR TURN]
--------------------------------------------------------------------------------
  DQAP row this answers:  Check = Logical inconsistencies / skip-pattern
  violations | Variables = ___ | Who acts = both — supervisor callback today,
  programmer fixes the constraint before tomorrow's batch.

  Skip patterns in this questionnaire:
    - Section B -> everything: consent == 0 should end the interview — all
      later sections must be blank.
    - D1 (stored_yn == 0) should skip the rest of Section D: container,
      covered, clean, storage_time, chlorine must all be blank when the
      household has no stored water.
    - G (children roster): diarrhea_7d is only asked when diarrhea_2d == 0 —
      so a row with diarrhea_2d == 1 AND diarrhea_7d filled broke the skip.
      (The roster is WIDE: check diarrhea_2d_1 vs diarrhea_7d_1, etc.)

  There's also a plain logical inconsistency that doesn't involve a skip
  pattern at all: does resp_age line up with resp_hh_head?

  Output:  sheet 05_SurveyLogic of the HFC excel — one row per violation,
           with an `issue` column saying which rule was broken and a
           `detail` column showing the contradictory values.
*******************************************************************************/

	use "${data}/raw/${data_hwq}_use.dta", clear

	* --- YOUR TURN ---
	* Write a check for at least one of the inconsistencies above and
	* export the flagged rows.
	*
	* Hint structure (replace ___ ):
	*   preserve
	*       keep if ___ == 0 & !missing(___)
	*       keep hh_id enumerator ___ ___
	*       gen issue  = "___"
	*       gen detail = "___=0 but ___=" + string(___)
	*       gen check  = "Survey logic"
	*       order check hh_id enumerator issue detail
	*       export excel using "${hfc_excel}", sheet("data_05") ///
	*           firstrow(variables) sheetmodify
	*   restore
