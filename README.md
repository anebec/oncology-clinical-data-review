# Oncology Clinical Data Review in R

## Overview

Independent learning project in R reviewing the medical data of a simulated oncology study. Data was taken from synthetic CDISC AdaM datasets from the package random.cdisc.data, with no real patient data.

## Reports

- [Final medical data review report](https://anebec.github.io/oncology-clinical-data-review/informe_final.html)
- [Patient profiles (3 patients)](https://anebec.github.io/oncology-clinical-data-review/perfiles_pacientes.html)

## What I did

- **Data structure and study design:** explored CDISC ADaM datasets (ADSL, ADAE, ADLB, ADRS, ADTR, ADTTE), defined analysis populations (ITT and safety) and checked randomisation balance and stratification.
- **Safety review:** built TEAE summary tables by arm (patient-level incidence, CTCAE grade, seriousness, relationship, discontinuation), a listing of grade ≥3 events, and assessed potential safety signals against placebo.
- **Laboratory:** checked data integrity (duplicates, change-from-baseline, derivation, values after death), reviewed out-of-range values, CTCAE laboratory grades and shifts from baseline (CRP, ALT, IgA), plotted mean change from baseline by arm and visit, and built a prioritised list of patients for query or clinical follow-up based on explicit criteria.
- **Tumour response (RECIST 1.1):** summarised best overall response and objective response rate with 95% CIs by arm, built waterfall and spider plots, and checked the consistency between reported responses and tumour measurements.
- **Survival analysis:** built Kaplan-Meier curves with risk tables for OS and PFS, compared arms with the log-rank test, estimated hazard ratios vs placebo with unstratified and stratified Cox models, and checked the consistency of death and censoring data between ADSL and ADTTE.
- **Patient profiles:** built patient profiles in Quarto with reusable R functions (AE timeline, laboratory values, tumour response and survival) for one reference patient and two patients with data issues.
- **Final report:** wrote a medical data review report in Quarto covering safety, efficacy, prioritised data review findings, questions for the study team and limitations.

## Key findings

The review identified data issues that would require queries or escalation in a real study: **Death status inconsistency:** 173 of 400 patients (43%) have contradictory death information between ADSL and ADTTE. **Fatal TEAEs in patients alive:** 221 patients have at least one grade 5 TEAE, of whom 183 are recorded as alive. **Tumour responses inconsistent with measurements:** 70% of patients with a complete or partial response never reached a 30% reduction in tumour size.

## Repository structure

| File | Content |
|------------------------------------|------------------------------------|
| `00_setup.R` | Setup and check of available datasets |
| `01_estructura_datos.R`, `02_demografia.R` | Data structure, study design and demographics |
| `03_seguridad_AEs.R`, `04_tabla_seguridad.R` | Safety review: TEAE tables and grade ≥3 listing |
| `05_laboratorio.R` to `07_lista_priorizada.R` | Laboratory review and prioritised query list |
| `08_recist.R`, `09_waterfall_spider.R` | Tumour response (RECIST 1.1) |
| `10_supervivencia.R`, `11_logrank_cox.R` | Survival analysis (Kaplan-Meier, log-rank, Cox) |
| `12_perfil_paciente.R`, `perfiles_pacientes.qmd` | Patient profiles |
| `informe_final.qmd` | Final medical data review report |
| `week1_` to `week5_*.md` | Weekly review notes |
| `output/` | Tables, figures and listings |

## How to reproduce

- R 4.6.1 and Quarto (included in recent RStudio versions).
- Packages: `dplyr`, `tidyr`, `ggplot2`, `gtsummary`, `gt`, `knitr`, `survival`, `ggsurvfit` and `random.cdisc.data`.
- Run the scripts in numerical order, then render `perfiles_pacientes.qmd` and `informe_final.qmd`. \## Data Synthetic CDISC ADaM datasets from the R package `random.cdisc.data`. No real patient data were used.

## Limitations

Data are synthetic and randomly generated, so results do not reflect a real treatment effect, and several datasets contain internal inconsistencies (identified as part of the review). Analyses are descriptive and were done as a learning exercise.

## Author

Ane - [LinkedIn](https://www.linkedin.com/in/ane-becerril-iraola/)

