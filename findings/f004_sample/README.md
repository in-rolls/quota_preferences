# Attitude survey sample

[Table 11, columns 1 and 2](https://doi.org/10.1016/j.worlddev.2021.105408) · Reporting · [Earlier discussion](https://github.com/in-rolls/quota_spending_review/pull/3)

Table 11 studies attitudes toward women in politics in a separate survey. Both columns report 20,332 observations. The entire deposited `gender_politics.dta` has 20,325 rows. Three lack age and age squared, leaving 20,322 in both fits. The first seven missing records cannot be explained by complete-case filtering within the supplied file. Which version produced the paper remains unresolved. The high-caste estimates still round to .02 and .03. This check does not concern the REDS construction sample.

## Reproduce

From the root, follow the [baseline instructions](../../README.md#reproduce) and run `Rscript --vanilla findings/f004_sample/check.R`. The [script](check.R) rebuilds these results and runs the assertions at the end. The [baseline ledger](../../reproduction/exhibits.csv) distinguishes the source workflow from independent calculations.

[sample](results/sample.csv)
