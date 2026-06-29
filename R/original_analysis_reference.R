library(meta)
library(ggplot2)
library(metafor)
library(clubSandwich)
library(tidyverse)
library(Hmisc)
library(readxl)
library(emmeans)


################ Prepare the data################
metadata1 <- read_xlsx('coding_sheet_emotion.xlsx')
metadata1$Study <- as.factor(metadata1$Study) 
metadata1$ES.id <- as.factor(metadata1$ES.id) 
metadata1$language_type <- as.factor(metadata1$language_type) 
metadata1$language_background <- as.factor(metadata1$language_background) 
metadata1$valence <- as.factor(metadata1$valence) 
metadata1$proficiency <- as.factor(metadata1$language_proficiency) 
metadata1$word_type <- as.factor(metadata1$word_type) 
metadata1$concreteness <- as.factor(metadata1$concreteness) 
metadata1$arousal <- as.factor(metadata1$arousal) 
metadata1$task <- as.factor(metadata1$task) 
metadata1$nativeness <- as.factor(metadata1$nativeness) 
metadata1$frequency <- as.numeric(metadata1$frequency) 
metadata1$OTAN <- as.numeric(metadata1$OTAN) 
metadata1$PTAN <- as.numeric(metadata1$PTAN)
metadata1$length_raw <- as.numeric(metadata1$length_raw)
metadata1 <- metadata1 %>%
  mutate(length = case_when(
    length_raw <= quantile(length_raw, 1/3, na.rm = TRUE) ~ 0,
    length_raw <= quantile(length_raw, 2/3, na.rm = TRUE) ~ 1,
    TRUE ~ 2
  ))

metadata1$length <- as.factor(metadata1$length)


########sensitivity analysis#######
#1.outliers
mean_hedge <- mean(metadata1$Hedge)
sd_hedge <- sd(metadata1$Hedge)

threshold <- 2

outliers_hedge <- metadata1$Hedge[abs(metadata1$Hedge - mean_hedge) > threshold * sd_hedge]

print("Outliers in hedge:")
print(outliers_hedge)

metadata1 <- metadata1[!(abs(metadata1$Hedge - mean_hedge) > threshold * sd_hedge), ]


#2. publication

metadata1 <- subset(metadata1, publication %in% "0")
##########################################################
###Publication bias
#two levels
model.2L<- rma(yi=metadata1$Hedge, vi=metadata1$Vg, data = metadata1,
               method = "ML", test = "knha")
###Egger test
regtest(model.2L,predictor = "vi")
###fsn
fsn(metadata1$Hedge, metadata1$Vg, data = metadata1)
###fsn_Orwin
fsn(metadata1$Hedge, metadata1$Vg, data = metadata1,type = "Orwin", weighted = TRUE)
###trim and fill method
trimfill(model.2L)

##three levels
###funnel plot with RVE
mod.model.full <- rma.mv(yi = metadata1$Hedge, V = metadata1$Vg,
                         slab = metadata1$Study, data = metadata1,
                         random = ~ 1 | language_type/language_background/Study/ES.id,
                         test = "t", method = "REML")



png(file='funnel_RVE.png', width = 16, height = 12, units = 'cm', res = 800)
funnel(mod.model.full,cex=1,pch=21)
dev.off()

###Egger test with cluster robust variance estimation
va <- (4*metadata1$N)/(metadata1$N*metadata1$N)
pb.mod.model <- rma.mv(yi = metadata1$Hedge, V = metadata1$Vg,
                       data = metadata1,
                       slab = Study,
                       random =  ~ 1 |language_type/language_background/Study/ES.id,
                       test = "t", method = "REML",
                       mods = ~sqrt(va))
summary(pb.mod.model)

coef_test(pb.mod.model,
          vcov = "CR2") #p > 0.05  no serious publication bias


#Prediction interval
##forest plot
metadata1$SE <- sqrt(metadata1$Vg/metadata1$N)

m.gen <- metagen(TE = metadata1$Hedge,
                 seTE = metadata1$SE,
                 studlab = Study,
                 data = metadata1,
                 sm = "Hedge's g",
                 fixed = FALSE,
                 random = TRUE,
                 method.tau = "REML",
                 hakn = TRUE)

png(file = "forestplot.png", width = 2800, height = 25000, res = 300)

forest.meta(m.gen,
            prediction = TRUE,
            print.tau2 = FALSE,
            print.I2 = FALSE,
            leftlabs = c("Author", "g", "SE"))

dev.off()


################# RQ1 ###############
mod.model.full <- rma.mv(yi = metadata1$Hedge, V = metadata1$Vg, 
                         data = metadata1,
                         slab = Study,
                         random = ~ 1 |language_type/language_background/Study/ES.id, 
                         test = "t", method = "REML")

test.result.full <- coef_test(mod.model.full, 
          vcov = "CR2")

alpha <- 0.05

df <- test.result.full$df_Satt

coef <- test.result.full$beta

se <- test.result.full$SE

critical_value <- qt(1 - alpha / 2, df)

lower_bound <- (coef - critical_value * se) %>% round(3)
upper_bound <- (coef + critical_value * se) %>% round(3)


confidence_interval <- c(lower_bound, upper_bound)
print(confidence_interval)


###############RQ2&RQ3: Emotional variable#####################

###valence 
mod.model.valence <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ valence*relevel(proficiency,ref = 1))

variable_names <- rownames(mod.model.valence$beta)


model_results <- coef_test(mod.model.valence, vcov = "CR2")


variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.valence$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.valence$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.valence$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.valence$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.valence$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 



mod.model.valence_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ valence)

variable_names <- rownames(mod.model.valence_full$beta)


model_results <- coef_test(mod.model.valence_full, vcov = "CR2")


variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}



###arousal

mod.model.arousal <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ arousal*relevel(proficiency,ref = 1))

variable_names <- rownames(mod.model.arousal$beta)


model_results <- coef_test(mod.model.arousal, vcov = "CR2")


variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.arousal$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.arousal$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.arousal$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.arousal$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.arousal$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 

mod.model.arousal_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ arousal)

variable_names <- rownames(mod.model.arousal_full$beta)


model_results <- coef_test(mod.model.arousal_full, vcov = "CR2")


variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}




###word_type
mod.model.word_type <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ word_type*relevel(proficiency,ref = 1))

variable_names <- rownames(mod.model.word_type$beta)


model_results <- coef_test(mod.model.word_type, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.word_type$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.word_type$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.word_type$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.word_type$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.word_type$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 



mod.model.word_type_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ word_type)

variable_names <- rownames(mod.model.word_type_full$beta)


model_results <- coef_test(mod.model.word_type_full, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}



###############RQ2&RQ3: linguistic variable#####################
###length
mod.model.length <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ length*relevel(proficiency,ref = 1))


variable_names <- rownames(mod.model.length$beta)


model_results <- coef_test(mod.model.length, vcov = "CR2")


variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.length$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.length$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.length$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.length$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.length$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 


mod.model.length <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ length)


variable_names <- rownames(mod.model.length$beta)


model_results <- coef_test(mod.model.length, vcov = "CR2")


variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}



###concreteness
mod.model.concreteness <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ concreteness*relevel(proficiency,ref = 3))

variable_names <- rownames(mod.model.concreteness$beta)


model_results <- coef_test(mod.model.concreteness, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.concreteness$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.concreteness$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.concreteness$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.concreteness$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.concreteness$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 


mod.model.concreteness_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ concreteness)

variable_names <- rownames(mod.model.concreteness_full$beta)


model_results <- coef_test(mod.model.concreteness_full, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}



###frequency
mod.model.frequency <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ frequency*relevel(proficiency,ref = 1))

variable_names <- rownames(mod.model.frequency$beta)


model_results <- coef_test(mod.model.frequency, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.frequency$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.frequency$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.frequency$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.frequency$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.frequency$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 


mod.model.frequency_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ frequency)

variable_names <- rownames(mod.model.frequency_full$beta)


model_results <- coef_test(mod.model.frequency_full, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}




### OTAN
mod.model.OTAN <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ OTAN*proficiency)

variable_names <- rownames(mod.model.OTAN$beta)


model_results <- coef_test(mod.model.OTAN, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.OTAN$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.OTAN$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.OTAN$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.OTAN$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.OTAN$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 


mod.model.OTAN_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ OTAN)

variable_names <- rownames(mod.model.OTAN_full$beta)


model_results <- coef_test(mod.model.OTAN_full, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


### PTAN
mod.model.PTAN <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ PTAN*proficiency)

variable_names <- rownames(mod.model.PTAN$beta)


model_results <- coef_test(mod.model.PTAN, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.PTAN$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.PTAN$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.PTAN$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.PTAN$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.PTAN$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 


mod.model.PTAN_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ PTAN)

variable_names <- rownames(mod.model.PTAN_full$beta)


model_results <- coef_test(mod.model.PTAN_full, vcov = "CR2")

variable_names <- model_results$Coef

for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}



###############RQ2&RQ3: task#####################
mod.model.task <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ task*relevel(proficiency,ref = 1))

variable_names <- rownames(mod.model.task$beta)


model_results <- coef_test(mod.model.task, vcov = "CR2")

variable_names <- model_results$Coef



for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}


###Calculate R square
####total R square
(sum(mod.model.full$sigma2) - sum(mod.model.task$sigma2)) / sum(mod.model.full$sigma2) 

###L4
((mod.model.full$sigma2[1] - mod.model.task$sigma2[1]) / mod.model.full$sigma2[1]) %>% round(3)
###L3
((mod.model.full$sigma2[2] - mod.model.task$sigma2[2]) / mod.model.full$sigma2[2])%>% round(3)
###L2
((mod.model.full$sigma2[3] - mod.model.task$sigma2[3]) / mod.model.full$sigma2[3])%>% round(3)
###L1
((mod.model.full$sigma2[4] - mod.model.task$sigma2[4]) / mod.model.full$sigma2[4])%>% round(3) 

##test overall
mod.model.task_full <- rma.mv(
  yi = Hedge, 
  V = Vg, 
  data = metadata1,
  slab = Study,
  random = ~ 1 |language_type/language_background/Study/ES.id, 
  test = "t", 
  method = "REML",
  mods = ~ task)

variable_names <- rownames(mod.model.task_full$beta)


model_results <- coef_test(mod.model.task_full, vcov = "CR2")

variable_names <- model_results$Coef



for (variable in variable_names) {
  variable_cleaned <- gsub(" ", "_", variable)
  
  index <- which(model_results$Coef == variable)
  estimate <- model_results$beta[index]
  se <- model_results$SE[index]
  df <- model_results$df_Satt[index]
  p_val <- model_results$p_Satt[index]
  
  df <- as.numeric(df)
  p_val <- as.numeric(p_val)
  
  alpha <- 0.05
  t_critical <- qt(1 - alpha/2, df)
  ci_upper <- estimate + t_critical * se
  ci_lower <- estimate - t_critical * se
  
  cat(paste(variable_cleaned, round(estimate,3),"[",round(ci_lower, 3), ",", round(ci_upper, 3),"]", round(p_val, 4), "\n"))
}
