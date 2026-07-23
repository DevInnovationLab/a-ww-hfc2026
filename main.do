/*******************************************************************************

						  Development Innovation Lab
				 High-Frequency Checks exercise - main do-file
				   Data Quality Session - Welcome Week 2026

  MOCK, TEACHING version of an HFC pipeline. It runs on fake data built to
  match "Household Water Questionnaire - V1" (in documentation/). This main
  do-file sets globals and runs one numbered do-file per check from code/.
  Each check exports its flags to one sheet of the excel report in output/,
  the report a field team would actually read.

  Files 1 (import), 2 (duplicates) and 7 (dashboard) are COMPLETED, as a
  model of the style we use. Files 3-6 contain "YOUR TURN" stubs for you to
  complete DURING the exercise, using the DQAP your table just filled in.

FOR THIS TO WORK CORRECTLY, EDIT THE FILE PATHS IN SECTION 2 TO MATCH YOUR
COMPUTER (or simply cd into this folder before running - see the fallback)

--------------------------------------------------------------------------------
	1 Select parts of the code to run
------------------------------------------------------------------------------*/

	local import		1
	local duplicates	1
	local missingness	1
	local outliers		1
	local constraints	1
	local surveylogic	1
	local dashboard		1

/*------------------------------------------------------------------------------
	2 Set file paths
------------------------------------------------------------------------------*/

	* Enter the file path to your local clone of this repository
	* Type 'di c(username)' to see the name of your machine
	if c(username) == "David Torres" {
		global github	"C:/Users/David Torres/GitHub/a-ww-hfc2026"
	}
	else if c(username) == "username" {
		global github	"C:/Users/username/GitHub/a-ww-hfc2026"
	}

	* No username match? We assume Stata is already cd'd into this folder.
	* This is also how you run the exercise WITHOUT git: download the ZIP
	* from GitHub, extract it, cd into the folder, and run main.do as is.
	if "$github" == "" global github "`c(pwd)'"

	global	code		"${github}/code"
	global	data		"${github}/data"
	global	doc			"${github}/documentation"
	global	output		"${github}/output"

	* Raw dataset name and today's HFC report
	global	data_hwq	"household_water_fake_raw"

	global current_date  : di %tdCCYY_NN_DD date("$S_DATE","DMY")
	global current_year  : word 1 of $current_date
	global current_month : word 2 of $current_date
	global current_day   : word 3 of $current_date
	global today : di "$current_year-$current_month-$current_day"

	global	hfc_excel		"${output}/${today}_HFC_Household_Water.xlsx"
	global	hfc_template	"${doc}/HFC_Report_Template.xlsx"

/*------------------------------------------------------------------------------
	3 Initial settings
------------------------------------------------------------------------------*/

	* Find user-written commands in GitHub
	sysdir set  PLUS "${code}/ado"

	adopath ++  PLUS
	adopath ++  BASE

	* Set initial configurations as much as allowed by Stata version
	ieboilstart, v(15.1)
	`r(version)'

	* Start today's report from the FORMATTED TEMPLATE. The do-files write
	* raw data into hidden data_* sheets; the visible sheets are pre-formatted
	* and pull everything through formulas, so the report is pretty the moment
	* you open it in Excel. (This is why every export uses sheetmodify.)
	copy "${hfc_template}" "${hfc_excel}", replace

/*------------------------------------------------------------------------------
	4 Run code
------------------------------------------------------------------------------*/

**## 4.1 Import
/*------------------------------------------------------------------------------
		Loads the fake raw data (form-exact names, numeric-coded), derives
		survey_date / duration_min, and starts the report's coverage sheet

  Inputs:   data/raw/household_water_fake_raw.csv
  Outputs:  data/raw/household_water_fake_raw_use.dta
            report sheets data_00, data_00b
------------------------------------------------------------------------------*/

	if `import' do "${code}/1-import.do"

**## 4.2 Duplicates                                        [COMPLETED EXAMPLE]
/*------------------------------------------------------------------------------
		Detects duplicates in the household identifier and lists each case
		so the field team can confirm which visit was real

  Inputs:   data/raw/household_water_fake_raw_use.dta
  Outputs:  report sheet data_01
------------------------------------------------------------------------------*/

	if `duplicates' do "${code}/2-duplicates.do"

**## 4.3 Missingness
/*------------------------------------------------------------------------------
		Missing values in key variables, overall and BY ENUMERATOR.
		Consent is done for you; the water-storage module (D) is your turn

  Inputs:   data/raw/household_water_fake_raw_use.dta
  Outputs:  report sheet data_02
------------------------------------------------------------------------------*/

	if `missingness' do "${code}/3-missingness.do"						  // <------------ YOUR TURN

**## 4.4 Outliers
/*------------------------------------------------------------------------------
		Implausible values in key numeric variables (storage_time - careful
		with the 99 code -, hh_size, child_age_*)

  Inputs:   data/raw/household_water_fake_raw_use.dta
  Outputs:  report sheet data_03
------------------------------------------------------------------------------*/

	if `outliers' do "${code}/4-outliers.do"							  // <------------ YOUR TURN

**## 4.5 Constraints
/*------------------------------------------------------------------------------
		Violations of the questionnaire's valid ranges (resp_age,
		treat_chlorine, treat_boil, storage_time's 0-72-or-99 rule, and the
		relational hh_children <= hh_size)

  Inputs:   data/raw/household_water_fake_raw_use.dta
  Outputs:  report sheet data_04
------------------------------------------------------------------------------*/

	if `constraints' do "${code}/5-constraints.do"						  // <------------ YOUR TURN

**## 4.6 Survey logic
/*------------------------------------------------------------------------------
		Skip patterns (D1 -> rest of D; diarrhea_2d -> diarrhea_7d in the
		children roster) and logical consistency (resp_age vs resp_hh_head)

  Inputs:   data/raw/household_water_fake_raw_use.dta
  Outputs:  report sheet data_05
------------------------------------------------------------------------------*/

	if `surveylogic' do "${code}/6-surveylogic.do"						  // <------------ YOUR TURN

**## 4.7 Enumerator dashboard                              [COMPLETED EXAMPLE]
/*------------------------------------------------------------------------------
		Productivity and duration dashboard by enumerator; flags enumerators
		whose average duration is far below the team median

  Inputs:   data/raw/household_water_fake_raw_use.dta
  Outputs:  report sheet data_06
------------------------------------------------------------------------------*/

	if `dashboard' do "${code}/7-dashboard.do"

************************************************************ End of main do-file
