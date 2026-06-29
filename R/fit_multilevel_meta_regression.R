# Clean multilevel meta-analysis template for the public dataset
# Main citation: Zhong, Y., Liu, L., & Brehm, L. (2026). Applied Psycholinguistics.
# DOI: https://doi.org/10.1017/S0142716426100630

library(readr)
library(dplyr)
library(metafor)
library(clubSandwich)

dat <- read_csv('data/processed/emotion_word_meta_effect_sizes.csv', show_col_types = FALSE)

# Factor coding matching the published analysis
dat <- dat %>%
  mutate(
    study_id = factor(study_id),
    effect_size_id = factor(effect_size_id),
    language_type = factor(language_type),
    language_background = factor(language_background),
    language_proficiency = factor(language_proficiency),
    valence = factor(valence),
    arousal = factor(arousal),
    word_type = factor(word_type),
    concreteness = factor(concreteness),
    task = factor(task)
  )

# Baseline five-level multilevel meta-analysis
model_overall <- rma.mv(
  yi = hedges_g,
  V = vg,
  random = ~ 1 | language_type / language_background / study_id / effect_size_id,
  data = dat,
  method = 'REML',
  test = 't'
)
print(summary(model_overall))
print(coef_test(model_overall, vcov = 'CR2', cluster = dat$study_id))

# Example moderator models
model_valence <- rma.mv(
  yi = hedges_g,
  V = vg,
  mods = ~ valence * language_proficiency,
  random = ~ 1 | language_type / language_background / study_id / effect_size_id,
  data = dat,
  method = 'REML',
  test = 't'
)
print(summary(model_valence))
print(coef_test(model_valence, vcov = 'CR2', cluster = dat$study_id))

model_task <- rma.mv(
  yi = hedges_g,
  V = vg,
  mods = ~ task * language_proficiency,
  random = ~ 1 | language_type / language_background / study_id / effect_size_id,
  data = dat,
  method = 'REML',
  test = 't'
)
print(summary(model_task))
print(coef_test(model_task, vcov = 'CR2', cluster = dat$study_id))
