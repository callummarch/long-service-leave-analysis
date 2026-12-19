# long-service-leave-analysis

Data and R code behind the essay *Australia's Hidden Job Switching Tax* (Callum March, Inflection Points). Running the code from the raw files reproduces every figure in Graph 1, Graph 2 and Table 1.

## Run it

Requires R (4.1 or later) with `readxl`, `dplyr`, `tidyr`, `readr`, `stringr` and `ggplot2`.

```r
install.packages(c("readxl", "dplyr", "tidyr", "readr", "stringr", "ggplot2"))
```

From the repository root:

```sh
Rscript R/00_run_all.R
```

Results are written to `output/`.

## What each script reproduces

| Script | Essay item | Key results |
|---|---|---|
| `R/01_tenure_graph1.R` | Graph 1; "around one in four employees" (footnote 5) | 25.3% of employees past their jurisdiction's forfeit cliff, Feb 2026 (29.1% in seven-year jurisdictions, 22.0% in ten-year); 24.8–27.7% over 2015–2026 |
| `R/02_working_days_graph2.R` | Graph 2 (working days) | Australia 228.9 working days now, 225.7 under the proposal; OECD median 228 |
| `R/03_lsl_value_table1.R` | Table 1 (value at forfeit cliff) | e.g. Victoria 6.07 weeks × $2,041.10 = $12,400 |

## Data

All files in `data/raw/` are unedited downloads from the original source.

| Folder | Source | Licence |
|---|---|---|
| `data/raw/abs_tablebuilder/` | ABS, *Participation, Job Search and Mobility, Australia, 2015 to 2026*, TableBuilder, accessed 19 Dec 2026. Table specifications in [`docs/tablebuilder_spec.md`](docs/tablebuilder_spec.md) | CC BY 4.0 |
| `data/raw/oecd/` | OECD Family Database, *PF2.3 Additional leave entitlements of working parents*, Table PF2.3.A (updated January 2020) | OECD terms |
| `data/raw/abs_awe/` | ABS, *Average Weekly Earnings, Australia, May 2026*, Tables 13a–13h (original series) | CC BY 4.0 |

`data/manual/` holds the inputs that are not downloaded:

- `lsl_rules.csv`: vesting periods, accrual rates and forfeit cliffs by jurisdiction, from state and territory long service leave legislation (summarised by the Fair Work Ombudsman). South Australia and Western Australia vest at 10 years but pay out pro rata on most exits from 7 years, so their forfeit cliff is treated as 7 years.
- `assumptions.csv`: parameters for Graph 2, including Australia's 10 public holidays (OECD lists 8) and the 25% share of long service leave assumed to vest.

## Method notes and caveats

**Graph 1**
- Employees only. Owner managers do not accrue long service leave.
- A snapshot of current jobs, not completed tenures. It is not the share of jobs that eventually reach the cliff, and it is a lower bound for the share of accrued leave that vests.
- State is place of residence, not place of work.
- The employee count includes some workers covered by portable or Commonwealth schemes.
- Shares are computed by summing counts across states, not by averaging state shares.

**Graph 2**
- Working days = 260 less statutory annual leave, public holidays and (for Australia) workforce-weighted long service leave.
- Where the OECD gives a range of public holidays (Germany 10–13, Cyprus 14–17), the maximum is used.

**Table 1**
- Value = forfeit cliff (years) × weekly accrual × full-time adult average weekly ordinary time earnings (persons), May 2026.

## Licence

Code: MIT. ABS data: CC BY 4.0 (© Commonwealth of Australia). OECD data: see OECD terms and conditions.
