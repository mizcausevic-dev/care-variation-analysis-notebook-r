# SPDX-License-Identifier: AGPL-3.0-or-later

html_escape <- function(text) {
  text <- as.character(text)
  text <- gsub("&", "&amp;", text, fixed = TRUE)
  text <- gsub("<", "&lt;", text, fixed = TRUE)
  text <- gsub(">", "&gt;", text, fixed = TRUE)
  text <- gsub('"', "&quot;", text, fixed = TRUE)
  text
}

sample_scenario <- function() {
  data.frame(
    lane_id = c("CV-14", "CV-22", "CV-31", "CV-45"),
    service_line = c("Cardiology transitions", "Orthopedic surgery", "Oncology infusion", "Primary care chronic"),
    facility = c("North campus", "East surgical hub", "Regional infusion center", "Downtown clinic network"),
    discharges = c(184, 126, 92, 241),
    expected_los_days = c(4.2, 3.1, 2.8, 1.3),
    actual_los_days = c(5.5, 4.4, 3.0, 1.8),
    expected_readmit_pct = c(12.0, 7.2, 9.8, 10.4),
    actual_readmit_pct = c(16.8, 10.6, 9.9, 13.8),
    expected_followup_pct = c(84, 91, 88, 79),
    actual_followup_pct = c(71, 80, 86, 69),
    documentation_gaps = c(11, 7, 3, 14),
    stringsAsFactors = FALSE
  )
}

analyze_care_variation <- function(scenario = sample_scenario()) {
  los_delta_days <- round(scenario$actual_los_days - scenario$expected_los_days, 1)
  readmit_delta_pct <- round(scenario$actual_readmit_pct - scenario$expected_readmit_pct, 1)
  followup_gap_pct <- round(scenario$expected_followup_pct - scenario$actual_followup_pct, 1)
  variation_score <- round((pmax(los_delta_days, 0) * 8) + (pmax(readmit_delta_pct, 0) * 5) + (pmax(followup_gap_pct, 0) * 1.5) + scenario$documentation_gaps)

  status <- ifelse(
    variation_score >= 50 | readmit_delta_pct >= 4 | followup_gap_pct >= 10,
    "red",
    ifelse(variation_score >= 25 | readmit_delta_pct >= 2 | followup_gap_pct >= 5, "yellow", "green")
  )

  recommendation <- ifelse(
    status == "red",
    "Escalate pathway review, reconcile handoff evidence, and tighten discharge-to-follow-up routing immediately.",
    ifelse(
      status == "yellow",
      "Increase weekly review cadence and validate documentation completeness before the next service-line check-in.",
      "Maintain current pathway controls and preserve clean evidence on discharge and follow-up reliability."
    )
  )

  lane_results <- data.frame(
    lane_id = scenario$lane_id,
    service_line = scenario$service_line,
    facility = scenario$facility,
    discharges = scenario$discharges,
    expected_los_days = round(scenario$expected_los_days, 1),
    actual_los_days = round(scenario$actual_los_days, 1),
    los_delta_days = los_delta_days,
    expected_readmit_pct = round(scenario$expected_readmit_pct, 1),
    actual_readmit_pct = round(scenario$actual_readmit_pct, 1),
    readmit_delta_pct = readmit_delta_pct,
    expected_followup_pct = scenario$expected_followup_pct,
    actual_followup_pct = scenario$actual_followup_pct,
    followup_gap_pct = followup_gap_pct,
    documentation_gaps = scenario$documentation_gaps,
    variation_score = variation_score,
    status = status,
    recommendation = recommendation,
    stringsAsFactors = FALSE
  )

  action_queue <- lane_results[, c("service_line", "facility", "variation_score", "recommendation")]
  action_queue <- action_queue[order(-action_queue$variation_score), ]

  list(
    scenario_title = "Care variation analysis notebook for LOS, readmission, and follow-up drift",
    generated_on = "2026-05-28",
    synthetic_data_notice = "Synthetic demonstration data only. This repo does not claim HIPAA compliance or production clinical readiness.",
    total_discharges = sum(lane_results$discharges),
    avg_los_delta_days = round(mean(lane_results$los_delta_days), 1),
    avg_readmit_delta_pct = round(mean(lane_results$readmit_delta_pct), 1),
    avg_followup_gap_pct = round(mean(lane_results$followup_gap_pct), 1),
    escalated_service_lines = sum(lane_results$status == "red"),
    lane_results = lane_results,
    action_queue = action_queue
  )
}

build_dashboard <- function() {
  analyze_care_variation(sample_scenario())
}

base_css <- function() {
  paste0(
    ":root{--bg:#070a0f;--panel:#0b1220;--line:rgba(120,255,170,.18);--line2:rgba(120,255,170,.10);",
    "--text:#e9f3ff;--muted:rgba(233,243,255,.72);--muted2:rgba(233,243,255,.55);--bert:#37ff8b;--bert2:#19c7ff;",
    "--warn:#ffcc66;--bad:#ff5c7a;--plum:#b88cff;--shadow:0 18px 60px rgba(0,0,0,.55);",
    "--mono:ui-monospace,SFMono-Regular,Menlo,Monaco,Consolas,'Courier New',monospace;",
    "--sans:ui-sans-serif,system-ui,-apple-system,Segoe UI,Roboto,Helvetica,Arial,sans-serif}",
    "*{box-sizing:border-box}html,body{height:100%}body{margin:0;font-family:var(--sans);color:var(--text);",
    "background:radial-gradient(1200px 600px at 20% -10%, rgba(55,255,139,.18), transparent 60%),",
    "radial-gradient(900px 520px at 90% 0%, rgba(25,199,255,.16), transparent 55%),",
    "radial-gradient(1000px 600px at 50% 110%, rgba(55,255,139,.10), transparent 60%),",
    "linear-gradient(180deg,#05070c 0%,#070a0f 35%,#05070c 100%)}",
    ".grid-bg{position:fixed;inset:0;pointer-events:none;opacity:.12;z-index:-1;background-image:",
    "linear-gradient(to right, rgba(55,255,139,.14) 1px, transparent 1px),",
    "linear-gradient(to bottom, rgba(55,255,139,.10) 1px, transparent 1px);background-size:46px 46px;",
    "mask-image:radial-gradient(900px 600px at 40% 10%, #000 60%, transparent 100%)}",
    ".wrap{max-width:1280px;margin:0 auto;padding:24px 22px 80px}.topbar{display:flex;justify-content:space-between;",
    "align-items:flex-start;gap:14px;border-bottom:1px solid var(--line2);padding-bottom:14px;margin-bottom:22px;",
    "font-family:var(--mono);font-size:11px;letter-spacing:.16em;color:var(--muted);text-transform:uppercase}",
    ".topbar .left{color:var(--bert)}.topbar .right{text-align:right}.herorow{display:grid;grid-template-columns:1.45fr .85fr;gap:18px}",
    "@media (max-width:1000px){.herorow{grid-template-columns:1fr}}",
    ".hero,.panel,.mini,.tablewrap{background:linear-gradient(180deg, rgba(11,18,32,.95), rgba(8,14,26,.92));",
    "border:1px solid var(--line);border-radius:22px;box-shadow:var(--shadow)}.hero{padding:28px 28px 24px;border-top:2px solid var(--bert2)}",
    ".hero h1{font-size:60px;line-height:.97;margin:0 0 18px;font-weight:800;letter-spacing:-.5px}",
    "@media (max-width:700px){.hero h1{font-size:40px}}.hero p,.panel p,.mini p,.tablewrap p{color:var(--muted);font-size:15px;line-height:1.55}",
    ".chiprow{display:flex;flex-wrap:wrap;gap:8px}.meta-chip,.pill{font-family:var(--mono);font-size:11px;padding:7px 12px;border-radius:999px;",
    "border:1px solid var(--line);background:rgba(6,10,18,.4);color:var(--muted)}.side{display:flex;flex-direction:column;gap:14px}",
    ".mini{padding:18px}.mini .lbl,.section-note{font-family:var(--mono);font-size:10px;letter-spacing:.18em;text-transform:uppercase;color:var(--bert2)}",
    ".mini h3{margin:8px 0 6px;font-size:28px;line-height:1.02}.section{margin-top:34px}.sh{display:flex;justify-content:space-between;align-items:baseline;gap:14px;",
    "padding-bottom:10px;border-bottom:1px solid var(--line2);margin-bottom:14px}.sh h2{margin:0;font-size:24px;font-weight:600}",
    ".sh .note{font-family:var(--mono);font-size:11px;color:var(--muted2);letter-spacing:.16em;text-transform:uppercase}",
    ".kpis{display:grid;grid-template-columns:repeat(4,1fr);gap:12px}@media (max-width:900px){.kpis{grid-template-columns:repeat(2,1fr)}}@media (max-width:640px){.kpis{grid-template-columns:1fr}}",
    ".kpi,.card{border:1px solid var(--line);border-radius:16px;padding:16px;background:linear-gradient(180deg, rgba(11,18,32,.85), rgba(8,14,26,.65))}",
    ".kpi .v{font-family:var(--mono);font-size:28px;font-weight:700}.kpi .lbl{font-family:var(--mono);font-size:10px;letter-spacing:.18em;text-transform:uppercase;color:var(--muted);margin-top:6px}",
    ".kpi .h{font-size:12px;color:var(--muted);line-height:1.45;margin-top:8px}.green{color:var(--bert)}.cyan{color:var(--bert2)}.warn{color:var(--warn)}.plum{color:var(--plum)}.bad{color:var(--bad)}",
    ".cards{display:grid;grid-template-columns:repeat(3,1fr);gap:14px}@media (max-width:1000px){.cards{grid-template-columns:1fr}}",
    ".card h3{margin:8px 0 8px;font-size:22px}.card .eyebrow{font-family:var(--mono);font-size:10px;letter-spacing:.18em;text-transform:uppercase;color:var(--bert)}",
    "table{width:100%;border-collapse:collapse}th,td{padding:13px 14px;text-align:left;font-size:13.5px;vertical-align:top}",
    "thead th{font-family:var(--mono);font-size:11px;letter-spacing:.16em;text-transform:uppercase;color:var(--muted2);border-bottom:1px solid var(--line);background:rgba(11,18,32,.5)}",
    "tbody tr:hover{background:rgba(55,255,139,.03)}tbody td{color:var(--muted);border-bottom:1px solid var(--line2)}",
    ".tablewrap{padding:0;overflow:hidden}.status{display:inline-block;padding:4px 9px;border-radius:6px;border:1px solid currentColor;font-family:var(--mono);font-size:10px;letter-spacing:.1em;text-transform:uppercase}",
    ".quote{margin-top:34px;border:1px solid rgba(55,255,139,.22);background:radial-gradient(700px 200px at 0% 0%, rgba(55,255,139,.10), transparent 60%),linear-gradient(180deg, rgba(11,18,32,.92), rgba(8,14,26,.88));border-radius:18px;padding:24px 26px}",
    ".quote .lbl{font-family:var(--mono);font-size:11px;color:var(--bert);letter-spacing:.22em;text-transform:uppercase}.quote .q{margin-top:12px;font-size:32px;line-height:1.25;font-weight:600;max-width:1000px}",
    ".notice{margin-top:16px;padding:14px 16px;border:1px solid rgba(255,204,102,.28);border-left:4px solid var(--warn);border-radius:14px;background:rgba(255,204,102,.06);color:var(--muted)}",
    "footer{margin-top:30px;padding-top:14px;border-top:1px dashed var(--line2);display:flex;justify-content:space-between;gap:10px;flex-wrap:wrap;font-family:var(--mono);font-size:11px;color:var(--muted2);letter-spacing:.08em}",
    "a{color:var(--bert2);text-decoration:none}"
  )
}

status_badge <- function(status) {
  accent <- ifelse(status == "green", "green", ifelse(status == "yellow", "warn", "bad"))
  sprintf("<span class=\"status %s\">%s</span>", accent, toupper(status))
}

site_footer <- function(context = "care variation proof surface") {
  paste0(
    "<footer>",
    "<div>", html_escape(context), "</div>",
    "<div><a href=\"https://care.kineticgain.com/\">care.kineticgain.com</a></div>",
    "<div><a href=\"https://portfolio.kineticgain.com/\">Portfolio</a> · <a href=\"https://suite.kineticgain.com/\">Suite</a> · <a href=\"https://github.com/mizcausevic-dev/care-variation-analysis-notebook-r\">Repo</a></div>",
    "<div><a href=\"https://www.linkedin.com/in/mirzacausevic/\">LinkedIn</a> · <a href=\"https://kineticgain.com/\">Kinetic Gain</a></div>",
    "</footer>"
  )
}

row_html <- function(df) {
  pieces <- apply(df, 1, function(row) {
    sprintf(
      "<tr><td><b>%s</b><br><span class=\"section-note\">%s · %s</span></td><td>%s</td><td>%s days</td><td>%s pts</td><td>%s pts</td><td>%s</td></tr>",
      html_escape(row[["service_line"]]),
      html_escape(row[["lane_id"]]),
      html_escape(row[["facility"]]),
      html_escape(row[["discharges"]]),
      html_escape(row[["los_delta_days"]]),
      html_escape(row[["readmit_delta_pct"]]),
      html_escape(row[["followup_gap_pct"]]),
      status_badge(row[["status"]])
    )
  })
  paste(pieces, collapse = "\n")
}

html_page <- function(title, description, content, canonical) {
  paste0(
    "<!doctype html><html lang=\"en\"><head><meta charset=\"utf-8\">",
    "<meta name=\"viewport\" content=\"width=device-width, initial-scale=1\">",
    "<title>", html_escape(title), "</title>",
    "<meta name=\"description\" content=\"", html_escape(description), "\">",
    "<meta name=\"robots\" content=\"index,follow\">",
    "<meta property=\"og:title\" content=\"", html_escape(title), "\">",
    "<meta property=\"og:description\" content=\"", html_escape(description), "\">",
    "<meta property=\"og:type\" content=\"website\">",
    "<meta property=\"og:url\" content=\"", canonical, "\">",
    "<link rel=\"canonical\" href=\"", canonical, "\">",
    "<style>", base_css(), "</style></head><body><div class=\"grid-bg\"></div><div class=\"wrap\">",
    content,
    "</div></body></html>"
  )
}

overview_content <- function(result) {
  cards <- paste(mapply(function(lane_id, service_line, facility, discharges, variation_score, status, recommendation) {
    sprintf("<div class=\"card\"><div class=\"eyebrow\">%s</div><h3>%s</h3><p>%s discharges routed through %s with a variation score of %s.</p><p>%s</p><p>%s</p></div>",
            html_escape(lane_id),
            html_escape(service_line),
            discharges,
            html_escape(facility),
            html_escape(variation_score),
            status_badge(status),
            html_escape(recommendation))
  },
  result$lane_results$lane_id,
  result$lane_results$service_line,
  result$lane_results$facility,
  result$lane_results$discharges,
  result$lane_results$variation_score,
  result$lane_results$status,
  result$lane_results$recommendation,
  USE.NAMES = FALSE), collapse = "")

  paste0(
    "<div class=\"topbar\"><div class=\"left\">language atlas · r healthcare analysis surface</div>",
    "<div class=\"right\"><div>care.kineticgain.com</div><div>generated ", html_escape(result$generated_on), " · healthtech / care operations</div></div></div>",
    "<div class=\"herorow\"><section class=\"hero\">",
    "<div class=\"chiprow\"><span class=\"meta-chip\">R variation analysis</span><span class=\"meta-chip\">care operations</span><span class=\"meta-chip\">readmission drift</span><span class=\"meta-chip\">follow-up reliability</span></div>",
    "<h1>Care variation analysis notebook for LOS drift, readmission pressure, and follow-up reliability.</h1>",
    "<p>A base-R operator surface for HealthTech and care-operations teams: compare expected versus actual pathway behavior across service lines, keep documentation gaps visible, and turn variation into buyer-readable remediation posture.</p>",
    "<div class=\"chiprow\"><span class=\"pill\">Route: /variation-lane/</span><span class=\"pill\">Route: /cohort-matrix/</span><span class=\"pill\">Route: /readmission-posture/</span></div>",
    "<div class=\"notice\">", html_escape(result$synthetic_data_notice), "</div>",
    "</section><aside class=\"side\">",
    sprintf("<div class=\"mini\"><div class=\"lbl\">Total discharges</div><h3>%s</h3><p>Modeled care episodes included in the variation notebook.</p></div>", result$total_discharges),
    sprintf("<div class=\"mini\"><div class=\"lbl\">Average LOS delta</div><h3>%s days</h3><p>How far actual length of stay is drifting from expected pathway design.</p></div>", result$avg_los_delta_days),
    sprintf("<div class=\"mini\"><div class=\"lbl\">Escalated lines</div><h3>%s</h3><p>Service lines where readmission or follow-up drift already needs intervention.</p></div>", result$escalated_service_lines),
    "</aside></div>",
    "<section class=\"section\"><div class=\"sh\"><h2>Control-plane summary</h2><div class=\"note\">Variation and evidence posture from one R analysis path</div></div>",
    "<div class=\"kpis\">",
    sprintf("<div class=\"kpi\"><div class=\"v cyan\">%s days</div><div class=\"lbl\">Average LOS Delta</div><div class=\"h\">Average gap between expected and actual length of stay.</div></div>", result$avg_los_delta_days),
    sprintf("<div class=\"kpi\"><div class=\"v warn\">%s pts</div><div class=\"lbl\">Readmission Delta</div><div class=\"h\">Average drift between expected and actual 30-day readmission.</div></div>", result$avg_readmit_delta_pct),
    sprintf("<div class=\"kpi\"><div class=\"v plum\">%s pts</div><div class=\"lbl\">Follow-up Gap</div><div class=\"h\">Average missed follow-up reliability versus target posture.</div></div>", result$avg_followup_gap_pct),
    sprintf("<div class=\"kpi\"><div class=\"v bad\">%s</div><div class=\"lbl\">Escalated Lines</div><div class=\"h\">Service lines requiring near-term pathway review.</div></div>", result$escalated_service_lines),
    "</div></section>",
    "<section class=\"section\"><div class=\"sh\"><h2>Service-line variation matrix</h2><div class=\"note\">LOS, readmission, follow-up, and status</div></div>",
    "<div class=\"tablewrap\"><table><thead><tr><th>Service line</th><th>Discharges</th><th>LOS Delta</th><th>Readmit Delta</th><th>Follow-up Gap</th><th>Status</th></tr></thead><tbody>",
    row_html(result$lane_results),
    "</tbody></table></div></section>",
    "<section class=\"section\"><div class=\"sh\"><h2>Review queue</h2><div class=\"note\">Modeled remediation sequence</div></div><div class=\"cards\">",
    cards,
    "</div></section>",
    "<section class=\"section\"><div class=\"sh\"><h2>Product depth</h2><div class=\"note\">SaaS value architecture and GTM posture</div></div><div class=\"cards\">",
    "<div class=\"card\"><div class=\"eyebrow\">Executive buyer value</div><h3>Where care variation becomes a decision.</h3><p>Leaders can see which service lines are creating avoidable LOS pressure, readmission risk, follow-up leakage, and documentation cleanup work before the issue gets buried in separate quality, finance, and operations decks.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Technical proof</div><h3>One R analysis path feeds every surface.</h3><p>The same base-R functions generate the metrics, review queue, static pages, sitemap, README assets, and smoke checks. That keeps the public demo reproducible and prevents the dashboard from becoming unsupported marketing copy.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Commercial motion</div><h3>From proof surface to packaged engagement.</h3><p>This can ladder into service-line variation packets, pathway-review templates, utilization drift briefings, and embedded evidence routing for provider, clinic, payer-partner, or digital-health teams.</p></div>",
    "</div></section>",
    "<section class=\"section\"><div class=\"sh\"><h2>What these repos have in common</h2><div class=\"note\">Kinetic Gain operating pattern</div></div><div class=\"cards\">",
    "<div class=\"card\"><div class=\"eyebrow\">Risk</div><h3>Make drift visible.</h3><p>Each repo turns an ambiguous operating problem into a named risk surface with explicit status, score, owner context, and next-action language.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Proof</div><h3>Keep evidence close to the decision.</h3><p>The product story, synthetic data contract, validation path, sitemap, screenshots, and generated routes are shipped together so reviewers can inspect both the narrative and the implementation.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Action</div><h3>Route the next move.</h3><p>The end state is not another dashboard. It is a board-readable, operator-usable control plane that tells teams what to simplify, escalate, remediate, or package next.</p></div>",
    "</div></section>",
    "<div class=\"quote\"><div class=\"lbl\">Why this matters</div><div class=\"q\">A care-variation notebook becomes monetizable when the same R analysis can support pathway review packets, utilization-performance templates, and embedded service-line evidence work.</div></div>",
    site_footer("discipline · healthcare variation analysis")
  )
}

variation_lane_content <- function(result) {
  paste0(
    "<div class=\"topbar\"><div class=\"left\">care variation analysis notebook · variation lane</div><div class=\"right\"><div>healthtech / care operations</div><div>service-line review board</div></div></div>",
    "<section class=\"hero\"><h1>Variation stays tied to the operational lane that owns it.</h1><p>The variation lane keeps expected versus actual LOS, readmission drift, follow-up gaps, and documentation misses on one route so teams can review where care pathways are bending before that drift becomes normal.</p><div class=\"notice\">", html_escape(result$synthetic_data_notice), "</div></section>",
    "<section class=\"section\"><div class=\"tablewrap\"><table><thead><tr><th>Service line</th><th>Facility</th><th>Variation score</th><th>Documentation gaps</th><th>Status</th></tr></thead><tbody>",
    paste(apply(result$lane_results, 1, function(row) {
      sprintf("<tr><td><b>%s</b><br><span class=\"section-note\">%s</span></td><td>%s</td><td>%s</td><td>%s</td><td>%s</td></tr>",
              html_escape(row[["service_line"]]),
              html_escape(row[["lane_id"]]),
              html_escape(row[["facility"]]),
              html_escape(row[["variation_score"]]),
              html_escape(row[["documentation_gaps"]]),
              status_badge(row[["status"]]))
    }), collapse = ""),
    "</tbody></table></div></section>",
    site_footer("variation lane · service-line ownership")
  )
}

cohort_matrix_content <- function(result) {
  lines <- paste(apply(result$lane_results, 1, function(row) {
    sprintf("<div class=\"card\"><div class=\"eyebrow\">%s</div><h3>%s</h3><p>Actual LOS moved from %s to %s days while readmission drift hit %s points.</p><p>Follow-up reliability is %s%% against an expected %s%%.</p><p>%s</p></div>",
            html_escape(row[["lane_id"]]),
            html_escape(row[["service_line"]]),
            html_escape(row[["expected_los_days"]]),
            html_escape(row[["actual_los_days"]]),
            html_escape(row[["readmit_delta_pct"]]),
            html_escape(row[["actual_followup_pct"]]),
            html_escape(row[["expected_followup_pct"]]),
            html_escape(row[["recommendation"]]))
  }), collapse = "")

  paste0(
    "<div class=\"topbar\"><div class=\"left\">care variation analysis notebook · cohort matrix</div><div class=\"right\"><div>pathway drift by service line</div></div></div>",
    "<section class=\"hero\"><h1>Cohort drift stays readable for operator review.</h1><p>This route turns statistical drift into service-line-specific action cues teams can use for care operations reviews, utilization briefings, and documentation cleanup packets.</p><div class=\"notice\">Synthetic demonstration data only. No real patient data is included.</div></section>",
    "<section class=\"section\"><div class=\"cards\">", lines, "</div></section>",
    site_footer("cohort matrix · pathway drift")
  )
}

readmission_posture_content <- function(result) {
  rows <- paste(apply(result$action_queue, 1, function(row) {
    sprintf("<tr><td><b>%s</b><br><span class=\"section-note\">%s</span></td><td>%s</td><td>%s</td></tr>",
            html_escape(row[["service_line"]]),
            html_escape(row[["facility"]]),
            html_escape(row[["variation_score"]]),
            html_escape(row[["recommendation"]]))
  }), collapse = "")

  paste0(
    "<div class=\"topbar\"><div class=\"left\">care variation analysis notebook · readmission posture</div><div class=\"right\"><div>review queue and pathway evidence</div></div></div>",
    "<section class=\"hero\"><h1>Readmission and follow-up drift stay auditable.</h1><p>The posture route shows which service lines need immediate variation review and where handoff evidence should tighten before leadership turns the drift into a permanent operating pattern.</p><div class=\"notice\">This is readiness and evidence posture only. It does not claim regulatory compliance or clinical certification.</div></section>",
    "<section class=\"section\"><div class=\"tablewrap\"><table><thead><tr><th>Service line</th><th>Variation score</th><th>Recommendation</th></tr></thead><tbody>", rows, "</tbody></table></div></section>",
    site_footer("readmission posture · review queue")
  )
}

verification_content <- function(result) {
  paste0(
    "<div class=\"topbar\"><div class=\"left\">care variation analysis notebook · verification</div><div class=\"right\"><div>base R only</div></div></div>",
    "<section class=\"hero\"><h1>One analysis path, one static proof surface.</h1><p>The same base-R functions produce the variation analysis, readmission posture, site pages, smoke checks, and README proof assets.</p><div class=\"notice\">", html_escape(result$synthetic_data_notice), "</div></section>",
    "<section class=\"section\"><div class=\"cards\">",
    "<div class=\"card\"><div class=\"eyebrow\">Validation</div><h3>R runtime</h3><p>Validated with Rscript demo, tests, site generation, and smoke checks.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Routes</div><h3>Static proof surface</h3><p>/ · /variation-lane/ · /cohort-matrix/ · /readmission-posture/ · /verification/ · /docs/</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Commercial path</div><h3>Templates and consulting</h3><p>Template pack planned, with embedded care-ops variation work by engagement.</p></div>",
    "</div></section>",
    site_footer("verification · generated proof")
  )
}

docs_content <- function(result) {
  paste0(
    "<div class=\"topbar\"><div class=\"left\">care variation analysis notebook · docs</div><div class=\"right\"><div>kinetic gain embedded</div></div></div>",
    "<section class=\"hero\"><h1>Healthcare variation proof for service-line evidence operations.</h1><p>This repo sits in the Language Atlas and Industry Atlas at once: real R, HealthTech / care-operations framing, and a monetizable path into pathway-review templates, utilization briefing packs, and embedded evidence-routing work.</p><div class=\"notice\">", html_escape(result$synthetic_data_notice), "</div></section>",
    "<section class=\"section\"><div class=\"cards\">",
    "<div class=\"card\"><div class=\"eyebrow\">Tier 1</div><h3>Public proof</h3><p>Open-source variation notebook and static dashboard routes with buyer-readable outputs.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Tier 2</div><h3>Template pack planned</h3><p>Care-variation review packets, utilization drift decks, and service-line review templates.</p></div>",
    "<div class=\"card\"><div class=\"eyebrow\">Tier 4</div><h3>Embedded by engagement</h3><p>Kinetic Gain can adapt the notebook for a care-operations, clinical transformation, or utilization-review team.</p></div>",
    "</div></section>",
    site_footer("docs · healthtech evidence operations")
  )
}

write_file <- function(path, text) {
  dir.create(dirname(path), recursive = TRUE, showWarnings = FALSE)
  writeLines(text, path, useBytes = TRUE)
}

write_site <- function(result = build_dashboard()) {
  base <- "https://care.kineticgain.com"
  dir.create("site", recursive = TRUE, showWarnings = FALSE)

  page_paths <- c(
    "index.html",
    file.path("variation-lane", "index.html"),
    file.path("cohort-matrix", "index.html"),
    file.path("readmission-posture", "index.html"),
    file.path("verification", "index.html"),
    file.path("docs", "index.html")
  )

  pages <- setNames(list(
    html_page("Care variation analysis notebook R", "Base-R healthcare operator surface for LOS drift, readmission pressure, and follow-up reliability.", overview_content(result), base),
    html_page("Variation lane · Care variation analysis notebook", "Service-line variation review and triage.", variation_lane_content(result), paste0(base, "/variation-lane/")),
    html_page("Cohort matrix · Care variation analysis notebook", "Cohort drift and service-line recommendations.", cohort_matrix_content(result), paste0(base, "/cohort-matrix/")),
    html_page("Readmission posture · Care variation analysis notebook", "Readmission and follow-up posture routing.", readmission_posture_content(result), paste0(base, "/readmission-posture/")),
    html_page("Verification · Care variation analysis notebook", "Validation and commercial path for the R care-variation surface.", verification_content(result), paste0(base, "/verification/")),
    html_page("Docs · Care variation analysis notebook", "HealthTech / care-operations documentation and monetization path.", docs_content(result), paste0(base, "/docs/"))
  ), page_paths)

  for (relative in names(pages)) {
    write_file(file.path("site", relative), pages[[relative]])
  }

  write_file("site/robots.txt", paste(
    "User-agent: *",
    "Allow: /",
    paste0("Sitemap: ", base, "/sitemap.xml"),
    sep = "\n"
  ))

  sitemap <- paste0(
    "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n",
    "<urlset xmlns=\"http://www.sitemaps.org/schemas/sitemap/0.9\">\n",
    paste(
      sprintf("  <url><loc>%s%s</loc><lastmod>2026-05-28</lastmod></url>",
              base,
              c("", "/variation-lane/", "/cohort-matrix/", "/readmission-posture/", "/verification/", "/docs/")),
      collapse = "\n"
    ),
    "\n</urlset>\n"
  )
  write_file("site/sitemap.xml", sitemap)
  invisible(normalizePath("site", winslash = "/", mustWork = FALSE))
}
