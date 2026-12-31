# Identities and Public Policies: Unexpected Effects of Political Reservations for Women in India

[Cassan and Vandewalle (2021), World Development](https://doi.org/10.1016/j.worlddev.2021.105408) · [Exhibit ledger](reproduction/exhibits.csv) · [Original source](https://doi.org/10.3886/E130324)

**Did construction under reserved councils align more closely with women’s preferences?** The Table 4 slope difference is −0.475 (SE 0.190), consistent with the reported −0.48 (0.19). Table 11 fits 20,322 observations against 20,332 in print. The public constructed files cannot establish how the omitted survey records were processed.

**Coverage.** 16 numbered exhibits mapped. Of 72 selected estimate, standard error and sample comparisons, 70 match all three and 2 differ on at least one. The release directs users to set the path in 0_0_reserv_master.do. No Stata executable on PATH. Original REDS and NES interviews unavailable. This is a local assessment of the available materials. No native run is certified.

## Reproduce

Obtain [ICPSR 130324 V1.1](https://doi.org/10.3886/E130324) under its access conditions. Run `./reproduction/run.sh /path/to/ICPSR_130324-V1.1.zip` or place the original ZIP under `data/external/` and run `./reproduction/run.sh`. The script verifies the nested deposit and four constructed files. The [manifest](upstream/icpsr_130324_v1_1/manifest.csv) identifies the ZIP and its extracted contents.

Use the [recorded environment](reproduction/environment/versions.txt) and run commands from the repository root. [Coverage and tolerances](reproduction/README.md) · [Earlier review](https://github.com/in-rolls/quota_spending_review/tree/8317c790dac1be69b4662f7d05229618585f4b0d). The tag `upstream_v1` identifies the archive or intake manifest.
