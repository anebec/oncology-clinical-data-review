# Week 3 – Laboratory review

## Clinical interpretation

- Mean change from baseline in ALT ranged from −2.9 to +1.5 U/L across arms and visits, with no clinically relevant trend and no value above the ULN; no hepatic signal was identified.
- At least one post-baseline high CRP value was observed in 51–59% of patients per arm. The rate was highest with Drug X but lowest with the combination, so no consistent treatment-related pattern was seen.
- Shifts from normal at baseline to high post-baseline occurred in 35–44% of patients for CRP and 46–48% for IgA, without consistent differences between arms.
- Overall, no laboratory safety signal was identified. Interpretation is limited by the parameters available and by the synthetic nature of the data (see Limitations).

## Query and follow-up list

Prioritisation criteria: (1) CTCAE grade 4 values; (2) values normal at baseline and high at two or more post-baseline visits. Each patient appears once, at the highest priority met. Queries target implausible baseline values.

- Queries: 29 patients with baseline ALT < 5 U/L and < 50% of the screening value.
- Priority 1 follow-up: 74 patients with at least one grade 4 value (CRP or IgA).
- Priority 2 follow-up: 63 patients normal at baseline and high at ≥ 2 visits (a further 32 patients meet both criteria and are listed as priority 1).
- Full list: output/lista_priorizada_laboratorio.csv

## Data review findings

- **Implausible baseline values:** 29 patients have baseline ALT below 5 U/L and less than half the screening value (e.g. 0.5–5.0 U/L vs 8–34 U/L). As baseline drives every change from baseline, query to confirm these values.
- **Negative CTCAE grades for ALT:** 374 low ALT values are graded −1 to −4 (151 grade −3/−4), although CTCAE only grades ALT increases. Systematic derivation error in ATOXGR: review with Data Management / programming.
- **Unrealistic reference ranges:** 436 CRP values are flagged as LOW, which has no clinical relevance. Review the reference ranges loaded in the database with Data Management.
- **Checks with no issues:** no duplicate records by patient, parameter and visit; CHG correctly derived in all records; no laboratory values after the date of death.

## Limitations

- Data are synthetic; values fluctuate between visits without clinical logic (e.g. CRP shifting from high to low between consecutive visits).
- Only ALT, CRP and IgA are available. AST and bilirubin are missing and no ALT value exceeds the ULN, so hepatotoxicity (including Hy's law) cannot be assessed.
- CTCAE v5 has no grading scale for CRP or IgA; their grades are not clinically interpretable.
- Laboratory data cover only 5 weeks, although treatment lasted up to 3 years, and no visit is missing for any patient, which is unrealistic.
- AE terms are coded, so out-of-range laboratory values cannot be reconciled with reported AEs.