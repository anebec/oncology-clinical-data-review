# Week 5 – Survival analysis

## Clinical interpretation:
- Median OS was not reached with Drug X or placebo and was 9.4 months with combination; OS at 12 months was 56.7%, 56.7% and 47.7% respectively
- In the primary stratified Cox analysis, OS with Drug X did not differ from placebo (HR 0.99, 95% CI 0.69–1.43). The combination was associated with 30% higher risk of death, but the difference was not statistically significant (HR 1.30, 95% CI 0.921.85; p=0.14). The unstratified analysis gave consistent results.
- Median PFS was 8.6 months with Drug X, 8.4 months with placebo and 7.6 months with the combination. Stratified HRs versus placebo were 0.89 (95% CI 0.65–1.22; p = 0.48) for Drug X and 1.26 (95% CI 0.93–1.70; p = 0.14) for the combination.
- The combination showed a consistent but non-significant trend towards worse outcomes in both OS and PFS, alongside a higher rate of grade ≥3 TEAEs (week 2). In a real study this pattern would warrant review by the study team and the DSMB. In this dataset, however, survival results are not interpretable because of the inconsistencies described below. 

## Data review findings
- **Duration of response for non-responsders:** CRSD has a record for all 400 patients, including the 9 with a best overall response of SD. In patient id-128, duration of response equals OS (78 days), which is not possible, as response duration starts at the date of response. Action: confirm the best overall response of the 9 SD patients; if correct, escalate to DM to review the CRSD derivation.
- **Deaths inconsistent between ADSL and ADTTE**: 173 of 400 patients (43%) have contradictory death information: 144 are alive in ADSL (DTHFL=N) but have a death event for OS; and 29 died in ADSL but are censored for OS. Action: escalate to DM and bio-statistics. Check if death date match.
- **Check with no issues:** PFS<=OS in all patients. 
- **Time scale inconsistent between ADTTE and ADSL:** Maximum OS follow-up is about 16 months, whereas ADSL records deaths up to study day 1100 (36 months). For example, patient ID-128 has OS of 78 days but died on study day 1105 according to ADSL. As this affects the whole study, escalate to DM and Biostatistics to review the derivation of time-to-event variables.

## Limitations
- Data are synthetic and randomly generated, so the survival results do not reflect a true treatment effect.
- Because of the inconsistencies in death status and timing between ADSL and ADTTE, the OS and PFS results are not reliable.
- All deaths occur within the first 10 months and follow-up is limited to about 16 months, so we cannot analyse the long-term survival.
- The proportional hazards assumption of the Cox model (a constant HR over time) was not formally tested.