# Identities and Public Policies: Unexpected Effects of Political Reservations for Women in India

[Cassan and Vandewalle (2021), World Development](https://doi.org/10.1016/j.worlddev.2021.105408) · [Exhibit ledger](reproduction/exhibits.csv) · [Original source](https://doi.org/10.3886/E130324)

**Did construction under reserved councils align with women's preferences?** Residents reported their priorities after the projects were built. Measuring preferences in other villages roughly halves the estimated relationship on the same sample.

| Responses used for preferences in 141 villages | Construction contrast | 95% interval |
|---|---:|---:|
| Whole district | −5.62 | −9.91 to −1.32 |
| Other villages in the district | −2.71 | −7.07 to +1.66 |

The numbers show how the reserved-minus-open gap in street construction coverage changes, in percentage points, when men's relative preference for a good rises by ten points. The paired change is +2.91 points (95% interval +0.51 to +5.32). Other villages may measure local needs less accurately. [Timing, interpretation and calculations](findings/f001_preferences/README.md).

**Coverage.** 16 numbered exhibits mapped. Of 72 selected estimate, standard error and sample comparisons, 70 match all three and 2 differ on at least one. The release directs users to set the path in 0_0_reserv_master.do. No Stata executable on PATH. Original REDS and NES interviews unavailable. This is a local assessment of the available materials. No native run is certified.

## Findings

[PR 1](https://github.com/in-rolls/quota_preferences/pull/1) records the baseline. Each check starts from that comparison. The ranking prioritizes consequences for the main claim, then secondary outcomes and reporting details. Unresolved explanations are listed separately.

| Rank | Finding and evidence | Implication |
|---|---|---|
| 1 | [Retrospective preferences](https://github.com/in-rolls/quota_preferences/issues/2) · [PR 3](https://github.com/in-rolls/quota_preferences/pull/3) · [Files](findings/f001_preferences/README.md) | With the same 231 village terms, using other villages’ preferences moves the construction contrast from −5.62 to −2.71 points. Maintenance moves little. |
| 2 | [Direction of construction changes](https://github.com/in-rolls/quota_preferences/issues/4) · [PR 5](https://github.com/in-rolls/quota_preferences/pull/5) · [Files](findings/f002_direction/README.md) | The +2.44-point slope under reservation differs from the reservation contrast. The latter is +0.03 points at the average gap. |
| 3 | [Direct changes in reservation](https://github.com/in-rolls/quota_preferences/issues/6) · [PR 7](https://github.com/in-rolls/quota_preferences/pull/7) · [Files](findings/f003_switches/README.md) | Only 28 villages switch directly between open and women-reserved terms. The within-good result there is imprecise. |
| 4 | [Attitude survey sample](https://github.com/in-rolls/quota_preferences/issues/8) · [PR 9](https://github.com/in-rolls/quota_preferences/pull/9) · [Files](findings/f004_sample/README.md) | Table 11 lists 20,332 observations. The archive has 20,325 and both models use 20,322. Rounded coefficients are unchanged. |

## Reproduce

Obtain [ICPSR 130324 V1.1](https://doi.org/10.3886/E130324) under its access conditions. Run `./reproduction/run.sh /path/to/ICPSR_130324-V1.1.zip` or place the original ZIP under `data/external/` and run `./reproduction/run.sh`. The script verifies the nested deposit and four constructed files. The [manifest](upstream/icpsr_130324_v1_1/manifest.csv) identifies the ZIP and its extracted contents.

Use the [recorded environment](reproduction/environment/versions.txt) and run commands from the repository root. [Coverage and tolerances](reproduction/README.md) · [Earlier review](https://github.com/in-rolls/quota_spending_review/tree/8317c790dac1be69b4662f7d05229618585f4b0d). The tag `upstream_v1` identifies the archive or intake manifest.

Install R with testthat, fixest, dplyr, digest and haven. After the baseline above succeeds, run every finding from the repository root. The loop stops at the first failed check.

```sh
for script in findings/*/check.R; do
  Rscript --vanilla "$script" || exit 1
done
```

### Refit both preference measures after each village deletion

[The two construction estimates stay apart through all 141 village deletions.](findings/f005_influence/README.md) · [Issue 11](https://github.com/in-rolls/quota_preferences/issues/11)
