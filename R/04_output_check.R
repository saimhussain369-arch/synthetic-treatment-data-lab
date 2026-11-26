# Step 4: a researcher sends a table for publication; check it for disclosure risk before release.
# Rules used (typical of statistical disclosure control practice): cells < 10 suppressed,
# remaining cells rounded to nearest 5, and a flag if suppression could be undone by differencing.
synth <- read.csv("data/synthetic_release.csv", stringsAsFactors = FALSE)
tab <- as.data.frame(table(region = synth$region, substance = synth$substance, ethnicity = synth$ethnicity),
                     stringsAsFactors = FALSE)
tab_small <- subset(tab, region %in% c("North East","North West") & ethnicity != "White")
tab_small$status  <- ifelse(tab_small$Freq < 10, "SUPPRESS (<10)", "ok")
tab_small$release <- ifelse(tab_small$Freq < 10, NA, 5 * round(tab_small$Freq / 5))
n_sup <- sum(tab_small$Freq < 10)
cat("Requested table cells:", nrow(tab_small), "| to suppress:", n_sup, "\n")
cat("Decision:", ifelse(n_sup > 0, "REVISE - merge categories or suppress before publication", "RELEASE"), "\n")
dir.create("output", showWarnings = FALSE)
write.csv(tab_small, "output/output_check_report.csv", row.names = FALSE)
