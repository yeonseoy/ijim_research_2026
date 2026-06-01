# =============================================================================
# 13c_long_term_stable.R
# Long-term event-study restricted to riders active in ALL periods
# (pre-AI + post-AI 1-month + Dec-Feb extension)
#
# Addresses: differential attrition concern in 13b balance check.
# Saves results separately from 13b (full sample).
# =============================================================================

setwd("~/Documents/Github/ijim_research_2026")
options(width = 200)
suppressPackageStartupMessages({
  library(data.table); library(lubridate); library(lfe); library(ggplot2)
})
t0 <- Sys.time()

# ---- Load pre-built extended dataset from 13b ----
cat(sprintf("[%s] Loading extended dataset...\n", Sys.time()))
day_combined <- fread("data/processed/datap_day_extended.csv")
day_combined[, date := as.Date(date)]
cat(sprintf("Full combined: %d rows, %d riders\n", nrow(day_combined), uniqueN(day_combined$rider_id)))

# ---- Load matching covariates ----
load("previous_resource/ISR_submitted ver_data.RData")
md <- as.data.table(matched_data1)

# ---- Identify stable riders: active in pre, post-1month, AND Dec-Feb ----
pre_riders  <- unique(day_combined[date < as.Date("2020-10-26"), rider_id])
post_riders <- unique(day_combined[date >= as.Date("2020-10-26") & date <= as.Date("2020-11-30"), rider_id])
ext_riders  <- unique(day_combined[date > as.Date("2020-11-30"), rider_id])

stable_ids <- Reduce(intersect, list(pre_riders, post_riders, ext_riders))
cat(sprintf("Stable riders (active in all 3 periods): %d\n", length(stable_ids)))

day_stable <- day_combined[rider_id %in% stable_ids]
cat(sprintf("Stable combined rows: %d\n", nrow(day_stable)))

md_stable <- md[rider_id %in% stable_ids]
cat(sprintf("Stable: Treated=%d, Control=%d\n",
            sum(md_stable$Treat == 1), sum(md_stable$Treat == 0)))


cat("\n========== PART 0: Balance Check (Stable Subsample) ==========\n\n")

balance_vars <- c("daily_orders_per_hour", "daily_total_order", "daily_total_labor",
                  "daily_profit", "num_working_days", "tenure",
                  "avg_waiting", "avg_ODdist", "daily_share_singleorder",
                  "daily_idle_duration", "avg_orders_shift")

bal_rows <- list()
for (v in balance_vars) {
  if (!v %in% names(md_stable)) next
  tv <- md_stable[[v]][md_stable$Treat == 1]
  cv <- md_stable[[v]][md_stable$Treat == 0]
  tt <- t.test(tv, cv)
  pooled_sd <- sd(md_stable[[v]], na.rm = TRUE)
  smd <- (mean(tv, na.rm=TRUE) - mean(cv, na.rm=TRUE)) / pooled_sd
  bal_rows[[v]] <- data.table(
    variable = v,
    mean_treated = mean(tv, na.rm = TRUE),
    mean_control = mean(cv, na.rm = TRUE),
    diff = mean(tv, na.rm=TRUE) - mean(cv, na.rm=TRUE),
    std_mean_diff = smd,
    p_value = tt$p.value,
    stars = ifelse(tt$p.value < 0.01, "***",
            ifelse(tt$p.value < 0.05, "**",
            ifelse(tt$p.value < 0.1, "*", "")))
  )
}
bal_df <- rbindlist(bal_rows)
n_imbalanced <- sum(abs(bal_df$std_mean_diff) > 0.1)

cat("Covariate balance (stable subsample, pre-AI covariates):\n")
print(bal_df, digits = 4)
cat(sprintf("\nCovariates with |SMD| > 0.1: %d / %d\n", n_imbalanced, nrow(bal_df)))

# Proficiency composition
md_stable[, prof_group := ifelse(prof_low == 1, "Low", ifelse(prof_med == 1, "Medium", "High"))]
cat("\nProficiency composition (stable subsample):\n")
print(table(Treat = md_stable$Treat, Prof = md_stable$prof_group))


cat("\n========== PART 1: Overall Event-Study (Stable) ==========\n\n")

ai_date <- as.Date("2020-10-26")
day_stable[, mon := floor_date(date, "month")]
day_stable[, mon_label := factor(format(mon, "%Y-%m"))]
day_stable[, mon_label := relevel(mon_label, ref = "2020-10")]

m_overall <- felm(orders_per_hour ~ mon_label : Treat
                  | rider_id + station_date | 0 | rider_id, data = day_stable)
cat("=== Stable subsample: overall event-study ===\n")
print(summary(m_overall)$coefficients)

ct_ov <- as.data.frame(summary(m_overall)$coefficients)
ct_ov$term <- rownames(ct_ov)
ct_ov$group <- "Overall"


cat("\n========== PART 2: Group-Level Event-Study (Stable) ==========\n\n")

m_grp <- felm(orders_per_hour ~ mon_label : Treat : prof_low
                               + mon_label : Treat : prof_med
                               + mon_label : Treat : prof_high
                               + mon_label : prof_med
                               + mon_label : prof_high
              | rider_id + station_date | 0 | rider_id, data = day_stable)
cat("=== Stable subsample: DDD coefficients ===\n")
print(summary(m_grp)$coefficients)

ct_grp <- as.data.frame(summary(m_grp)$coefficients)
ct_grp$term <- rownames(ct_grp)
ct_grp_treat <- ct_grp[grepl(":Treat:", ct_grp$term), ]
ct_grp_treat$group <- ifelse(grepl("prof_low", ct_grp_treat$term), "Low",
                      ifelse(grepl("prof_med", ct_grp_treat$term), "Medium", "High"))

# Combine
ct_all <- rbind(ct_ov, ct_grp_treat)
ct_all$sample <- "stable"


cat("\n========== PART 3: Comparison with Full Sample ==========\n\n")

# Load full sample results for side-by-side
ct_full <- fread("output/tables/13_long_term_event_study.csv")
ct_full$sample <- "full"

comparison <- rbind(ct_full, ct_all, fill = TRUE)


cat("\n========== PART 4: Figures ==========\n\n")

dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)

prep_plot <- function(ct_sub, grp_label) {
  ct_sub$mon <- gsub(":Treat.*","", gsub("mon_label","", ct_sub$term))
  ct_sub <- ct_sub[!grepl("Intercept", ct_sub$term), ]
  ct_sub$mon <- factor(ct_sub$mon, levels = sort(unique(ct_sub$mon)))
  se_col <- if ("Cluster s.e." %in% names(ct_sub)) "Cluster s.e." else "Cluster.s.e."
  ct_sub$ci_low  <- ct_sub$Estimate - 1.96 * ct_sub[[se_col]]
  ct_sub$ci_high <- ct_sub$Estimate + 1.96 * ct_sub[[se_col]]
  ct_sub$group <- grp_label
  ct_sub
}

# Overall
ct_ov_plot <- prep_plot(ct_ov, "Overall")

p1 <- ggplot(ct_ov_plot, aes(x = mon, y = Estimate)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  geom_pointrange(aes(ymin = ci_low, ymax = ci_high), color = "steelblue") +
  labs(x = "Month", y = "Treatment effect (orders/hour)",
       title = "Long-term event study: stable subsample (overall)",
       subtitle = sprintf("Riders active in all periods; N = %d rider-days, %d riders; ref = 2020-10",
                          nrow(day_stable), length(stable_ids))) +
  theme_bw(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figures/13c_stable_event_study.png", p1, width = 9, height = 5.5, dpi = 200)
cat("Saved: output/figures/13c_stable_event_study.png\n")

# By group
ct_low  <- prep_plot(ct_grp_treat[ct_grp_treat$group == "Low", ], "Low")
ct_med  <- prep_plot(ct_grp_treat[ct_grp_treat$group == "Medium", ], "Medium")
ct_high <- prep_plot(ct_grp_treat[ct_grp_treat$group == "High", ], "High")
ct_bygrp <- rbind(ct_low, ct_med, ct_high)
ct_bygrp$group <- factor(ct_bygrp$group, levels = c("Low", "Medium", "High"))

p2 <- ggplot(ct_bygrp, aes(x = mon, y = Estimate, color = group)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  geom_pointrange(aes(ymin = ci_low, ymax = ci_high), position = position_dodge(width = 0.3)) +
  scale_color_manual(values = c("Low" = "#e41a1c", "Medium" = "#377eb8", "High" = "#4daf4a")) +
  labs(x = "Month", y = "Treatment effect (orders/hour)", color = "Proficiency",
       title = "Long-term event study by proficiency group (stable subsample)",
       subtitle = sprintf("DDD; ref = 2020-10; N = %d rider-days", nrow(day_stable))) +
  theme_bw(base_size = 12) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1),
        legend.position = "bottom")
ggsave("output/figures/13c_stable_event_study_by_group.png", p2, width = 10, height = 6, dpi = 200)
cat("Saved: output/figures/13c_stable_event_study_by_group.png\n")

# 4-panel
ct_all_plot <- rbind(ct_ov_plot, ct_bygrp)
ct_all_plot$group <- factor(ct_all_plot$group, levels = c("Overall", "Low", "Medium", "High"))

p3 <- ggplot(ct_all_plot, aes(x = mon, y = Estimate)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "grey50") +
  geom_pointrange(aes(ymin = ci_low, ymax = ci_high), color = "steelblue") +
  facet_wrap(~ group, ncol = 2, scales = "free_y") +
  labs(x = "Month", y = "Treatment effect (orders/hour)",
       title = "Long-term event study: stable subsample (overall + by group)",
       subtitle = sprintf("Ref = 2020-10; N = %d rider-days, %d riders", nrow(day_stable), length(stable_ids))) +
  theme_bw(base_size = 11) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
ggsave("output/figures/13c_stable_event_study_panel.png", p3, width = 11, height = 8, dpi = 200)
cat("Saved: output/figures/13c_stable_event_study_panel.png\n")


cat("\n========== PART 5: Export Tables ==========\n\n")

dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

fwrite(ct_all, "output/tables/13c_stable_event_study.csv")
cat("Saved: output/tables/13c_stable_event_study.csv\n")

fwrite(bal_df, "output/tables/13c_stable_balance.csv")
cat("Saved: output/tables/13c_stable_balance.csv\n")

fwrite(comparison, "output/tables/13c_full_vs_stable_comparison.csv")
cat("Saved: output/tables/13c_full_vs_stable_comparison.csv\n")


cat("\n========== PART 6: Interpretation ==========\n\n")

fmt_coef_table <- function(ct_sub, label) {
  se_col <- if ("Cluster s.e." %in% names(ct_sub)) "Cluster s.e." else "Cluster.s.e."
  p_col  <- if ("Pr(>|t|)" %in% names(ct_sub)) "Pr(>|t|)" else "Pr..t.."
  rows <- sprintf("| %-35s | %+7.4f | %.4f | %.4f %s |",
                  ct_sub$term, ct_sub$Estimate, ct_sub[[se_col]], ct_sub[[p_col]],
                  ifelse(ct_sub[[p_col]] < 0.01, "***",
                  ifelse(ct_sub[[p_col]] < 0.05, "**",
                  ifelse(ct_sub[[p_col]] < 0.1, "*", ""))))
  c(sprintf("### %s", label),
    "| Term | Estimate | SE | p-value |",
    "|------|----------|------|---------|",
    rows, "")
}

fmt_bal_row <- function(r) {
  sprintf("| %-28s | %8.4f | %8.4f | %+6.3f | %.4f %s |",
          r$variable, r$mean_treated, r$mean_control, r$std_mean_diff,
          r$p_value, r$stars)
}

note <- c(
  "# 13c. Long-Term Event-Study — Stable Subsample",
  "",
  "## Purpose",
  "Address differential attrition concern identified in 13b balance check.",
  "Restrict to riders active in ALL three periods: pre-AI, post-AI 1-month, Dec-Feb extension.",
  "",
  "## Sample",
  sprintf("- Stable riders: %d (Treated=%d, Control=%d)",
          length(stable_ids), sum(md_stable$Treat==1), sum(md_stable$Treat==0)),
  sprintf("- vs. full 13b sample: 336 riders (168/168)"),
  sprintf("- Stable rider-days: %d", nrow(day_stable)),
  sprintf("- Coverage: %s ~ %s", min(day_stable$date), max(day_stable$date)),
  "",
  "## Covariate balance (stable subsample, pre-AI covariates)",
  "",
  "| Variable | Treated | Control | SMD | p-value |",
  "|----------|---------|---------|-----|---------|",
  sapply(1:nrow(bal_df), function(i) fmt_bal_row(bal_df[i])),
  "",
  sprintf("Covariates with |SMD| > 0.1: %d / %d", n_imbalanced, nrow(bal_df)),
  "",
  "## Proficiency composition",
  paste(capture.output(print(table(Treat=md_stable$Treat, Prof=md_stable$prof_group))), collapse="\n"),
  "",
  "## FE and clustering",
  "- Fixed effects: rider_id + station_date",
  "- Clustered SE: rider_id",
  "- Reference month: 2020-10",
  "",
  "## Event-study results (stable subsample)",
  "",
  fmt_coef_table(ct_ov[!grepl("Intercept", ct_ov$term), ], "Overall (mon x Treat)"),
  fmt_coef_table(ct_grp_treat[ct_grp_treat$group == "Low", ], "Low proficiency"),
  fmt_coef_table(ct_grp_treat[ct_grp_treat$group == "Medium", ], "Medium proficiency"),
  fmt_coef_table(ct_grp_treat[ct_grp_treat$group == "High", ], "High proficiency"),
  "",
  "## Figures",
  "- `output/figures/13c_stable_event_study.png` — overall",
  "- `output/figures/13c_stable_event_study_by_group.png` — group overlay",
  "- `output/figures/13c_stable_event_study_panel.png` — 4-panel",
  "",
  "## Output tables",
  "- `output/tables/13c_stable_event_study.csv` — coefficients",
  "- `output/tables/13c_stable_balance.csv` — covariate balance",
  "- `output/tables/13c_full_vs_stable_comparison.csv` — full vs stable comparison",
  "",
  sprintf("[%s] DONE", Sys.time())
)
writeLines(note, "output/interpretation/13c_long_term_stable.md")
cat("Saved: output/interpretation/13c_long_term_stable.md\n")

cat(sprintf("\n[%s] [13c] DONE  total = %.1f min\n",
            Sys.time(), as.numeric(difftime(Sys.time(), t0, units = "mins"))))
