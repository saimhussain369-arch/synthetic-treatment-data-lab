#!/bin/sh
Rscript R/01_make_reference.R && Rscript R/02_synthesise.R && Rscript R/03_utility_and_risk.R && Rscript R/04_output_check.R
