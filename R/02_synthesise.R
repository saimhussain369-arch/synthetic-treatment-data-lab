# Step 2: create the synthetic dataset researchers would receive.
# Method: sequential conditional resampling. Each variable is drawn from the reference
# distribution conditional on the variables already synthesised (like a CART/synthpop chain),
# so relationships are kept but no reference row is copied.
set.seed(7)
ref <- read.csv("data/reference_simulated.csv", stringsAsFactors = FALSE)
n <- nrow(ref)

draw_given <- function(ref, target, keys, synth) {
  # key = combination of already-synthesised variables; sample target from matching reference rows
  rk <- do.call(paste, c(ref[keys], sep = "|"))
  sk <- do.call(paste, c(synth[keys], sep = "|"))
  pools <- split(ref[[target]], rk)
  global <- ref[[target]]
  vapply(sk, function(k) { p <- pools[[k]]; if (is.null(p) || length(p) < 5) sample(global, 1) else sample(p, 1) }, ref[[target]][1])
}

synth <- data.frame(row = 1:n)
synth$age_band  <- sample(ref$age_band, n, TRUE)
synth$sex       <- draw_given(ref, "sex", "age_band", synth)
synth$ethnicity <- draw_given(ref, "ethnicity", "age_band", synth)
synth$region    <- draw_given(ref, "region", "ethnicity", synth)
synth$substance <- draw_given(ref, "substance", "age_band", synth)
synth$referral  <- draw_given(ref, "referral", "substance", synth)
synth$housing_need  <- draw_given(ref, "housing_need", "substance", synth)
synth$waiting_days  <- draw_given(ref, "waiting_days", c("substance","referral"), synth)
# v2 fix: the first pass conditioned the outcome on too few variables and lost the effects of
# age, waiting time and referral. Outcome is now synthesised given ALL its predictors.
band <- function(w) cut(w, c(-1, 2, 5, 10, 20, 100), labels = FALSE)
ref$wait_band <- band(ref$waiting_days); synth$wait_band <- band(synth$waiting_days)
synth$completed <- draw_given(ref, "completed", c("substance","age_band","housing_need","referral","wait_band"), synth)
synth$months_in_treatment <- draw_given(ref, "months_in_treatment", c("substance","completed"), synth)
synth$client_id <- sprintf("S%05d", 1:n)
synth$wait_band <- NULL
synth <- synth[, c("client_id", setdiff(names(ref), c("client_id","wait_band")))]
write.csv(synth, "data/synthetic_release.csv", row.names = FALSE)
cat("Synthetic rows:", nrow(synth), "\n")
