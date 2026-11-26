# Step 3: is the synthetic file useful, and is it safe?
ref   <- read.csv("data/reference_simulated.csv", stringsAsFactors = TRUE)
synth <- read.csv("data/synthetic_release.csv", stringsAsFactors = TRUE)
dir.create("output", showWarnings = FALSE)

## 3a Utility: do marginal distributions match?
cats <- c("age_band","sex","ethnicity","region","substance","referral")
tvd <- sapply(cats, function(v) {
  a <- prop.table(table(ref[[v]])); b <- prop.table(table(factor(synth[[v]], levels = levels(ref[[v]]))))
  round(0.5 * sum(abs(a - b)), 4) })
cat("Total variation distance (0 = identical):\n"); print(tvd)

## 3b Utility: does the same model give the same answer?
f <- completed ~ substance + age_band + waiting_days + housing_need + referral
m_ref <- glm(f, binomial, ref); m_syn <- glm(f, binomial, synth)
cmp <- data.frame(term = names(coef(m_ref)), reference = round(coef(m_ref), 3), synthetic = round(coef(m_syn), 3))
ci_ref <- confint.default(m_ref); ci_syn <- confint.default(m_syn)
overlap <- pmax(0, pmin(ci_ref[,2], ci_syn[,2]) - pmax(ci_ref[,1], ci_syn[,1])) /
           ((ci_ref[,2]-ci_ref[,1] + ci_syn[,2]-ci_syn[,1]) / 2)
cmp$ci_overlap <- round(overlap, 2)
print(cmp, row.names = FALSE)
write.csv(cmp, "output/model_comparison.csv", row.names = FALSE)

## 3c Risk: exact copies and uniqueness on quasi-identifiers
qi <- c("age_band","sex","ethnicity","region","substance","referral")
key <- function(d) do.call(paste, c(d[qi], sep = "|"))
ref_k <- key(ref); syn_k <- key(synth)
ref_unique <- names(which(table(ref_k) == 1))
cat("Reference records unique on quasi-identifiers:", sum(ref_k %in% ref_unique), "\n")
cat("Synthetic rows matching a unique reference record:", sum(syn_k %in% ref_unique), "\n")
full <- function(d) do.call(paste, c(d[setdiff(names(d), "client_id")], sep = "|"))
cat("Synthetic rows identical to a reference row on ALL fields:", sum(full(synth) %in% full(ref)), "of", nrow(synth), "\n")
