source("reproduction/models.R")
out <- "findings/f001_preferences/results"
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
alternate <- bind_rows(
  sensitivity(main, "Full sample"),
  sensitivity(outside, "Same sample, original gaps"),
  sensitivity(mutate(outside, D_pref_gender = D_pref_gender_exc), "Outside gender only"),
  sensitivity(mutate(outside, D_pref_caste = D_pref_caste_exc), "Outside caste only"),
  sensitivity(mutate(outside,
    D_pref_gender = D_pref_gender_exc,
    D_pref_caste = D_pref_caste_exc
  ), "Both outside")
)
save_table(alternate, "cassan_preferences")
# Both fits use the same observations. Drop the same district from each fit
# so the uncertainty of their difference allows the estimates to move together.
paired <- function(x, y) {
  original <- fit_goods(x, y, "6")
  external <- fit_goods(x, y, "7")
  stopifnot(identical(obs(original), obs(external)))
  c(
    original = unname(coef(original)["p_res_g:D_pref_gender"]),
    external = unname(coef(external)["p_res_g:D_pref_gender_exc"])
  )
}
districts <- unique(outside$districtid)
changes <- lapply(outcomes, function(y) {
  point <- paired(outside, y)
  differences <- vapply(districts, function(id) {
    diff(paired(filter(outside, districtid != id), y))
  }, numeric(1))
  k <- length(districts)
  error <- sqrt((k - 1) / k * sum((differences - mean(differences))^2))
  radius <- qt(.975, k - 1) * error
  data.frame(
    outcome = y, original = point[[1]], external = point[[2]],
    change = unname(diff(point)), jackknife_se = error,
    lower = unname(diff(point)) - radius, upper = unname(diff(point)) + radius
  )
})
save_table(bind_rows(changes), "cassan_changes")

library(testthat)
read_result <- function(name) {
  file <- paste0(name, ".csv")
  path <- file.path(out, file)
  if (!file.exists(path)) path <- file.path("reproduction/results", file)
  read.csv(path)
}
test_that("Cassan comparisons separate selection from the preference measure", {
  p <- read_result("cassan_preferences")
  x <- subset(p, label %in% c(
    "Same sample, original gaps", "Outside gender only",
    "Outside caste only", "Both outside"
  ))
  expect_equal(unique(x$n), 231 * 6)
  expect_equal(unique(x$districts), 67)
  changes <- read_result("cassan_changes")
  expect_equal(changes$external - changes$original, changes$change)
  expect_equal(
    changes$change[changes$outcome == "sh_construction"],
    x$estimate[x$label == "Both outside"] - x$estimate[x$label == "Same sample, original gaps"]
  )
})
