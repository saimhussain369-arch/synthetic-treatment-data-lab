# Synthetic treatment-data lab (R)

**Question:** if researchers need to write and debug code on sensitive drug-treatment monitoring data they cannot see, can you hand them a *synthetic* stand-in that behaves like the real thing, and can you check that what they publish is safe?

This project works through that end to end in R, on **fully simulated data**. No real person and no real NDTMS record is used. Field names and categories (age band, primary substance, referral source, treatment outcome, waiting time) follow the kind of fields published in national drug-treatment reporting.

## Pipeline
| Step | Script | What it does |
|---|---|---|
| 1 | `R/01_make_reference.R` | Simulates a 20,000-client "reference" file with realistic structure (e.g. opiate clients complete less often, longer waits lower completion). Stands in for the sensitive original. |
| 2 | `R/02_synthesise.R` | Builds the synthetic release by sequential conditional resampling: each variable is drawn given those already synthesised, so relationships survive but no client is copied. |
| 3 | `R/03_utility_and_risk.R` | **Utility:** compares distributions and refits the same logistic model on both files. **Risk:** counts records unique on quasi-identifiers and exact matches to the reference. |
| 4 | `R/04_output_check.R` | Acts as an output checker: suppresses cells under 10, rounds the rest to 5, and returns RELEASE / REVISE for a requested table. |

Run everything with `./run_all.sh` (base R only).

## What I found
- **First pass lost real effects.** I synthesised the outcome from only substance and housing need. Distributions matched (total variation distance under 0.01) but the model on the synthetic file lost the age 55+ effect (0.44 became 0.05) and every referral effect. See `output/run_log_v1_first_pass.txt`.
- **Fix:** synthesise the outcome conditional on *all* its predictors. Age 55+ recovered (0.42 vs 0.44) and referral effects came back within 0.07. See `output/run_log_v2.txt` and `output/model_comparison.csv`.
- **Still imperfect:** I had to band waiting days to condition on them, which flattened that coefficient (-0.042 became -0.030, confidence intervals no longer overlap). The honest lesson is that utility depends on what the analyst will model.
- **Risk is real.** About 1,100 synthetic rows are identical to a reference row because the categorical space is small. With coarse variables, exact matches are not proof of leakage but they show why disclosure checks cannot be skipped.
- **Output check:** a request for non-White clients by region and substance produced 13 of 32 cells under 10, so the checker returns REVISE.

## Limits
- The reference file is simulated, so it shows the method, not real-world fidelity.
- The method is simple resampling, not a full tool such as synthpop or a formal privacy guarantee (e.g. differential privacy).

## Next
Add a CART-based synthesiser, a nearest-neighbour distance risk measure, and equivalent SPSS and Stata syntax for the model so researchers on any package can reproduce it.
