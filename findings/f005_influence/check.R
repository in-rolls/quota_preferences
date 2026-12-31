source("reproduction/models.R")
setFixest_nthreads(1)
out <- "findings/f005_influence/results"
dir.create(out,recursive=TRUE,showWarnings=FALSE)
run_one <- function(y,spec) {
  term <- if (spec=="6") "p_res_g:D_pref_gender" else "p_res_g:D_pref_gender_exc"
  fit <- function(x) fit_goods(x,y,spec)
  m <- fit(outside)
  b <- unname(coef(m)[term])
  ids <- unique(outside$villageid[obs(m)])
  stopifnot(length(ids)==141)
  values <- vapply(ids,function(id) unname(coef(fit(filter(outside,villageid!=id)))[term]),numeric(1))
  stopifnot(all(is.finite(values)))
  data.frame(y,spec,baseline=b,omitted_index=seq_along(ids),estimate=values,
             shift_se=(values-b)/unname(se(m)[term]))
}
save_table(bind_rows(lapply(outcomes,function(y) bind_rows(lapply(c("6","7"),function(s) run_one(y,s))))),"omissions")
