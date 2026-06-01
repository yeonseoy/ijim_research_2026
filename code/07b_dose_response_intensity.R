# =============================================================================
# 07b_dose_response_intensity.R
# R1-3B extended: AI usage intensity from rec_change log
# Three intensity measures:
#   (1) daily_ai_share   — daily AI ON time / total labor hours (rider-day)
#   (2) daily_ai_minutes — daily AI ON time in minutes (rider-day)
#   (3) rider_avg_share  — rider-level average AI ON share across post-AI days (time-invariant)
# =============================================================================

setwd("/Users/yeonseo.kim/Documents/GitHub/ijim_research_2026")
options(width = 200)
suppressPackageStartupMessages({
  for (p in c("data.table","lfe","ggplot2")) {
    if (!requireNamespace(p, quietly = TRUE)) install.packages(p, repos = "https://cloud.r-project.org")
  }
  library(data.table); library(lfe); library(ggplot2)
})

load("previous_resource/ISR_submitted ver_data.RData")
day <- as.data.table(data_day_matched1)
rc  <- as.data.table(rec_change)

cat("=== rec_change: ", nrow(rc), "rows,", uniqueN(rc$rider_id), "riders ===\n")

# ---------------------------------------------------------------
# Step 1: Compute daily AI ON duration per rider-day from rec_change
# type_auto == 1 means opt-in; auto_duration is minutes until next opt-out
# ---------------------------------------------------------------

# Keep only opt-in events (type_auto == 1) with non-NA duration
rc_on <- rc[type_auto == 1 & !is.na(auto_duration)]
cat("Opt-in events with duration:", nrow(rc_on), "\n")

# Sum auto_duration per rider-day (in minutes)
daily_ai <- rc_on[, .(ai_on_minutes = sum(auto_duration, na.rm = TRUE)),
                  by = .(rider_id, date)]
cat("Rider-day observations with AI usage:", nrow(daily_ai), "\n")

# ---------------------------------------------------------------
# Step 2: Merge with day-level data
# ---------------------------------------------------------------

day <- merge(day, daily_ai, by = c("rider_id", "date"), all.x = TRUE)

# For pre-AI period and control riders (no rec_change log), AI ON = 0
day[is.na(ai_on_minutes), ai_on_minutes := 0]

# Var 1: daily AI ON share = ai_on_minutes / total_labor (converted to minutes)
day[, daily_ai_share := ai_on_minutes / (total_labor * 60)]
# Cap at 1 (in case auto_duration slightly exceeds total_labor due to measurement)
day[daily_ai_share > 1, daily_ai_share := 1]

# Var 2: daily AI ON minutes (already computed)
# ai_on_minutes is ready

# Var 3: rider-level average AI share across post-AI days (time-invariant)
rider_avg <- day[After == 1 & Treat == 1,
                 .(rider_avg_share = mean(daily_ai_share, na.rm = TRUE)),
                 by = rider_id]
day <- merge(day, rider_avg, by = "rider_id", all.x = TRUE)
day[is.na(rider_avg_share), rider_avg_share := 0]

# ---------------------------------------------------------------
# Step 3: Descriptive stats (post-AI treated only)
# ---------------------------------------------------------------

cat("\n=== Descriptive stats: Post-AI Treated riders ===\n")
post_treat <- day[After == 1 & Treat == 1]
cat("N rider-days:", nrow(post_treat), "\n")
cat("\n--- daily_ai_share ---\n")
print(summary(post_treat$daily_ai_share))
cat("\n--- ai_on_minutes ---\n")
print(summary(post_treat$ai_on_minutes))
cat("\n--- rider_avg_share ---\n")
print(summary(post_treat$rider_avg_share))

# Save descriptive stats
desc <- post_treat[, .(
  mean_ai_share   = mean(daily_ai_share),
  sd_ai_share     = sd(daily_ai_share),
  median_ai_share = median(daily_ai_share),
  mean_ai_min     = mean(ai_on_minutes),
  sd_ai_min       = sd(ai_on_minutes),
  median_ai_min   = median(ai_on_minutes)
)]
fwrite(desc, "output/tables/07b_intensity_descriptives.csv")
cat("\nSaved → output/tables/07b_intensity_descriptives.csv\n")

# ---------------------------------------------------------------
# Step 4: DID models with intensity interaction
# ---------------------------------------------------------------

cat("\n========================================\n")
cat("=== Model 1: Daily AI share (time-varying) ===\n")
cat("========================================\n")

# DID with intensity: After × Treat × daily_ai_share
m1_did <- felm(orders_per_hour ~ After:Treat:daily_ai_share + After:Treat +
                 After:daily_ai_share + Treat:daily_ai_share + daily_ai_share
               | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DID with daily_ai_share ---\n")
print(summary(m1_did))

# DDD with intensity × proficiency group
m1_ddd <- felm(orders_per_hour ~
                 After:Treat:daily_ai_share:prof_low +
                 After:Treat:daily_ai_share:prof_med +
                 After:Treat:daily_ai_share:prof_high +
                 After:Treat:prof_low + After:Treat:prof_med + After:Treat:prof_high +
                 After:daily_ai_share + Treat:daily_ai_share + daily_ai_share
               | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DDD with daily_ai_share × group ---\n")
print(summary(m1_ddd))

cat("\n========================================\n")
cat("=== Model 2: Daily AI ON minutes (time-varying) ===\n")
cat("========================================\n")

m2_did <- felm(orders_per_hour ~ After:Treat:ai_on_minutes + After:Treat +
                 After:ai_on_minutes + Treat:ai_on_minutes + ai_on_minutes
               | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DID with ai_on_minutes ---\n")
print(summary(m2_did))

m2_ddd <- felm(orders_per_hour ~
                 After:Treat:ai_on_minutes:prof_low +
                 After:Treat:ai_on_minutes:prof_med +
                 After:Treat:ai_on_minutes:prof_high +
                 After:Treat:prof_low + After:Treat:prof_med + After:Treat:prof_high +
                 After:ai_on_minutes + Treat:ai_on_minutes + ai_on_minutes
               | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DDD with ai_on_minutes × group ---\n")
print(summary(m2_ddd))

cat("\n========================================\n")
cat("=== Model 3: Rider-level average AI share (time-invariant) ===\n")
cat("========================================\n")

# For time-invariant measure: interact with After only (absorbed by rider FE otherwise)
m3_did <- felm(orders_per_hour ~ After:rider_avg_share + After:Treat
               | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DID with rider_avg_share ---\n")
print(summary(m3_did))

m3_ddd <- felm(orders_per_hour ~
                 After:rider_avg_share:prof_low +
                 After:rider_avg_share:prof_med +
                 After:rider_avg_share:prof_high +
                 After:Treat:prof_low + After:Treat:prof_med + After:Treat:prof_high
               | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DDD with rider_avg_share × group ---\n")
print(summary(m3_ddd))

# ---------------------------------------------------------------
# Step 5: Collect results into a summary table
# ---------------------------------------------------------------

extract_coefs <- function(model, model_name) {
  ct <- as.data.frame(summary(model)$coefficients)
  ct$term <- rownames(ct)
  ct$model <- model_name
  ct <- ct[, c("model","term","Estimate","Cluster s.e.","Pr(>|t|)")]
  names(ct) <- c("model","term","estimate","se","p_value")
  as.data.table(ct)
}

all_results <- rbindlist(list(
  extract_coefs(m1_did, "DID_daily_share"),
  extract_coefs(m1_ddd, "DDD_daily_share"),
  extract_coefs(m2_did, "DID_daily_minutes"),
  extract_coefs(m2_ddd, "DDD_daily_minutes"),
  extract_coefs(m3_did, "DID_rider_avg_share"),
  extract_coefs(m3_ddd, "DDD_rider_avg_share")
))

fwrite(all_results, "output/tables/07b_dose_response_intensity.csv")
cat("\nSaved → output/tables/07b_dose_response_intensity.csv\n")

# ---------------------------------------------------------------
# Step 6: Binscatter — daily_ai_share vs productivity (post-AI treated)
# ---------------------------------------------------------------

post_treat[, share_bin := cut(daily_ai_share, breaks = seq(0, 1, 0.1), include.lowest = TRUE)]
bin_means <- post_treat[!is.na(share_bin),
                        .(mean_prod = mean(orders_per_hour),
                          se_prod = sd(orders_per_hour)/sqrt(.N),
                          n = .N),
                        by = share_bin]
bin_means[, midpoint := seq(0.05, by = 0.1, length.out = .N)]

p1 <- ggplot(bin_means, aes(x = midpoint, y = mean_prod)) +
  geom_pointrange(aes(ymin = mean_prod - 1.96*se_prod, ymax = mean_prod + 1.96*se_prod), size = 0.6) +
  geom_smooth(method = "lm", se = TRUE, color = "steelblue", alpha = 0.2) +
  labs(x = "Daily AI ON share (AI minutes / total labor)",
       y = "Daily productivity (orders/hour)",
       title = "Dose-response: AI usage intensity vs. productivity",
       subtitle = "Post-AI treated rider-days; binscatter (10 bins) with linear fit; 95% CI") +
  theme_bw(base_size = 12)
ggsave("output/figures/07b_dose_response_intensity.png", p1, width = 8, height = 5, dpi = 200)
cat("Saved → output/figures/07b_dose_response_intensity.png\n")

# By group
post_treat[, group := fifelse(prof_low == 1, "Low-proficiency",
                     fifelse(prof_med == 1, "Medium-proficiency", "High-proficiency"))]
bin_group <- post_treat[!is.na(share_bin),
                        .(mean_prod = mean(orders_per_hour),
                          se_prod = sd(orders_per_hour)/sqrt(.N),
                          n = .N),
                        by = .(group, share_bin)]
bin_group[, midpoint := as.numeric(gsub("\\[|\\(|,.*","", as.character(share_bin))) + 0.05]

p2 <- ggplot(bin_group[n >= 5], aes(x = midpoint, y = mean_prod, color = group)) +
  geom_pointrange(aes(ymin = mean_prod - 1.96*se_prod, ymax = mean_prod + 1.96*se_prod),
                  size = 0.4, position = position_dodge(width = 0.03)) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.7) +
  scale_color_manual(values = c("Low-proficiency" = "tomato",
                                 "Medium-proficiency" = "steelblue",
                                 "High-proficiency" = "darkgreen")) +
  labs(x = "Daily AI ON share (AI minutes / total labor)",
       y = "Daily productivity (orders/hour)",
       color = "Proficiency group",
       title = "Dose-response by proficiency group",
       subtitle = "Post-AI treated rider-days; bins with n ≥ 5; 95% CI") +
  theme_bw(base_size = 12)
ggsave("output/figures/07b_dose_response_by_group.png", p2, width = 9, height = 5.5, dpi = 200)
cat("Saved → output/figures/07b_dose_response_by_group.png\n")

# ---------------------------------------------------------------
# Step 7: Interpretation note
# ---------------------------------------------------------------

note <- c(
  "# 07b Dose-Response: AI Usage Intensity (rec_change log)",
  "",
  "## Three intensity measures",
  "1. **daily_ai_share**: daily AI ON minutes / (total_labor × 60) — time-varying, rider-day level",
  "2. **ai_on_minutes**: daily AI ON duration in minutes — time-varying, rider-day level",
  "3. **rider_avg_share**: rider-level mean of daily_ai_share across post-AI days — time-invariant",
  "",
  "## Source data",
  "- rec_change: 43,897 on/off log entries from 400 riders (2020-10-26 to 2020-11-30)",
  "- type_auto = 1 → opt-in event; auto_duration = minutes until next opt-out",
  "",
  "## Models",
  "- DID: orders_per_hour ~ After × Treat × intensity + FE(rider + station_date) | cluster rider",
  "- DDD: orders_per_hour ~ After × Treat × intensity × prof_group + FE | cluster rider",
  "",
  "## Caveat",
  "- Daily AI share is endogenous: riders who are more productive may choose to keep AI on longer,",
  "  or conversely, riders struggling may toggle AI more. Interpret as association, not causal dose-response.",
  "- rider_avg_share is time-invariant but still reflects self-selection into AI usage.",
  "",
  "## Reviewer address",
  "- R1-3B: three complementary intensity measures constructed from actual on/off logs, reported as supplementary."
)
writeLines(note, "output/interpretation/07b_dose_response_intensity.md")
cat("Saved → output/interpretation/07b_dose_response_intensity.md\n")

cat("\n[07b] DONE\n")
