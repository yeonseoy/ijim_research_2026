# =============================================================================
# 07c_dose_response_aiorders_by_group.R
# Dose-response using share_aiorders_day (AI-assigned orders / total orders)
# Group-level analysis + density plots
# =============================================================================

setwd("/Users/yeonseo.kim/Documents/GitHub/ijim_research_2026")
options(width = 200)
suppressPackageStartupMessages({
  library(data.table); library(lfe); library(ggplot2)
})

load("previous_resource/ISR_submitted ver_data.RData")
day <- as.data.table(data_day_matched1)

# share_aiorders_day
day[, share_aiorders_day := fifelse(total_orders > 0, total_aiorders / total_orders, 0)]

# group labels
day[, group := factor(
  fifelse(prof_low == 1, "Low-proficiency",
  fifelse(prof_med == 1, "Medium-proficiency", "High-proficiency")),
  levels = c("Low-proficiency", "Medium-proficiency", "High-proficiency")
)]

post <- day[After == 1 & Treat == 1]
cat("=== Post-AI treated sample ===\n")
cat("Total rider-days:", nrow(post), "\n\n")

# ---------------------------------------------------------------
# 1. Descriptive stats by group
# ---------------------------------------------------------------
cat("=== share_aiorders_day descriptives by group ===\n")
desc <- post[, .(
  n_riderdays = .N,
  n_riders = uniqueN(rider_id),
  mean = round(mean(share_aiorders_day), 4),
  sd = round(sd(share_aiorders_day), 4),
  median = round(median(share_aiorders_day), 4),
  p75 = round(quantile(share_aiorders_day, 0.75), 4),
  pct_zero = round(mean(share_aiorders_day == 0) * 100, 1),
  pct_positive = round(mean(share_aiorders_day > 0) * 100, 1)
), by = group]
print(desc)

# Welch ANOVA
cat("\n=== Welch ANOVA: share_aiorders_day ===\n")
wa <- oneway.test(share_aiorders_day ~ group, data = post, var.equal = FALSE)
print(wa)

cat("\n=== Pairwise t-test (Welch, Bonferroni) ===\n")
pw <- pairwise.t.test(post$share_aiorders_day, post$group, p.adjust.method = "bonferroni", pool.sd = FALSE)
print(pw)

cat("\n=== Kruskal-Wallis ===\n")
kw <- kruskal.test(share_aiorders_day ~ group, data = post)
print(kw)

cat("\n=== Pairwise Wilcoxon (Bonferroni) ===\n")
pww <- pairwise.wilcox.test(post$share_aiorders_day, post$group, p.adjust.method = "bonferroni")
print(pww)

# ---------------------------------------------------------------
# 2. DDD regression: share_aiorders_day x group
# ---------------------------------------------------------------
cat("\n========================================\n")
cat("=== DID: share_aiorders_day (full sample) ===\n")
cat("========================================\n")

m_did <- felm(orders_per_hour ~ After:Treat:share_aiorders_day + After:Treat +
                After:share_aiorders_day + Treat:share_aiorders_day + share_aiorders_day
              | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DID ---\n")
print(summary(m_did))

cat("\n========================================\n")
cat("=== DDD: share_aiorders_day x group ===\n")
cat("========================================\n")

m_ddd <- felm(orders_per_hour ~
                After:Treat:share_aiorders_day:prof_low +
                After:Treat:share_aiorders_day:prof_med +
                After:Treat:share_aiorders_day:prof_high +
                After:Treat:prof_low + After:Treat:prof_med + After:Treat:prof_high +
                After:share_aiorders_day + Treat:share_aiorders_day + share_aiorders_day
              | rider_id + station_date | 0 | rider_id, data = day)
cat("\n--- DDD ---\n")
print(summary(m_ddd))

# ---------------------------------------------------------------
# 3. Binscatter by group
# ---------------------------------------------------------------
post[, intensity_bin := cut(share_aiorders_day,
  breaks = c(-0.001, 0, 0.1, 0.2, 0.3, 0.5, 0.7, 1.001),
  labels = c("0%","(0,10]","(10,20]","(20,30]","(30,50]","(50,70]","(70,100]"),
  include.lowest = TRUE)]

bin_group <- post[, .(
  n = .N,
  mean_prod = mean(orders_per_hour, na.rm = TRUE),
  se_prod = sd(orders_per_hour, na.rm = TRUE) / sqrt(.N),
  mean_intensity = mean(share_aiorders_day)
), by = .(group, intensity_bin)][order(group, mean_intensity)]

cat("\n=== Binscatter by group ===\n")
print(bin_group)

# ---------------------------------------------------------------
# 4. Save results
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
  extract_coefs(m_did, "DID_share_aiorders"),
  extract_coefs(m_ddd, "DDD_share_aiorders_by_group")
))
fwrite(all_results, "output/tables/07c_dose_response_aiorders_by_group.csv")
cat("\nSaved -> output/tables/07c_dose_response_aiorders_by_group.csv\n")

fwrite(desc, "output/tables/07c_aiorders_descriptives_by_group.csv")
cat("Saved -> output/tables/07c_aiorders_descriptives_by_group.csv\n")

fwrite(bin_group, "output/tables/07c_aiorders_binscatter_by_group.csv")
cat("Saved -> output/tables/07c_aiorders_binscatter_by_group.csv\n")

# ---------------------------------------------------------------
# 5. Density plots
# ---------------------------------------------------------------

# 5a. Full density (including zero)
p1 <- ggplot(post, aes(x = share_aiorders_day, fill = group, color = group)) +
  geom_density(alpha = 0.25, linewidth = 0.7) +
  scale_fill_manual(values = c("Low-proficiency" = "tomato",
                                "Medium-proficiency" = "steelblue",
                                "High-proficiency" = "darkgreen")) +
  scale_color_manual(values = c("Low-proficiency" = "tomato",
                                 "Medium-proficiency" = "steelblue",
                                 "High-proficiency" = "darkgreen")) +
  labs(x = "Daily AI order share (AI-assigned orders / total orders)",
       y = "Density",
       fill = "Proficiency", color = "Proficiency",
       title = "Distribution of AI order assignment share by proficiency group",
       subtitle = "Post-AI treated rider-days (N=3,800); includes zero-usage days") +
  theme_bw(base_size = 12) +
  theme(legend.position = "top")
ggsave("output/figures/07c_aiorders_share_density_all.png", p1, width = 9, height = 5.5, dpi = 200)
cat("Saved -> 07c_aiorders_share_density_all.png\n")

# 5b. Positive only
post_pos <- post[share_aiorders_day > 0]
cat("\nPositive-only:", nrow(post_pos), "/", nrow(post), "\n")

p2 <- ggplot(post_pos, aes(x = share_aiorders_day, fill = group, color = group)) +
  geom_density(alpha = 0.25, linewidth = 0.7) +
  scale_fill_manual(values = c("Low-proficiency" = "tomato",
                                "Medium-proficiency" = "steelblue",
                                "High-proficiency" = "darkgreen")) +
  scale_color_manual(values = c("Low-proficiency" = "tomato",
                                 "Medium-proficiency" = "steelblue",
                                 "High-proficiency" = "darkgreen")) +
  labs(x = "Daily AI order share (AI-assigned orders / total orders)",
       y = "Density",
       fill = "Proficiency", color = "Proficiency",
       title = "Distribution of AI order share by proficiency group (positive only)",
       subtitle = paste0("Post-AI treated rider-days with AI orders > 0 (N=", nrow(post_pos), ")")) +
  theme_bw(base_size = 12) +
  theme(legend.position = "top")
ggsave("output/figures/07c_aiorders_share_density_positive.png", p2, width = 9, height = 5.5, dpi = 200)
cat("Saved -> 07c_aiorders_share_density_positive.png\n")

# 5c. Binscatter plot by group
bin_plot <- bin_group[n >= 10]
p3 <- ggplot(bin_plot, aes(x = mean_intensity, y = mean_prod, color = group)) +
  geom_pointrange(aes(ymin = mean_prod - 1.96*se_prod, ymax = mean_prod + 1.96*se_prod),
                  size = 0.5, position = position_dodge(width = 0.02)) +
  geom_smooth(method = "lm", se = FALSE, linewidth = 0.7) +
  scale_color_manual(values = c("Low-proficiency" = "tomato",
                                 "Medium-proficiency" = "steelblue",
                                 "High-proficiency" = "darkgreen")) +
  labs(x = "Mean AI order share within bin",
       y = "Mean productivity (orders/hour)",
       color = "Proficiency",
       title = "Dose-response: AI order share -> productivity by proficiency group",
       subtitle = "Post-AI treated rider-days; bins with n >= 10; 95% CI") +
  theme_bw(base_size = 12) +
  theme(legend.position = "top")
ggsave("output/figures/07c_aiorders_dose_response_by_group.png", p3, width = 9, height = 5.5, dpi = 200)
cat("Saved -> 07c_aiorders_dose_response_by_group.png\n")

# 5d. Zero proportion bar chart
prop_dt <- post[, .(
  zero = sum(share_aiorders_day == 0) / .N,
  positive = sum(share_aiorders_day > 0) / .N
), by = group]
prop_long <- melt(prop_dt, id.vars = "group", variable.name = "usage", value.name = "proportion")

p4 <- ggplot(prop_long, aes(x = group, y = proportion, fill = usage)) +
  geom_col(width = 0.6) +
  geom_text(aes(label = sprintf("%.1f%%", proportion * 100)),
            position = position_stack(vjust = 0.5), size = 4) +
  scale_fill_manual(values = c("zero" = "grey70", "positive" = "steelblue"),
                    labels = c("No AI orders", "Has AI orders")) +
  labs(x = "", y = "Proportion of rider-days", fill = "",
       title = "Zero vs. positive AI order share by proficiency group",
       subtitle = "Post-AI treated rider-days (N=3,800)") +
  theme_bw(base_size = 12) +
  theme(legend.position = "top")
ggsave("output/figures/07c_aiorders_zero_proportion.png", p4, width = 7, height = 5, dpi = 200)
cat("Saved -> 07c_aiorders_zero_proportion.png\n")

cat("\n[07c] DONE\n")
