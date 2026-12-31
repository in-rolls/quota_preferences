source("shared/io.R")
study <- "cassanVandewalle2021"
read_cv <- function(name) {
  path <- input(
    "data/derived/cassan_vandewalle/Reservations_data/reservations",
    "constructed data", paste0(name, ".dta")
  )
  zap_labels(read_dta(path))
}
all_goods <- read_cv("preference_regressions")
key <- c("villageid", "panchayat")
goods <- c("water", "sanitation", "roads", "electrification", "street lighting", "communication")
codes <- c(1, 2, 3, 5, 6, 8)
stopifnot(
  nrow(all_goods) == 1734, !anyDuplicated(all_goods[c(key, "item")]),
  setequal(all_goods$item, codes), all(count(all_goods, villageid, panchayat)$n == 6),
  with(all_goods, all(p_res == p_res_g * p_res_caste)),
  with(all_goods, all(construction_dum == (sh_construction > 0))),
  with(all_goods, all(maintenance_dum == (sh_maintenance > 0)))
)
main <- filter(all_goods, p_res == 0)
terms <- distinct(main, villageid, panchayat, districtid, p_res_g, p_res_caste)
stopifnot(nrow(terms) == 270, n_distinct(terms$villageid) == 168, n_distinct(terms$districtid) == 85)
winners <- read_cv("local_governance") |>
  filter(p_elec_winner == 1, p_res == 0, panchayat != 1) |>
  inner_join(terms, by = names(terms), relationship = "one-to-one")
stopifnot(nrow(winners) == 270, !anyNA(winners[c("p_lc", "p_woman")]))
save_table(
  count(winners, p_res_g, p_res_caste, p_lc, p_woman, .drop = FALSE),
  "cassan_winners"
)
# Stata xtreg retains groups with one observation in reported sample sizes.
candidates <- c("total_candidates", "total_candidates_hc", "candidate_hc", "p_hc")
for (j in seq_along(candidates)) {
  winners$y <- winners[[candidates[j]]]
  m <- feols(y ~ p_res_caste + p_res_g | districtid + panchayat,
    winners,
    vcov = ~districtid, fixef.rm = "none"
  )
  record(
    study, "2", candidates[j], m, "p_res_g", c(-.78, -.84, -.31, -.20)[j],
    c(.33, .24, .07, .09)[j], 270, "women"
  )
  record(
    study, "2", candidates[j], m, "p_res_caste", c(-.28, -1.38, -.64, -.50)[j],
    c(.30, .22, .08, .10)[j], 270, "caste"
  )
}
outcomes <- c("sh_construction", "sh_maintenance", "construction_dum", "maintenance_dum")
summary_vars <- c(outcomes, "p_res_g", "p_res_caste", "D_pref_gender", "D_pref_caste")
save_table(bind_rows(lapply(summary_vars, function(name) {
  x <- main[[name]]
  data.frame(name, n = length(x), mean = mean(x), sd = sd(x), min = min(x), max = max(x))
})), "cassan_descriptives")

# Targets are the published gender gap by women's reservation interaction,
# except Table 5 which uses the high minus lower caste gap.
targets <- list(
  "4" = c(-.48, -.33, -.46, -.46, .19, .18, .22, .20, 1620),
  "5" = c(-.20, .01, -.24, -.06, .09, .11, .12, .16, 1620),
  "6" = c(-.48, -.34, -.47, -.47, .19, .18, .22, .20, 1620),
  "7" = c(-.27, -.33, -.35, -.44, .22, .17, .25, .23, 1386),
  "8" = c(-.50, -.30, -.44, -.38, .20, .19, .25, .22, 1620),
  "12" = c(-.48, -.33, -.47, -.46, .19, .18, .22, .20, 1734),
  "13" = c(-.75, -.36, -.74, -.52, .35, .32, .38, .39, 1620),
  "14" = c(-.53, -.33, -.51, -.39, .19, .19, .21, .20, 1602)
)
joint <- all_goods |>
  mutate(p_res_g = p_res_g - p_res, p_res_caste = p_res_caste - p_res)
outside <- filter(main, !is.na(D_pref_caste_exc), !is.na(D_pref_gender_exc))
controls <- c("p_member_prev_panch", "p_educ_prim", "p_religion_mu", "p_religion_si", "p_religion_chr")
# Rebuild interactions from their components instead of relying on supplied products.
fit_goods <- function(x, y, exhibit, effects = "villageid + item + panchayat") {
  gaps <- switch(exhibit,
    "4" = "D_pref_gender",
    "5" = "D_pref_caste",
    "7" = "D_pref_gender_exc + D_pref_caste_exc",
    "8" = "D_pref_gender + D_pref_caste + D_pref_educ + D_pref_wealth",
    "13" = "D_pref_gender_int + D_pref_caste_int",
    "D_pref_gender + D_pref_caste"
  )
  predictors <- "p_res_g + p_res_caste"
  if (exhibit == "12") predictors <- paste(predictors, "+ p_res")
  if (exhibit == "14") predictors <- paste(c(predictors, controls), collapse = " + ")
  f <- as.formula(sprintf("%s ~ (%s) * (%s) | %s", y, predictors, gaps, effects))
  feols(f, x, vcov = ~districtid, notes = FALSE)
}
for (table_id in names(targets)) {
  x <- switch(table_id,
    "7" = outside,
    "12" = joint,
    main
  )
  target <- targets[[table_id]]
  gap <- switch(table_id,
    "5" = "D_pref_caste",
    "7" = "D_pref_gender_exc",
    "13" = "D_pref_gender_int",
    "D_pref_gender"
  )
  for (j in seq_along(outcomes)) {
    y <- outcomes[j]
    m <- fit_goods(x, y, table_id)
    record(
      study, table_id, y, m, paste0("p_res_g:", gap), target[j],
      target[j + 4], target[9], gap
    )
    if (table_id == "4") {
      record(
        study, "4", y, m, "p_res_g", c(.01, .01, .02, .04)[j],
        c(.02, .02, .02, .03)[j], 1620, "reservation at equal preferences"
      )
      record(
        study, "4", y, m, gap, c(.23, .32, .17, .43)[j],
        c(.11, .13, .16, .16)[j], 1620, "unreserved slope"
      )
      ref <- mutate(x, p_res_g = 1 - p_res_g - p_res_caste)
      reserved <- fit_goods(ref, y, "4")
      stopifnot(abs(coef(reserved)[gap] - sum(coef(m)[c(gap, "p_res_g:D_pref_gender")])) < 1e-8)
      record(
        study, "4", y, reserved, gap, c(-.24, -.02, -.29, -.03)[j],
        c(.14, .13, .16, .17)[j], 1620, "women-reserved slope"
      )
    }
    if (table_id == "6") {
      record(
        study, "6", y, m, "p_res_g:D_pref_caste", c(-.20, .01, -.24, -.07)[j],
        c(.09, .12, .11, .16)[j], 1620, "D_pref_caste"
      )
    }
  }
}

# Separate surveys on norms and political attitudes do not measure the REDS presidents.
norms <- read_cv("gender_norms")
measures <- c(
  "worked", "say_on_work", "move_nopermission", "move_alone", "food_shopping",
  "member_shg", "attended_gram_sabha", "member_politics", "decision_making",
  "discussion", "cash_available", "property_name", "purdah", "men_donoteatfirst"
)
for (j in seq_along(measures)) {
  norms$y <- norms[[measures[j]]]
  m <- feols(
    y ~ hc + age + age2 + i(marital_status) + i(religion) + educ_years +
      wealth_land + wealth_land2 | district_id, norms,
    vcov = ~district_id, fixef.rm = "none", notes = FALSE
  )
  record(
    study, if (j <= 8) "9" else "10", measures[j], m, "hc",
    c(-.16, -.03, -.09, -.08, -.05, -.02, -.02, 0, .03, .02, 0, -.01, 0, 0)[j],
    c(.02, .01, .03, .04, .01, .01, .01, 0, .04, .03, .01, .01, .01, .01)[j],
    if (j == 2) 19127 else if (j == 13) 21797 else 21801
  )
}
politics <- read_cv("gender_politics")
for (j in 1:2) {
  rhs <- if (j == 1) "hc + female" else "hc * female"
  f <- as.formula(paste(
    "women_pol_dum ~", rhs,
    "+ age + age2 + i(education) + i(religion) + i(wealth_income) | district_id"
  ))
  m <- feols(f, politics, vcov = ~district_id, fixef.rm = "none", notes = FALSE)
  record(
    study, "11", "Against women in politics", m, "hc", c(.02, .03)[j], .01, 20332,
    paste("column", j)
  )
}

# Independent fit with explicit indicators verifies the Table 4 regressor construction.
ols <- lm(sh_construction ~ (p_res_g + p_res_caste) * D_pref_gender +
  factor(item) + factor(panchayat) + factor(villageid), main)
stopifnot(abs(coef(ols)["p_res_g:D_pref_gender"] -
  coef(fit_goods(main, "sh_construction", "4"))["p_res_g:D_pref_gender"]) < 1e-9)


results <- bind_rows(run$estimates)
stopifnot(all(is.finite(results$estimate)), all(results$se > 0))
save_table(results, "cassan_vandewalle")
