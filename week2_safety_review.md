# Week 2 – Safety review

## Clinical interpretation

1. Of the 400 patients in the safety population, 365 (91.3%) had at least one TEAE, with similar incidence across arms (Drug X 91%, placebo 91.8%, combination 90.9%) in arms A, B, C).
2. 322 patients had at least one grade ≥3 TEAE (80.5%, 77.6-82.6% across arms) and serious TEAEs in 304 (76%; 75.0-77.6%), with no relevant differences between arms.
3. 83 patients had treatment discontinuation due to a TEAE (20.8%; 19.4-22.7% across arms).
4. Three grade ≥3 TEAEs were 4-7 percentage points more frequent in both active arms than in placebo: D.1.1.1.1, B.2.1.2.1, D.1.1.4.2. D.1.1.1.1 is the event of most concern: it shows the largest excess over placebo in both active arms, and a second term from the same SOC (D.1.1.4.2) follows the same pattern. With ~130 patients per arm this may be due to chance, but it should be monitored.
5. Clinical interpretation is limited by major data inconsistencies: 221 patients have at least one grade 5 (fatal) TEAE while only 70 deaths are reported, and no grade 3-4 TEAE is recorded as serious. Fatal and serious event rates are therefore not interpretable.

## Checked, consistent
* All grade 5 TEAEs are marked as SAE.

## Data review findings
- **Fatal TEAEs in patients alive:** 221 patients have at least one grade 5 (fatal) TEAE, of whom 183 are recorded as alive (DTHFL = N). Given the scale, a systematic error is suspected: escalate to Data Management and Pharmacovigilance before raising site queries.
- **Deaths due to TEAE not marked as grade 5**: 15 of the 26 deaths caused by a TEAE have no grade 5 TEAE recorded. Two of 15 patients (id-217, id-380) have no TEAE recorded; and one of the 15 patients the max TEAE grade recorded is 1. Query should be raised: fatal TEAE should be recorded or grade/outcome of the TEAE that cause the death should be corrected.
- **Seriousness inconsistent with grade**: none of the 560 grade 3–4 TEAEs is recorded as serious, while 425 of 1,013 grade 1–2 TEAEs are. Grade and seriousness are distinct criteria, but this inverted pattern is not clinically plausible. As it affects the whole dataset, a systematic issue in the collection or derivation of AESER is suspected: review with Data Management.
- **Fatal TEAE with different end dates**: 101 of the 400 patients have >1 fatal TEAEs with different end dates. This is not possible: fatal outcomes are being recorded twice or/and TEAEs are being reported after patient was dead. As it affects the whole dataset, a systematic issue in the collection or derivation of AESER is suspected: review with Data Management and Pharmacovigilance.
- **Implausible action taken**: 166 TEAEs have action taken "dose increased" and 452 are marked as "not evaluable". Queries should be raised to confirm if the action taken with the treatment due to TEAE is correctly filled.
- **Different TEAEs leading to treatment discontinuation in the same patient**: 96 TEAEs are marked as led to treatment discontinuation; and 83 patients marked as had treatment discontinuation due to TEAE. The dates of the TEATs that led to treatment discontinuation are different between the same patients. This is not possible, so queries should be raised to ask which is the TEAE that let to discontinuation.

## Limitations
* Data are synthetic and randomly generated: between-arm comparisons do not reglect a true treatment effect.
* AE terms and SOCs are cooded (e.g. "dcd D.1.1.1.1"), so the clinical nature of the events cannot be assessed. 
* The composition of the placebo arm (e.g. background therapy) is unknown, which limits the interpretation of AE rates in the control arm.
* All AEs are flagged as treatment-emergent; no pre-treatment AEs are recorded, which is unusual in a clinical trial.
* Because of the inconsistencies described above, rates of fatal and serious TEAEs are not interpretable.