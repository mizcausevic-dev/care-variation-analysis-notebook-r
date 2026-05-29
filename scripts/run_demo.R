source(file.path("src", "care_variation_analysis_notebook.R"))

result <- build_dashboard()

cat("Care variation analysis notebook\n")
cat("===============================\n")
cat(sprintf("Total discharges: %s\n", result$total_discharges))
cat(sprintf("Escalated service lines: %s\n", result$escalated_service_lines))
cat(sprintf("Average LOS delta: %s days\n", result$avg_los_delta_days))
cat(sprintf("Average readmit delta: %s pts\n", result$avg_readmit_delta_pct))
cat(sprintf("Average follow-up gap: %s pts\n", result$avg_followup_gap_pct))
cat("\nHighest-priority review queue:\n")
print(result$action_queue, row.names = FALSE)
