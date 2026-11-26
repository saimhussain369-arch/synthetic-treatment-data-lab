# Step 1: build a fully SIMULATED "reference" treatment-journey file.
# It stands in for a sensitive original dataset. No real person or real NDTMS record is used.
# Categories mirror the kind of fields published in drug-treatment monitoring reports.
set.seed(2026)
n <- 20000
pick <- function(x, p, n) sample(x, n, TRUE, prob = p)

age_band  <- pick(c("18-24","25-34","35-44","45-54","55+"), c(.08,.30,.30,.22,.10), n)
sex       <- pick(c("Male","Female"), c(.69,.31), n)
ethnicity <- pick(c("White","Asian","Black","Mixed","Other"), c(.86,.05,.04,.03,.02), n)
region    <- pick(c("North West","North East","Yorkshire","Midlands","London","South East","South West","East"),
                  c(.17,.07,.12,.15,.13,.15,.11,.10), n)
substance <- ifelse(age_band %in% c("35-44","45-54","55+") & runif(n) < .45, "Opiate",
             pick(c("Alcohol","Non-opiate","Opiate","Alcohol & non-opiate"), c(.38,.18,.28,.16), n))
referral  <- pick(c("Self","GP","Criminal justice","Hospital","Other"), c(.40,.10,.22,.10,.18), n)
housing_need <- rbinom(n, 1, ifelse(substance == "Opiate", .22, .10))
waiting_days <- pmin(rgeom(n, 1/6), 60)

# Outcome depends on realistic structure so models have something to find
lp <- -0.2 + ifelse(substance == "Alcohol", .9, ifelse(substance == "Opiate", -.7, 0)) +
      ifelse(age_band == "55+", .3, 0) - .04 * waiting_days - .6 * housing_need +
      ifelse(referral == "Criminal justice", -.2, 0)
completed <- rbinom(n, 1, plogis(lp))
months_in_treatment <- pmax(1, round(rgamma(n, 3, .35) + 4 * completed))
ref <- data.frame(client_id = sprintf("R%05d", 1:n), age_band, sex, ethnicity, region, substance,
                  referral, housing_need, waiting_days, months_in_treatment, completed)
dir.create("data", showWarnings = FALSE)
write.csv(ref, "data/reference_simulated.csv", row.names = FALSE)
cat("Reference rows:", nrow(ref), " completion rate:", round(mean(ref$completed), 3), "\n")
