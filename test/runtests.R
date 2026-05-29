source(file.path("src", "care_variation_analysis_notebook.R"))

result <- build_dashboard()

stopifnot(result$total_discharges > 0)
stopifnot(result$avg_los_delta_days > 0)
stopifnot(nrow(result$lane_results) == 4)
stopifnot(any(result$lane_results$status == "red"))
stopifnot(all(c("service_line", "actual_readmit_pct", "variation_score") %in% names(result$lane_results)))

cat("All tests passed.\n")
