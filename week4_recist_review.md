# Week 4 – Tumour response (RECIST 1.1)

## Clinical interpretation

- The ORR (best overall response of CR or PR, ITT population) was 99.3% with Drug X (133/134; 95% CI 95.9–100.0), 94.8% with placebo (127/134; 95% CI 89.5–97.9) and 99.2% with the combination (131/132; 95% CI 95.9–100.0). No patient had a best overall response of PD or NE.
- In patients with measurable disease at baseline (n = 203), the best percentage change in the sum of target lesion diameters was between 0% and −30% in most patients, with no relevant differences between arms in depth of tumour shrinkage.
- Individual trajectories over time showed no consistent pattern of sustained shrinkage or progression in any arm.
- Efficacy cannot be assessed: the reported responses are inconsistent with the tumour measurements (see Data review findings), and an ORR of 95% with placebo is not plausible.

## Data review findings

- **Responses inconsistent with measurements:** 275 of 391 patients with a best overall response of CR or PR (70%) never reached a 30% reduction in the sum of diameters; no patient reached −100%, although 336 have a CR. In patient id-105, no visit-level response matches the measurements (e.g. CR with a sum of 141.6 mm). Given the scale, escalate to Data Management and the study team to review the RECIST assessments.
- **Responses at pre-treatment visits:** all 800 visit-level responses at screening and baseline are recorded as SD, and 9 patients have their best overall response "achieved" at screening. Review the derivation with programming so that pre-treatment visits are excluded from the BOR.
- **Baseline not traceable:** in patient id-105, the baseline-flagged record (ABLFL = Y) has no value, but BASE is 167.4 mm, which matches no record (screening: 171.4 mm). Query to programming and check whether this affects all patients.
- **Nadir includes post-progression values:** the derived post-baseline minimum (DTYPE = "MINIMUM") uses visits after PD (e.g. id-105), which overstates tumour shrinkage. Review the derivation with programming.
- **Measurements without measurable disease:** patients with BMEASIFL = N (no measurable disease at baseline) have post-baseline sums of diameters. Query to Data Management.

## Limitations

- Data are synthetic: responses and tumour measurements appear to have been generated independently, so efficacy results are not interpretable.
- Best change from baseline in the waterfall plot uses the derived nadir, which includes post-progression values; true tumour shrinkage is likely smaller.
- Response confirmation and the duration of response could not be assessed with the variables reviewed.