# documentation/

- `Household_Water_Questionnaire.docx` — paper rendering of the instrument
  ("Household Water Questionnaire - V1"), with variable names and valid ranges.
- `HFC_Report_Template.xlsx` — the FORMATTED report template. `main.do` copies
  it into `output/` at the start of every run; the do-files write raw rows
  into its hidden `data_*` sheets and the visible sheets format everything
  through formulas. Don't edit the template unless you know which formulas
  point where.
