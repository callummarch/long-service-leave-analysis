# ABS TableBuilder table specifications

Both tables were built in ABS TableBuilder on 19 December 2026 and are saved in the author's TableBuilder account under *My saved tables*. The downloads in `data/raw/abs_tablebuilder/` are unedited apart from their file names (TableBuilder names downloads by timestamp: Table A was `table_2026-12-19_11-18-54.xlsx`, Table B `table_2026-12-19_11-19-16.xlsx`).

- **Dataset:** Participation, Job Search and Mobility, 2015 to 2026 (ABS TableBuilder)
- **Summation:** Weighted count of persons (thousands)
- **Filter:** Status in employment of current main job = Employee (excludes owner managers and contributing family workers)
- **Wafers:** Labour market region (SA4) of usual residence, top level (states and territories), plus Total
- **Columns:** Reference year, February 2015 to February 2026

Custom ranges are built from the continuous variable *Duration of employment in current main job (months)* (Summation options > Parameters > Range). The variable is top-coded at 240 months.

## Table A: `LSL_A_employees_7yr_10yr_split_by_state_2015-2026`

File: `A_employees_7yr_10yr_split_by_state_2015-2026.xlsx`

Rows: two custom ranges, nested.

| Range | Settings | Categories (months) |
|---|---|---|
| Seven year split | From 83, To 167, increment 84 (default operators) | 0–83, 84–167, 168+ |
| Ten year split | From 120, To 240, increment 120 (From ≤, To <) | 0–119, 120–239, 240+ |

Used for every tenure figure in the essay.

## Table B: `LSL_B_employees_single_year_tenure_by_state_2015-2026`

File: `B_employees_single_year_tenure_by_state_2015-2026.xlsx`

Rows: custom range *Tenure single years*, From 11, To 239, increment 12 (default operators), giving 0–11, 12–23, …, 228–239 and 240+ months.

Used only as a robustness check on Table A (`output/graph1_check_single_year_table.csv`).

## Notes

- Cells are randomly perturbed by the ABS, so components may not sum to totals and the two tables differ slightly.
- Each download also contains RSE (relative standard error) sheets for every cell.
- State is place of usual residence, not place of work.
