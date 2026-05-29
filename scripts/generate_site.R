source(file.path("src", "care_variation_analysis_notebook.R"))

result <- build_dashboard()
write_site(result)
cat("Generated site at", normalizePath("site", winslash = "/", mustWork = FALSE), "\n")
