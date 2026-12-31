source("reproduction/models.R")
out <- "findings/f003_switches/results"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
# Keep exactly the same village-terms while changing each gap separately.
sensitivity <- function(x, label, spec = "6", effects = "villageid + item + panchayat") {
  fit <- fit_goods(x, "sh_construction", spec, effects)
  term <- "p_res_g:D_pref_gender"
  ci <- confint(fit, term)
  x <- x[obs(fit), ]
  data.frame(label,
    n = nobs(fit), villages = n_distinct(x$villageid),
    districts = n_distinct(x$districtid), estimate = unname(coef(fit)[term]),
    se = unname(se(fit)[term]), lower = ci[1, 1], upper = ci[1, 2]
  )
}
histories <- terms |>
  summarize(periods = n(), women = sum(p_res_g), caste = sum(p_res_caste), .by = villageid)
save_table(count(histories, periods, women, caste), "cassan_histories")
switchers <- semi_join(main, filter(histories, periods == 2, women == 1, caste == 0), by = "villageid")
conflicts <- filter(winners, (p_res_g == 1 & p_woman == 0) | (p_res_caste == 1 & p_lc == 0))
alternate <- bind_rows(
  sensitivity(anti_join(main, conflicts, by = key), "Exclude winner conflicts"),
  sensitivity(switchers, "Open to women or reverse", effects = "villageid^item + panchayat"),
  sensitivity(main, "Full sample"),
  sensitivity(filter(main, n() == 12, .by = villageid), "Two-term sample"),
  sensitivity(main, "Reservation by good",
    effects = "villageid + panchayat + item^p_res_g + item^p_res_caste"
  ),
  sensitivity(main, "District and reservation by good",
    effects = "villageid + panchayat + districtid^item + item^p_res_g + item^p_res_caste"
  ),
  sensitivity(main, "Within each village term", effects = "villageid^panchayat + item"),
  sensitivity(main, "Within village and good", effects = "villageid^item + panchayat"),
  sensitivity(main, "Within village and good plus village-term and good-term",
    effects = "villageid^item + villageid^panchayat + item^panchayat"
  ),
  sensitivity(main, "District by good", effects = "villageid + districtid^item + panchayat")
)
save_table(alternate, "cassan_preferences")
influence <- bind_rows(
  lapply(seq_along(codes), function(j) {
    sensitivity(filter(main, item != codes[j]), goods[j], "4")
  }),
  lapply(sort(unique(main$districtid)), function(d) {
    sensitivity(filter(main, districtid != d), paste("district", d), "4")
  })
)
save_table(influence, "cassan_omissions")

library(testthat)
read_result <- function(name) {
  file <- paste0(name, ".csv")
  path <- file.path("findings/f003_switches/results", file)
  if (!file.exists(path)) path <- file.path("reproduction/results", file)
  read.csv(path)
}
test_that("reservation histories distinguish direct switches from caste changes", {
  h <- read_result("cassan_histories")
  expect_equal(sum(h$n * h$periods), 270)
  expect_equal(sum(h$n[h$women == 1 & h$caste == 0 & h$periods == 2]), 28)
  p <- read_result("cassan_preferences")
  direct <- subset(p, label == "Open to women or reverse")
  expect_equal(direct$n, 28 * 2 * 6)
  expect_equal(direct$districts, 22)
  expect_equal(sum(h$n[h$periods == 1]), 66)
})
