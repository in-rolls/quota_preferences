source("reproduction/models.R")
out <- "findings/f002_direction/results"
dir.create(out, showWarnings = FALSE, recursive = TRUE)
x <- main
# Recenter at each gap so the reservation coefficient includes the covariance
# between the slope change and the difference at equal preferences.
compare <- function(gap) {
  x$centered <- x$D_pref_gender - gap
  fit <- fixest::feols(
    sh_construction ~ (p_res_g + p_res_caste) * centered | villageid + item + panchayat,
    x, vcov = ~districtid
  )
  ci <- confint(fit, "p_res_g")
  data.frame(
    men_minus_women = gap, n = nobs(fit),
    difference = unname(coef(fit)["p_res_g"]), lower = ci[1, 1], upper = ci[1, 2]
  )
}
out <- do.call(rbind, lapply(c(-.1, 0, .1, mean(x$D_pref_gender)), compare))
write.csv(out, "findings/f002_direction/results/cassan_direction.csv", row.names = FALSE)

library(testthat)
read_result <- function(name) {
  file <- paste0(name, ".csv")
  path <- file.path("findings/f002_direction/results", file)
  if (!file.exists(path)) path <- file.path("reproduction/results", file)
  read.csv(path)
}
test_that("reservation contrasts equal the intercept plus the change in slope", {
  d <- read_result("cassan_direction")
  m <- subset(read_result("cassan_vandewalle"), exhibit == 4 & outcome == "sh_construction")
  b <- setNames(m$estimate, m$comparison)
  expect_equal(d$difference, b[["reservation at equal preferences"]] + d$men_minus_women * b[["D_pref_gender"]])
  expect_equal(b[["women-reserved slope"]] - b[["unreserved slope"]], b[["D_pref_gender"]])
  expect_equal(d$men_minus_women[4], subset(read_result("cassan_descriptives"), name == "D_pref_gender")$mean)
})
