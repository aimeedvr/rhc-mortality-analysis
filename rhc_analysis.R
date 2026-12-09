library(tidyverse)
library(MatchIt)
library(cobalt)

# ---------------------------------------------------------
# 1. LOAD & CLEAN DATA
# ---------------------------------------------------------

dataset <- read_csv("rhc-demo.csv",
                    col_select = c(-1, -ptid, -survtime, -urin1, -adld3p)) |>
  mutate(across(where(is.character), factor)) |>
  mutate(across(death:chrpulhx, factor))

# ---------------------------------------------------------
# 2. BASELINE COMPARISON & PROPENSITY SCORE MATCHING
# ---------------------------------------------------------
# Prepare clean modeling dataset (excluding cat2 due to missingness and death outcome)

df_clean <- dataset %>%
  select(-cat2, -death) %>%
  mutate(swang1 = as.integer(swang1 == "RHC")) %>%
  na.omit()

# Fit 1:1 nearest-neighbor propensity score model
match_output <- matchit(
  swang1 ~ .,
  data = df_clean,
  method = "nearest",
  distance = "glm",
  ratio = 1,
  replace = FALSE
)

# Check covariate balance before and after matching
summary(match_output)

# Extract 1:1 matched dataset and re-attach 30-day mortality outcome
matched_df <- match.data(match_output)
matched_df$death <- dataset[rownames(matched_df), "death", drop = TRUE]

# Estimate treatment effect on 30-day mortality post-matching
fit_matched <- glm(
  death ~ swang1,
  data = matched_df,
  family = binomial(link = "logit")
)
summary(fit_matched)

# ---------------------------------------------------------
# 3. CHART 1: Baseline Arterial Oxygenation (Severity Gap)
# ---------------------------------------------------------

chart1_data <- dataset %>%
  mutate(Group = ifelse(swang1 == "RHC", "Received RHC", "No RHC"))

ggplot(chart1_data, aes(x = Group, y = pafi1, fill = Group)) +
  geom_boxplot(width = 0.45, alpha = 0.85, outlier.alpha = 0.25, color = "#222222") +
  scale_fill_manual(values = c("No RHC" = "#8da0cb", "Received RHC" = "#fc8d62")) +
  labs(
    title = "Patients Who Received Heart Catheterization Were Sicker at Admission",
    subtitle = "Baseline arterial oxygenation (PaO2/FiO2 ratio) across 5,735 ICU patients. Lower values indicate worse respiratory distress.",
    x = NULL,
    y = "PaO2 / FiO2 Ratio",
    caption = "Source: Connors et al. (1996) RHC Dataset | Analysis by Aimee Dastin"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    legend.position = "none",
    plot.title = element_text(face = "bold", size = 15),
    plot.subtitle = element_text(color = "#444444", size = 11, margin = margin(b = 15)),
    plot.caption = element_text(color = "#666666", size = 9, margin = margin(t = 12)),
    panel.grid.minor = element_blank()
  )

ggsave("chart1_baseline_oxygenation.png", width = 8, height = 5, dpi = 300)

# ---------------------------------------------------------
# 4. CHART 2: 30-Day Mortality Before vs. After Matching
# ---------------------------------------------------------

raw_rates <- dataset %>%
  mutate(
    Sample = "1. Raw Data (Unmatched)",
    Group = ifelse(swang1 == "RHC", "Received RHC", "No RHC"),
    died = as.numeric(as.character(death))
  ) %>%
  group_by(Sample, Group) %>%
  summarise(mortality_rate = mean(died, na.rm = TRUE) * 100, .groups = "drop")

matched_rates <- matched_df %>%
  mutate(
    Sample = "2. After Propensity Score Matching",
    Group = ifelse(swang1 == 1, "Received RHC", "No RHC"),
    died = as.numeric(as.character(death))
  ) %>%
  group_by(Sample, Group) %>%
  summarise(mortality_rate = mean(died, na.rm = TRUE) * 100, .groups = "drop")

plot2_data <- bind_rows(raw_rates, matched_rates)

ggplot(plot2_data, aes(x = Sample, y = mortality_rate, fill = Group)) +
  geom_col(position = position_dodge(width = 0.65), width = 0.55) +
  geom_text(
    aes(label = sprintf("%.1f%%", mortality_rate)),
    position = position_dodge(width = 0.65),
    vjust = -0.5,
    fontface = "bold",
    size = 4
  ) +
  scale_y_continuous(limits = c(0, 80), labels = function(x) paste0(x, "%")) +
  scale_fill_manual(values = c("No RHC" = "#8da0cb", "Received RHC" = "#fc8d62")) +
  labs(
    title = "Matching Equivalent Patients Eliminates the Apparent Survival Gap",
    subtitle = "30-day mortality rate before and after 1:1 propensity score matching (n = 4,368 matched patients)",
    x = NULL,
    y = "30-Day Mortality Rate",
    fill = NULL,
    caption = "Note: Post-matching difference is not statistically significant (p = 0.547). Source: Connors et al. (1996)"
  ) +
  theme_minimal(base_size = 13) +
  theme(
    legend.position = "top",
    plot.title = element_text(face = "bold", size = 15),
    plot.subtitle = element_text(color = "#444444", size = 11, margin = margin(b = 10)),
    plot.caption = element_text(color = "#666666", size = 9, margin = margin(t = 12)),
    panel.grid.minor = element_blank()
  )

ggsave("chart2_mortality_comparison.png", width = 8, height = 5, dpi = 300)
