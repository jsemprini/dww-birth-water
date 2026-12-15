# Public Water Treatment and Birth Outcomes in Iowa: Evidence from the World's Largest Nitrate Removal Facility

**Jason Semprini, PhD, MPP | Des Moines University, Department of Public Health**

This repository contains the birth-record data, nitrate removal facility operation data, and Stata analytical code used to examine the association between early prenatal exposure to operation of the Des Moines nitrate removal facility and birthweight and gestational age outcomes in Iowa (1992-2004).

## Data sources

- **Birth records:** National Center for Health Statistics (NCHS), publicly available natality files, 1992-2004. See the [Vital Statistics Online Data Portal](https://www.cdc.gov/nchs/data_access/VitalStatsOnline.htm) for original data files and annual documentation.
- **Facility operation:** Historical monthly counts of days of operation (1991-2004), provided by Jeff Mitchell at Des Moines Water Works in September 2024. These data are contained in `DWW-Operation_Months.xlsx`.

## Repository contents

| File | Description |
| --- | --- |
| `dww-analyticdata-1.csv` | Birth-record data, part 1 (162,959 records). |
| `dww-analyticdata-2.csv` | Birth-record data, part 2 (162,959 records). |
| `dww-analyticdata-3.csv` | Birth-record data, part 3 (162,960 records). |
| `DWW-Operation_Months.xlsx` | Monthly nitrate removal facility operation days, 1991-2004. |
| `1-final-analysis2026.do` | Sample construction, variable definitions, primary regressions, sensitivity analyses, placebo tests, and subgroup analysis blocks. |
| `1-final-balance2026.do` | Descriptive comparisons of Polk County and other included counties, and adjusted maternal education comparisons. |
| `1-final-bootstrap_sens-2026.do` | Wild cluster bootstrap inference, including 9,999 replications with Webb weights and seed 12345. |
| `1-final-seasonal_sens-2026.do` | Sensitivity analysis adding county-by-month fixed effects. |

## Birth-record data and variable definitions

The three CSV files are consecutive parts of a single harmonized dataset containing 488,878 individual birth records and 37 columns. Append all three files before applying the analytical sample restrictions. The scripts exclude suppressed county geocodes (`fips == 19999`), missing birthweight or gestational age, birthweight below 500 grams, and gestational age below 21 weeks. The resulting analytical sample contains 171,098 births across six Iowa counties.

| Variable(s) | Description |
| --- | --- |
| `fips`, `restatus` | County FIPS code and residence status. Polk County is identified by FIPS 19153. |
| `year`, `month`, `date`, `conception` | Birth year and month, constructed birth date, and estimated conception date. Conception timing is estimated using birth timing and gestational age. |
| `bw`, `dgestat` | Birthweight in grams and gestational age in weeks. |
| `meduc`, `mage8`, `mager9`, `mrace`, `frace`, `fage11`, `mar` | Maternal education, age, maternal and paternal race, paternal age, and marital status. |
| `alcohol`, `cigarettes`, `tobuse`, `wtgain_rec`, `birth_attend`, `csex`, `dmeth_rec`, `dplural` | Pregnancy-related behaviors, maternal weight gain, birth attendant, infant sex, delivery method, and plurality. |
| `tbo_rec`, `priordead`, `priorlive`, `priorterm` | Birth order and prior pregnancy history. `priorterm` includes prior pregnancy loss or termination (spontaneous or induced). |

The do-files construct the binary exposure indicator `dww` for Polk County residents (`fips == 19153` and `restatus == 1`) with estimated conception during March-July of 1992, 1995, 1998, 1999, 2001, 2002, or 2003. This indicator represents exposure to facility operation based on residence and conception timing, rather than a measured individual nitrate concentration. There are 16,834 exposed births in the analytical sample.

The following mutually exclusive binary outcomes are generated separately for birthweight and gestational age:

| Birthweight outcome | Definition | Gestational age outcome | Definition |
| --- | --- | --- | --- |
| `vlbw` | <1,500 g | `vptb` | <32 weeks |
| `lbw` | 1,500-2,499 g | `ptb` | 32-36 weeks |
| `nbw` | 2,500-4,000 g | `ntb` | 37-42 weeks |
| `hbw` | >4,000 g | `ltb` | >42 weeks |

See the do-files and annual NCHS documentation for additional variable coding and recoding conventions. The derived variable `prior_ptb` is constructed from `priorterm` and represents prior pregnancy loss or termination, not prior preterm birth.

## Running the analysis

Analyses were conducted in **Stata 18**. Download all repository files to the same working directory. Install the following user-written packages if needed:

```stata
ssc install ftools
ssc install reghdfe
ssc install estout
ssc install boottest
```

The do-files reference a combined file named `dww-analyticdata.csv`. Reconstruct it from the three CSV parts before running the analyses. The following Stata code imports all columns as strings for assembly, preserving the original CSV representations, and exports one combined CSV for the analytical scripts to import.

```stata
* Set the working directory to the downloaded repository
* cd "path/to/dww-birth-water"

tempfile p1 p2 p3
forvalues i = 1/3 {
    import delimited using "dww-analyticdata-`i'.csv", ///
        clear varnames(1) stringcols(_all)
    save "`p`i''", replace
}
use "`p1'", clear
append using "`p2'" "`p3'"
assert _N == 488878
export delimited using "dww-analyticdata.csv", replace
```

Run the relevant analysis blocks from the four do-files, using `import delimited using "dww-analyticdata.csv", clear` to load the combined data. For individual blocks, retain the derived variables created during data preparation (including `m_some` for some-college education and `con_my` for grouped conception year-month in the baseline subgroup block). The main do-file includes the corresponding definitions.

The primary models are linear probability regressions with county-by-year and year-by-month fixed effects, categorical covariates, and county-clustered standard errors. Additional blocks implement logistic regression with marginal effects, alternative variance estimation, sample restrictions, gestational age adjustment for birthweight outcomes, falsification tests, and exploratory subgroup analyses. The archived subgroup export blocks include the some-college education estimates. Regression coefficients and confidence intervals are reported on a 0-1 probability scale; multiplying by 100 converts them to percentage points.

## Citation and contact

Public preprint: [medRxiv, version 1 (2025)](https://www.medrxiv.org/content/10.1101/2025.05.06.25327112v1). DOI: [10.1101/2025.05.06.25327112](https://doi.org/10.1101/2025.05.06.25327112).

Please cite the public preprint when using these data or code. The repository includes analytical materials prepared after the initial preprint version.

Questions: Jason Semprini, PhD, MPP ([jsemprini@dmu.edu](mailto:jsemprini@dmu.edu)).
