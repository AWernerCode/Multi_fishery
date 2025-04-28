
############################
# Figure 1
# Concept of six fishery strategies
############################

# Done in powerpoint - no code. See file 

############################
# Figure 2
# The impact of fishery scenarios (x-axis, colour code) on:
# (A) Species persistence; 
# (B) Food-web biomass change, excluding harvested species;
# (C) Sustained total biomass catch by all three fisheries; 
# (D) Sustained total revenue by all three fisheries; 
# (E) Sustained number of fisheries
############################

# Removing the top 0.05% and bottom 0.05% data

included_id <- results %>% 
  as_tibble() %>% 
  select(fw_id, scenario, rel_persistence, fw_rel_biom_change_not_harvested, 
         surviving_fisheries, fisheries_revenue_total, log_fisheries_catch_total) %>% 
  pivot_longer(cols = rel_persistence:log_fisheries_catch_total) %>% 
  group_by(name) %>% 
  mutate(minimum = quantile(value, .005),
         maximum = quantile(value, .995)) %>% 
  filter(value > minimum | value < maximum) %>%
  pull(fw_id) %>% 
  unique()

# (A) Species persistence

box_rel_persistence = results %>% 
  filter(fw_id %in% included_id) %>% 
  ggboxplot(
            x = "scenario",
            y = "rel_persistence",
            fill = "scenario",
            xlab = "Scenario",
            ylab = "Relative\nspecies persistence",
            legend.title = "Harvest Scenario",
            palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
            size = 0.25,
            outlier.size = 1.5,
            outlier.shape = 21,
            outlier.color = NA)+
  geom_hline(linetype = "dashed", yintercept=0.0,size=0.5)+
  font("ylab", size = 10,face = "bold")+
  font("xlab", size = 12,face = "bold")+
  rotate_x_text(45)+
  font("xy.text", size = 10, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")+
  stat_summary(fun = mean, geom="point", size = 0.25, color="black")+
  rremove("x.text")+
  rremove("x.ticks")

# (B) Food-web biomass change, excluding harvested species

box_biomass = results %>% 
  filter(fw_id %in% included_id) %>% 
  ggboxplot(
    x = "scenario",
    y = "fw_rel_biom_change_not_harvested",
    fill = "scenario",
    xlab = "Scenario",
    ylab = "Relative food web biomass\nchange (non-harvested)",
    legend.title = "Harvest Scenario",
    palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
    size = 0.25,
    outlier.size = 1.5,
    outlier.shape = 21,
    outlier.color = NA)+
  geom_hline(linetype = "dashed", yintercept=0.0,size=0.5)+
  font("ylab", size = 10,face = "bold")+
  font("xlab", size = 12,face = "bold")+
  rotate_x_text(45)+
  font("xy.text", size = 10, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")+
  stat_summary(fun = mean, geom="point", size = 0.25, color="black")+
  rremove("x.text")+
  rremove("x.ticks")

# (C) Sustained total biomass catch by all three fisheries; 

box_catch = results %>% 
  filter(fw_id %in% included_id) %>% 
  ggboxplot(
    x = "scenario",
    y = "log_fisheries_catch_total",
    fill = "scenario",
    xlab = "Scenario",
    ylab = "Total sustained\nbiomass catch log10 (g/s)",
    legend.title = "Harvest Scenario",
    palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
    size = 0.25,
    outlier.size = 1.5,
    outlier.shape = 21,
    outlier.color = NA)+
  geom_hline(linetype = "dashed", yintercept=0.0,size=0.5)+
  font("ylab", size = 10,face = "bold")+
  font("xlab", size = 12,face = "bold")+
  rotate_x_text(45)+
  font("xy.text", size = 10, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")+
  stat_summary(fun = mean, geom="point", size = 0.25, color="black")+
  rremove("x.text")+
  rremove("x.ticks")

# (D) Sustained total revenue by all three fisheries; 

box_revenue = results %>% 
  filter(fw_id %in% included_id) %>% 
  ggboxplot(
    x = "scenario",
    y = "fisheries_revenue_total",
    fill = "scenario",
    xlab = "Scenario",
    ylab = "Total sustained\nrevenue (\U20AC/s)",
    legend.title = "Harvest Scenario",
    palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
    size = 0.25,
    outlier.size = 1.5,
    outlier.shape = 21,
    outlier.color = NA)+
  geom_hline(linetype = "dashed", yintercept=0.0,size=0.5)+
  font("ylab", size = 10,face = "bold")+
  font("xlab", size = 12,face = "bold")+
  rotate_x_text(45)+
  font("xy.text", size = 12, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")+
  stat_summary(fun = mean, geom="point", size = 0.25, color="black")+
  rremove("x.text")+
  rremove("x.ticks")

# (E) Sustained number of fisheries

box_fisheries = results %>% 
  filter(fw_id %in% included_id) %>% 
  ggboxplot(
    x = "scenario",
    y = "surviving_fisheries",
    fill = "scenario",
    xlab = "Scenario",
    ylab = "Surviving fisheries\nper food web",
    legend.title = "Harvest Scenario",
    palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
    size = 0.25,
    outlier.size = 1.5,
    outlier.shape = 21,
    outlier.color = NA)+
  geom_hline(linetype = "dashed", yintercept=0.0,size=0.5)+
  font("ylab", size = 10,face = "bold")+
  font("xlab", size = 12,face = "bold")+
  rotate_x_text(45)+
  font("xy.text", size = 10, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")+
  stat_summary(fun = mean, geom="point", size = 0.25, color="black")+
  rremove("x.text")+
  rremove("x.ticks")

# Combining all plots into one figure

community = ggpubr::ggarrange(box_rel_persistence + rremove("xlab"),
                              box_biomass + rremove("xlab"),
                              box_revenue + rremove("xlab"),
                              box_catch + rremove("xlab"),
                              box_fisheries + rremove("xlab"),
                              labels = c("A","B","C","D","E"),
                              common.legend = TRUE, legend = "top",
                              ncol = 3, nrow = 2, align = "hv",
                              font.label = list(size = 12, color = "black", face = "bold"))


ggsave('Figure 2 The impact of fishery scenarios.png', community)


############################
# Figure 3
# Distribution of the biomass changes caused by the six fishery scenarios across the trophic levels of
# populations in the food webs
############################

minimum = quantile(fw_project_filter$TP_biomass_diff, .005)
maximum = quantile(fw_project_filter$TP_biomass_diff, .995)

minimum
maximum

ggboxplot(fw_project_filter,
          x = "TP_rounded",
          y = "TP_biomass_diff",
          fill = "scenario",
          xlab = "Rounded trophic level",
          ylab = "Relative biomass change",
          ylim = c(-0.3,0.015), # lowest 0.5% is below -0.2236693, highest 0.5% is above 0.08071655 
          legend.title = "Harvest Scenario",
          palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
          size = 0.25,
          outlier.shape = NA)+
  font("xlab", size = 12, face = "bold")+
  font("ylab", size = 12, face = "bold")+
  font("xy.text", size = 10, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")

ggsave("~/Figure 3 Relative biomass change vs rounded trophic.pdf", width = 20, height = 15, units = "cm")


############################
# Figure 4
# Number of sustained fisheries (colour code) depending on
# the standard deviation in harvested species trophic level (x-axis) 
# and the average harvested species trophic level (y-axis) per 
# scenario (A) and pooled for all scenarios (B)
############################

myTheme <- theme(legend.text = element_text(size = 18), 
                 legend.title = element_text(size = 18))

results$surviving_fisheries = as.factor(results$surviving_fisheries)

# Per scenario

p_per_scenario = ggscatter(results,
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "surviving_fisheries",
               palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"),
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "Sustained fisheries ",
               alpha = 0.5,
               facet.by = c("scenario"),
               panel.labs = list(
                 scenario = c("i) Random","ii) Productivity","iii) Prices","iv) Similar","v) Trophically-\nbalanced",
                              "vi) Distance")),
               panel.labs.font = list(face = "bold",color = "black", size = 16),
               panel.labs.font.x = list(face = "bold",color = "black", size = 16),
               short.panel.labs = FALSE)+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)+
  font("xlab", size = 18, face = "bold")+
  font("ylab", size = 18, face = "bold")+
  font("xy.text", size = 16, face = "bold")+
  font("legend.title", size = 18, face = "bold")+
  font("legend.text", size = 16, face = "bold")+
  theme(strip.background = element_blank())+
  myTheme+
  guides(colour = guide_legend(override.aes = list(alpha = 1, size = 5)))

p_all_scenarios = ggscatter(results,
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "surviving_fisheries",
               palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"),
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "Sustained fisheries ",
               alpha = 0.5)+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)+
  font("xlab", size = 18, face = "bold")+
  font("ylab", size = 18, face = "bold")+
  font("xy.text", size = 16, face = "bold")+
  font("legend.title", size = 18, face = "bold")+
  font("legend.text", size = 16, face = "bold")+
  theme(strip.background = element_blank())+
  myTheme+
  guides(colour = guide_legend(override.aes = list(alpha = 1, size = 5)))

community = ggpubr::ggarrange(p_per_scenario + rremove("xlab") + rremove("ylab"),
                              p_all_scenarios + rremove("xlab") + rremove("ylab"),
                              labels = c("A", "B"),
                              common.legend = TRUE, legend = "top",
                              ncol = 2, nrow = 1,
                              font.label = list(size = 16, color = "black", face = "bold"))
annotate_figure(community, 
                left = text_grob("Mean harvested trophic level",
                                 rot = 90, face = "bold", size = 20),
                bottom = text_grob("Standard deviation in harvested trophic level",
                                   face = "bold", size = 20))%>%
  ggexport(filename = "Figure 4 Number of sustained fisheries.png",
           width = 1000, height = 1000)

####
# creating pie plots
####

temp2 = unique(results[,c("scenario","surviving_fisheries","tally_surviving_fisheries","fraction_sustained_fisheries")])

temp2$surviving_fisheries = as.factor(temp2$surviving_fisheries)


scenario_similar = filter(temp2, scenario == "Similar")
scenario_balanced = filter(temp2, scenario == "Trophically-balanced")
scenario_distanced = filter(temp2, scenario == "Distanced")
scenario_productivity = filter(temp2, scenario == "Productivity")
scenario_prices = filter(temp2, scenario == "Prices")
scenario_random = filter(temp2, scenario == "Random")


labs_sim <- paste0(scenario_similar$fraction_sustained_fisheries)
labs_bal <- paste0(scenario_balanced$fraction_sustained_fisheries)
labs_dist <- paste0(scenario_distanced$fraction_sustained_fisheries)
labs_prod <- paste0(scenario_productivity$fraction_sustained_fisheries)
labs_price <- paste0(scenario_prices$fraction_sustained_fisheries)
labs_rand <- paste0(scenario_random$fraction_sustained_fisheries)


ggpie(scenario_similar,
      "fraction_sustained_fisheries",
      label = labs_sim,
      lab.pos = "in",
      lab.font = c(1, "bold", "white"),
      fill = "surviving_fisheries",
      color = "white",
      palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"))+
  rremove("legend")

ggsave("pie_similar.png", width = 30, height = 20, units = "cm")

ggpie(scenario_balanced,
      "fraction_sustained_fisheries",
      label = labs_bal,
      lab.pos = "in",
      lab.font = c(1, "bold", "white"),
      fill = "surviving_fisheries",
      color = "white",
      palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"))+
  rremove("legend")

ggsave("pie_balanced.png", width = 30, height = 20, units = "cm")

ggpie(scenario_distanced,
      "fraction_sustained_fisheries",
      label = labs_dist,
      lab.pos = "in",
      lab.font = c(1, "bold", "white"),
      fill = "surviving_fisheries",
      color = "white",
      palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"))+
  rremove("legend")

ggsave("pie_dist.png", width = 30, height = 20, units = "cm")

ggpie(scenario_productivity,
      "fraction_sustained_fisheries",
      label = labs_prod,
      lab.pos = "in",
      lab.font = c(1, "bold", "white"),
      fill = "surviving_fisheries",
      color = "white",
      palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"))+
  rremove("legend")

ggsave("pie_prod.png", width = 30, height = 20, units = "cm")

ggpie(scenario_prices,
      "fraction_sustained_fisheries",
      label = labs_price,
      lab.pos = "in",
      lab.font = c(1, "bold", "white"),
      fill = "surviving_fisheries",
      color = "white",
      palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"))+
  rremove("legend")

ggsave("pie_price.png", width = 30, height = 20, units = "cm")


ggpie(filter(temp2, scenario == "Random"),
      "fraction_sustained_fisheries",
      label = labs_rand,
      lab.pos = "in",
      lab.font = c(1, "bold", "white"),
      fill = "surviving_fisheries",
      color = "white",
      palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"))+
  rremove("legend")

ggsave("pie_rand.png", width = 30, height = 20, units = "cm")

####
# Then use powerpoint or similar to put the pie charts onto "Figure 4 Number of sustained fisheries.png"
####


############################
# Figure 5
# Different indicators plotted by the standard deviation 
# in harvested trophic level (x-axis) against the mean harvested trophic level (y-axis). 
# (A) Species persistence
# (B) Food-web biomass change
# (C) Sustained total revenue
# (D) Sustained total biomass catch
# (E) Overall effect indicator
############################

# (A) Species persistence

p_persistance = ggscatter(filter(results, rel_persistence <= quantile(rel_persistence, probs = .95) &
                        rel_persistence >= quantile(rel_persistence, probs = .05)),
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "rel_persistence",
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "Relative\nspecies\npersistence",
               alpha = 0.5)+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  geom_point(data = filter(results, rel_persistence > quantile(rel_persistence, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, rel_persistence < quantile(rel_persistence, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

# (B) Food-web biomass change

p_biomass = ggscatter(filter(results, fw_rel_biom_change_not_harvested <= quantile(fw_rel_biom_change_not_harvested, probs = .95) &
                        fw_rel_biom_change_not_harvested >= quantile(fw_rel_biom_change_not_harvested, probs = .05)),
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "fw_rel_biom_change_not_harvested",
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "       Food web\nrelative biomass\n         change\n(non-harvested)",
               alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, fw_rel_biom_change_not_harvested > quantile(fw_rel_biom_change_not_harvested, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, fw_rel_biom_change_not_harvested < quantile(fw_rel_biom_change_not_harvested, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)


# (C) Sustained total revenue

p_revenue = ggscatter(filter(results, fisheries_revenue_total <= quantile(fisheries_revenue_total, probs = .95) &
                        fisheries_revenue_total >= quantile(fisheries_revenue_total, probs = .05)),
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "fisheries_revenue_total",
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "Total\nsustained\nrevenue",
               alpha = 0.5,)+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  geom_point(data = filter(results, fisheries_revenue_total > quantile(fisheries_revenue_total, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, fisheries_revenue_total < quantile(fisheries_revenue_total, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

# (D) Sustained total biomass catch

p_catch = ggscatter(filter(results, fisheries_catch_total <= quantile(fisheries_catch_total, probs = .95) &
                        fisheries_catch_total >= quantile(fisheries_catch_total, probs = .05)),
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "fisheries_catch_total",
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "Total\ncatch",
               alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, fisheries_catch_total > quantile(fisheries_catch_total, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, fisheries_catch_total < quantile(fisheries_catch_total, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

indicators = 
  ggpubr::ggarrange(p_persistance + rremove("xlab") + rremove("ylab"),
                    p_biomass + rremove("xlab") + rremove("ylab"),
                    p_revenue + rremove("xlab") + rremove("ylab"),
                    p_catch + rremove("xlab") + rremove("ylab"),
                    labels = c("A", "B", "C", "D"),
                    common.legend = FALSE, legend = "top",
                    ncol = 2, nrow = 2, align = "hv")


# (E) Overall effect indicator

mean_scaled_indicator_plot = ggscatter(filter(results, mean_scaled_indicator <= quantile(mean_scaled_indicator, probs = .95) &
                                                mean_scaled_indicator >= quantile(mean_scaled_indicator, probs = .05)),
                                       x = "std_dev_harv_TP",
                                       y = "mean_TP_harvested",
                                       color = "mean_scaled_indicator",
                                       xlab = "Standard deviation in harvested trophic level",
                                       ylab = "Mean harvested trophic level",
                                       legend.title = "Overall effect indicator",
                                       alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, mean_scaled_indicator > quantile(mean_scaled_indicator, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, mean_scaled_indicator < quantile(mean_scaled_indicator, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

mean_scaled_indicator_plot_plot2 = 
  ggpubr::ggarrange(mean_scaled_indicator_plot +
                      rremove("xlab") + rremove("ylab"),
                    labels = c("E"))


annotate_figure(ggpubr::ggarrange(indicators,mean_scaled_indicator_plot_plot2),
                left = text_grob("Mean harvested trophic level",
                                 rot = 90, face = "bold", size = 16),
                bottom = text_grob("Standard deviation in harvested trophic level",
                                   face = "bold", size = 16))%>%
  ggexport(filename = "Figure 5 Indicators and overall effect.png",
           width = 800, height = 800)

##############################
# SI 1  
# Evenness of the distribution of fish biomass caught across
# the three fishery fleets depending on the fishery scenario
##############################


# load results for random
dataset <- read.csv("~/Werner_et_al_2025/CSV files/Biomass differences/Project 2 final random 3 fish.csv")
dataset = filter(dataset, biomass_pristine != 0.0)
dataset = filter(dataset, biomass_harvest != 0.0)
dataset <-  dataset %>% 
  mutate(diff_biomass = (biomass_pristine - biomass_harvest)/biomass_pristine) %>% 
  rowwise() %>% 
  mutate(evenness = diversity(c(catch1, catch2, catch3))/log(3))

fw_project_r = dataset %>% select(food_web_ID, biomass_pristine, 
                                  body_mass, biomass_harvest, trophic, diff_biomass, evenness) %>% 
  mutate(scenario = "Random")

# load results for balanced:
dataset <- read.csv("~/Werner_et_al_2025/CSV files/Biomass differences//Project 2 final balanced 3 fish.csv")
dataset = filter(dataset, biomass_pristine != 0.0)
dataset = filter(dataset, biomass_harvest != 0.0)
dataset <-  dataset %>% 
  mutate(diff_biomass = (biomass_pristine - biomass_harvest)/biomass_pristine) %>% 
  rowwise() %>% 
  mutate(evenness = diversity(c(catch1, catch2, catch3))/log(3))


fw_project_b = dataset %>% select(food_web_ID, biomass_pristine, 
                                  body_mass, biomass_harvest, trophic, diff_biomass, evenness) %>% 
  mutate(scenario = "Trophically-Balanced")

# load results for distance:
dataset <- read.csv("~/Werner_et_al_2025/CSV files/Biomass differences/Project 2 final distance 3 fish.csv")
dataset = filter(dataset, biomass_pristine != 0.0)
dataset = filter(dataset, biomass_harvest != 0.0)
dataset <-  dataset %>% 
  mutate(diff_biomass = (biomass_pristine - biomass_harvest)/biomass_pristine) %>% 
  rowwise() %>% 
  mutate(evenness = diversity(c(catch1, catch2, catch3))/log(3))


fw_project_d = dataset %>% select(food_web_ID, biomass_pristine, 
                                  body_mass, biomass_harvest, trophic, diff_biomass, evenness) %>% 
  mutate(scenario = "Distance")

# load results for prices:
dataset <- read.csv("~/Werner_et_al_2025/CSV files/Biomass differences/Project 2 final prices 3 fish.csv")
dataset = filter(dataset, biomass_pristine != 0.0)
dataset = filter(dataset, biomass_harvest != 0.0)
dataset <-  dataset %>% 
  mutate(diff_biomass = (biomass_pristine - biomass_harvest)/biomass_pristine) %>% 
  rowwise() %>% 
  mutate(evenness = diversity(c(catch1, catch2, catch3))/log(3))


fw_project_p = dataset %>% select(food_web_ID, biomass_pristine, 
                                  body_mass, biomass_harvest, trophic, diff_biomass, evenness) %>% 
  mutate(scenario = "Prices")

# load results for productivity:
dataset <- read.csv("~/Werner_et_al_2025/CSV files/Biomass differences/Project 2 final productivity 3 fish.csv")
dataset = filter(dataset, biomass_pristine != 0.0)
dataset = filter(dataset, biomass_harvest != 0.0)
dataset <-  dataset %>% 
  mutate(diff_biomass = (biomass_pristine - biomass_harvest)/biomass_pristine) %>% 
  rowwise() %>% 
  mutate(evenness = diversity(c(catch1, catch2, catch3))/log(3))


fw_project_prod = dataset %>% select(food_web_ID, biomass_pristine, 
                                     body_mass, biomass_harvest, trophic, diff_biomass, evenness) %>% 
  mutate(scenario = "Productivity")

# load results for similar:
dataset <- read.csv("~/Werner_et_al_2025/CSV files/Biomass differences/Project 2 final similar 3 fish.csv")
dataset = filter(dataset, biomass_pristine != 0.0)
dataset = filter(dataset, biomass_harvest != 0.0)
dataset <-  dataset %>% 
  mutate(diff_biomass = (biomass_pristine - biomass_harvest)/biomass_pristine) %>% 
  rowwise() %>% 
  mutate(evenness = diversity(c(catch1, catch2, catch3))/log(3))

fw_project_s = dataset %>% select(food_web_ID, biomass_pristine, 
                                  body_mass, biomass_harvest, trophic, diff_biomass, evenness) %>% 
  mutate(scenario = "Similar") 

rm(dataset)
gc()

fw_project = rbind.data.frame(fw_project_b, fw_project_d, fw_project_p, 
                              fw_project_prod, fw_project_r, fw_project_s)


# table for eveness depending on scenarios (and per food web)
eveness_table <- fw_project %>% group_by(food_web_ID, scenario) %>% 
  dplyr::summarise(Evenness = mean(evenness))

ggboxplot(eveness_table,
          x = "scenario",
          y = "Evenness",
          fill = "scenario",
          xlab = "Scenario",
          ylab = "Evenness",
          legend.title = "Harvest Scenario",
          palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#8C0172","grey"), 6),
          size = 0.25)+
  font("xlab", size = 12, face = "bold")+
  font("ylab", size = 12, face = "bold")+
  font("xy.text", size = 10, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 10, face = "bold")+
  rotate_x_text(45)

ggsave("SI 1 Evenness of the distribution of fish biomass.pdf", width = 20, height = 15, units = "cm")


##############################
# SI 2  
# Coefficient of variation per scenario
##############################

# run "Werner_et_al_2025/Code/extraction/SI/CV_extract.jl"
co_variation <- fread("~/Werner_et_al_2025/SI Materials/CVs.csv")

co_variation$scenario <- factor(co_variation$scenario, levels = c("random","productivity","prices","similar","balanced","distance"))
co_variation = co_variation%>%
  mutate(scenario = recode(scenario, "random" = "Random", "productivity" = "Productivity", "prices" = "Prices",
                           "similar" = "Similar", "balanced" = "Trophically-Balanced", "distance" = "Distanced"))

co_variation = co_variation %>% 
  rename(
    std_dev_harv_TP = Harv_TL_std,
    mean_TP_harvested = Harv_TL_mean,
  )

ggscatter(co_variation,
          x = "scenario",
          y = "CV_all_A",
          color = "scenario",
          xlab = "Scenario",
          ylab = "Coefficient of variation with\n only animals",
          legend.title = "Scenario",
          alpha = 0.05,
          # trim = FALSE,
          palette = get_palette(c("#B2F2FD","#61DCA9","#8EB63B", "#9B7424","#944046","#8C0172"), 6),
          position = position_jitterdodge(jitter.width = 0.5))+
  
  geom_hline(linetype = "dashed", yintercept=0.0,size=0.5)+
  font("ylab", size = 14,face = "bold")+
  font("xlab", size = 14,face = "bold")+
  rotate_x_text(45)+
  font("xy.text", size = 12, face = "bold")+
  font("legend.title", size = 14, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  stat_summary(fun = "median", geom = "crossbar", 
               width = 0.5, colour = "black") +
  stat_summary(fun = mean, geom="point", size=2, color="black")+
  guides(fill=guide_legend(nrow=2, byrow=TRUE))+
  guides(colour = guide_legend(override.aes = list(alpha = 1, size = 5)))
ggsave("SI 2 Coefficient of variation per scenario.png", width = 20, height = 20, units = "cm")


##############################
# SI 3  
# Coefficient of variation for animal species
##############################

# Same file as for SI 2

co_variation <- fread("~/Werner_et_al_2025/SI Materials/CVs.csv")

co_variation$scenario <- factor(co_variation$scenario, levels = c("random","productivity","prices","similar","balanced","distance"))
co_variation = co_variation%>%
  mutate(scenario = recode(scenario, "random" = "Random", "productivity" = "Productivity", "prices" = "Prices",
                           "similar" = "Similar", "balanced" = "Trophically-Balanced", "distance" = "Distanced"))

co_variation = co_variation %>% 
  rename(
    std_dev_harv_TP = Harv_TL_std,
    mean_TP_harvested = Harv_TL_mean,
  )

ggscatter(filter(co_variation, CV_all_A <= quantile(CV_all_A, probs = .95) &
                   CV_all_A >= quantile(CV_all_A, probs = .05)),
          x = "std_dev_harv_TP",
          y = "mean_TP_harvested",
          color = "CV_all_A",
          xlab = "Standard deviation in harvested trophic level",
          ylab = "Mean harvested trophic level",
          legend.title = "Coefficient of variation of animal species",
          alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  font("xlab", size = 14, face = "bold")+
  font("ylab", size = 14, face = "bold")+
  geom_point(data = filter(co_variation, CV_all_A > quantile(CV_all_A, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(co_variation, CV_all_A < quantile(CV_all_A, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

ggsave("SI 3 Coefficient of variation for animal species.png", width = 20, height = 20, units = "cm")

##############################
# SI 4 
# Share of biomass caught compared to combined harvested species biomass
##############################


results$harvested_biom_total = results$harvested_biom1 + results$harvested_biom2 + results$harvested_biom3

results$share_catch_total_biomass = results$fisheries_catch_total/results$total_fw_biomass_harvest
results$share_catch_harvest_biomass = results$fisheries_catch_total/results$harvested_biom_total

results$share_catch_harvest_biomass[is.na(results$share_catch_harvest_biomass)] = 0.0


ggscatter(filter(results, share_catch_harvest_biomass <= quantile(share_catch_harvest_biomass, probs = .95) &
                   share_catch_harvest_biomass >= quantile(share_catch_harvest_biomass, probs = .05)),
          x = "std_dev_harv_TP",
          y = "mean_TP_harvested",
          color = "share_catch_harvest_biomass",
          xlab = "Standard deviation in harvested trophic level",
          ylab = "Mean harvested trophic level",
          legend.title = "Share of biomass catch compared\nto the biomass of harvested species",
          alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  font("axis.title", size = 16, face = "bold")+
  geom_point(data = filter(results, share_catch_harvest_biomass > quantile(share_catch_harvest_biomass, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, share_catch_harvest_biomass < quantile(share_catch_harvest_biomass, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

ggsave("SI 4 Share of biomass caught and combined harvested species biomass.png", width = 20, height = 20, units = "cm")


##############################
# SI 5 
# Share of biomass caught compared to food web total biomass
##############################

ggscatter(filter(results, share_catch_total_biomass <= quantile(share_catch_total_biomass, probs = .95) &
                   share_catch_total_biomass >= quantile(share_catch_total_biomass, probs = .05)),
          x = "std_dev_harv_TP",
          y = "mean_TP_harvested",
          color = "share_catch_total_biomass",
          xlab = "Standard deviation in harvested trophic level",
          ylab = "Mean harvested trophic level",
          legend.title = "Share of biomass catch compared\nto the total food web biomass",
          alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  font("axis.title", size = 16, face = "bold")+
  geom_point(data = filter(results, share_catch_total_biomass > quantile(share_catch_total_biomass, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, share_catch_total_biomass < quantile(share_catch_total_biomass, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

ggsave("SI 5 Share of biomass caught and food web total biomass.png", width = 20, height = 20, units = "cm")


##############################
# SI 6
# Comparing results where trophic levels of invertebrates and vertebrates overlap
##############################

library(reshape)

results_temp = results
results_temp$surviving_fisheries = as.factor(results_temp$surviving_fisheries)


results_melted6 = reshape2::melt(results_temp, id = c("fw_id","scenario","persistence"),
                                 measure = c("harvested_TP1", "harvested_TP2", "harvested_TP3"))

results_melted6 = results_melted6 %>%
  dplyr::rename(
    harv_sp = variable,
    harvested_TP = value
  )

results_melted6$harvested_species = NA
results_melted6$harvested_species[results_melted6$harv_sp == "harvested_TP1"] = 1
results_melted6$harvested_species[results_melted6$harv_sp == "harvested_TP2"] = 2
results_melted6$harvested_species[results_melted6$harv_sp == "harvested_TP3"] = 3

results_melted6 = results_melted6[,-4]

###
results_melted9 = reshape2::melt(results, id = c("fw_id","scenario","persistence"),
                                 measure = c("harvested_metabolic1","harvested_metabolic2","harvested_metabolic3"))

results_melted9 = results_melted9 %>%
  dplyr::rename(
    harv_sp = variable,
    harvested_metabolic = value
  )

results_melted9$harvested_species = NA
results_melted9$harvested_species[results_melted9$harv_sp == "harvested_metabolic1"] = 1
results_melted9$harvested_species[results_melted9$harv_sp == "harvested_metabolic2"] = 2
results_melted9$harvested_species[results_melted9$harv_sp == "harvested_metabolic3"] = 3

results_melted9 = results_melted9[,-4]

results_melted = results_melted6 %>%
  left_join(
    results_melted9 %>%
      group_by(fw_id,scenario,persistence,harvested_species) %>%
      ungroup(),
    by = c("fw_id","scenario","persistence","harvested_species")
  )
######

# inverts is short for invertebrates
# verts is short for vertebrates

inverts = filter(results_melted, harvested_metabolic == "invertebrate")
verts = filter(results_melted, harvested_metabolic == "vertebrate")

min(verts$harvested_TP)
max(inverts$harvested_TP)

# sp is short for species
# meta is short for metabolism

results$meta_type = NA
results$meta_type[results$harvested_metabolic1 == "vertebrate" &
                    results$harvested_metabolic2 == "invertebrate" &
                    results$harvested_metabolic3 == "invertebrate"] = "Only sp1 is vert"
results$meta_type[results$harvested_metabolic1 == "invertebrate" &
                    results$harvested_metabolic2 == "vertebrate" &
                    results$harvested_metabolic3 == "invertebrate"] = "Only sp2 is vert"
results$meta_type[results$harvested_metabolic1 == "invertebrate" &
                    results$harvested_metabolic2 == "invertebrate" &
                    results$harvested_metabolic3 == "vertebrate"] = "Only sp3 is vert"
results$meta_type[results$harvested_metabolic1 == "vertebrate" &
                    results$harvested_metabolic2 == "vertebrate" &
                    results$harvested_metabolic3 == "invertebrate"] = "Only sp1&2 are vert"
results$meta_type[results$harvested_metabolic1 == "vertebrate" &
                    results$harvested_metabolic2 == "invertebrate" &
                    results$harvested_metabolic3 == "vertebrate"] = "Only sp1&3 are vert"
results$meta_type[results$harvested_metabolic1 == "invertebrate" &
                    results$harvested_metabolic2 == "vertebrate" &
                    results$harvested_metabolic3 == "vertebrate"] = "Only sp2&3 are vert"
results$meta_type[results$harvested_metabolic1 == "invertebrate" &
                    results$harvested_metabolic2 == "invertebrate" &
                    results$harvested_metabolic3 == "invertebrate"] = "All are invert"
results$meta_type[results$harvested_metabolic1 == "vertebrate" &
                    results$harvested_metabolic2 == "vertebrate" &
                    results$harvested_metabolic3 == "vertebrate"] = "All are vert"

shared_invert_vert = filter(results, (harvested_TP2 <= max(inverts$harvested_TP)) &
                              (harvested_TP3 >= min(verts$harvested_TP)))

# (A) Relative species persistence

p_persistance = ggscatter(filter(shared_invert_vert, rel_persistence <= quantile(rel_persistence, probs = .95)&
                                   rel_persistence >= quantile(rel_persistence, probs = .05)),
                          x = "std_dev_harv_TP",
                          y = "mean_TP_harvested",
                          color = "rel_persistence",
                          xlab = "Standard deviation in harvested trophic level",
                          ylab = "Mean harvested trophic level",
                          legend.title = "Relative\nspecies\npersistence")+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))

# (B) Relative food web relative biomass change

p_biomass = ggscatter(filter(shared_invert_vert, fw_rel_biom_change_not_harvested <= quantile(fw_rel_biom_change_not_harvested, probs = .95)&
                        fw_rel_biom_change_not_harvested >= quantile(fw_rel_biom_change_not_harvested, probs = .05)),
               x = "std_dev_harv_TP",
               y = "mean_TP_harvested",
               color = "fw_rel_biom_change_not_harvested",
               xlab = "Standard deviation in harvested trophic level",
               ylab = "Mean harvested trophic level",
               legend.title = "       Food web\nrelative biomass\n         change\n(non-harvested)")+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  geom_point(data = filter(shared_invert_vert, fw_rel_biom_change_not_harvested > quantile(fw_rel_biom_change_not_harvested, probs = .95)&
                             fw_rel_biom_change_not_harvested >= quantile(fw_rel_biom_change_not_harvested, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             color = "#7E1900")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

# (C) Total sustained revenue

p_revenue = ggscatter(filter(shared_invert_vert, fisheries_revenue_total <= quantile(fisheries_revenue_total, probs = .95)&
                               fisheries_revenue_total >= quantile(fisheries_revenue_total, probs = .05)),
                      x = "std_dev_harv_TP",
                      y = "mean_TP_harvested",
                      color = "fisheries_revenue_total",
                      xlab = "Standard deviation in harvested trophic level",
                      ylab = "Mean harvested trophic level",
                      legend.title = "Total\nsustained\nrevenue")+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))

# (D) Total fish biomass caught

p_catch = ggscatter(filter(shared_invert_vert, fisheries_catch_total <= quantile(fisheries_catch_total, probs = .95)&
                             fisheries_catch_total >= quantile(fisheries_catch_total, probs = .05)),
                    x = "std_dev_harv_TP",
                    y = "mean_TP_harvested",
                    color = "fisheries_catch_total",
                    xlab = "Standard deviation in harvested trophic level",
                    ylab = "Mean harvested trophic level",
                    legend.title = "Total\ncatch")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(shared_invert_vert, fisheries_catch_total > quantile(fisheries_catch_total, probs = .95)&
                             fisheries_catch_total >= quantile(fisheries_catch_total, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             color = "#7E1900")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

# E) Sustained fisheries

fishery_plot = ggscatter(shared_invert_vert,
                         x = "std_dev_harv_TP",
                         y = "mean_TP_harvested",
                         color = "surviving_fisheries",
                         palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"),
                         xlab = "Standard deviation in harvested trophic level",
                         ylab = "Mean harvested trophic level",
                         legend.title = "Sustained fisheries ")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)+
  font("xlab", size = 14, face = "bold")+
  font("ylab", size = 14, face = "bold")+
  font("xy.text", size = 12, face = "bold")+
  font("legend.title", size = 14, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  guides(col = guide_legend(nrow = 2))+
  theme(strip.background = element_blank())

# F) Metabolic grouping

meta_plot = ggscatter(shared_invert_vert,
                      x = "std_dev_harv_TP",
                      y = "mean_TP_harvested",
                      color = "meta_type",
                      xlab = "Standard deviation in harvested trophic level",
                      ylab = "Mean harvested trophic level",
                      legend.title = "Metabolic grouping")+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  guides(col = guide_legend(nrow = 2))+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

indicators = 
  ggpubr::ggarrange(p_persistance + rremove("xlab") + rremove("ylab"),
                    p_biomass + rremove("xlab") + rremove("ylab"),
                    p_revenue + rremove("xlab") + rremove("ylab"),
                    p_catch + rremove("xlab") + rremove("ylab"),
                    fishery_plot + rremove("xlab") + rremove("ylab"),
                    meta_plot + rremove("xlab") + rremove("ylab"),
                    labels = c("A", "B", "C", "D","E", "F"),
                    common.legend = FALSE, legend = "top",
                    ncol = 2, nrow = 3, align = "hv")

annotate_figure(ggpubr::ggarrange(indicators),
                left = text_grob("Mean harvested trophic level",
                                 rot = 90, face = "bold", size = 16),
                bottom = text_grob("Standard deviation in harvested trophic level",
                                   face = "bold", size = 16))%>%
  ggexport(filename = "SI 6 Tropic level with metabolic overlap.png",
           width = 800, height = 800)


##############################
# SI 7
# Sensitivity to the number of fisheries
##############################

# You must load and run these files:

# "~\Werner_et_al_2025\SI Materials\Paper 2 data input 2fishery.R"
# "~\Werner_et_al_2025\SI Materials\Paper 2 data input 4fishery.R"
# "~\Werner_et_al_2025\SI Materials\Paper 2 data input 5fishery.R"

# Replace ~ with the file path of where the files are stored

# You should have "results2", "results4", and "results5" now, in addition to "results"

####
# 2 fisheries
####

mean_scaled_indicator_plot_2fisheries = ggscatter(filter(results2, mean_scaled_indicator <= quantile(mean_scaled_indicator, probs = .95)),
                                        x = "std_dev_harv_TP",
                                        y = "mean_TP_harvested",
                                        color = "mean_scaled_indicator",
                                        xlab = "Standard deviation in harvested trophic level",
                                        ylab = "Mean harvested trophic level",
                                        legend.title = "Mean scaled indicator",
                                        alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results2, mean_scaled_indicator > quantile(mean_scaled_indicator, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)+
  scale_x_continuous(
    breaks = get_breaks(by = 0.5, from = 0.0),
    limits =  c(0, 3))


####
# 3 fisheries
####

mean_scaled_indicator_plot_3fisheries = ggscatter(filter(results, mean_scaled_indicator <= quantile(mean_scaled_indicator, probs = .95)),
                                        x = "std_dev_harv_TP",
                                        y = "mean_TP_harvested",
                                        color = "mean_scaled_indicator",
                                        xlab = "Standard deviation in harvested trophic level",
                                        ylab = "Mean harvested trophic level",
                                        legend.title = "Mean scaled indicator",
                                        alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, mean_scaled_indicator > quantile(mean_scaled_indicator, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)


####
# 4 fisheries
####

mean_scaled_indicator_plot_4fisheries = ggscatter(filter(results4, mean_scaled_indicator <= quantile(mean_scaled_indicator, probs = .95)),
                                        x = "std_dev_harv_TP",
                                        y = "mean_TP_harvested",
                                        color = "mean_scaled_indicator",
                                        xlab = "Standard deviation in harvested trophic level",
                                        ylab = "Mean harvested trophic level",
                                        legend.title = "Mean scaled indicator",
                                        alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results4, mean_scaled_indicator > quantile(mean_scaled_indicator, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

####
# 5 fisheries
####

mean_scaled_indicator_plot_5fisheries = ggscatter(filter(results5, mean_scaled_indicator <= quantile(mean_scaled_indicator, probs = .95)),
                                        x = "std_dev_harv_TP",
                                        y = "mean_TP_harvested",
                                        color = "mean_scaled_indicator",
                                        xlab = "Standard deviation in harvested trophic level",
                                        ylab = "Mean harvested trophic level",
                                        legend.title = "Mean scaled indicator",
                                        alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results5, mean_scaled_indicator > quantile(mean_scaled_indicator, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

mean_scaled_indicator_plot = 
  ggpubr::ggarrange(mean_scaled_indicator_plot_2fisheries + rremove("xlab") + rremove("ylab"),
                    mean_scaled_indicator_plot_3fisheries + rremove("xlab") + rremove("ylab"),
                    mean_scaled_indicator_plot_4fisheries + rremove("xlab") + rremove("ylab"),
                    mean_scaled_indicator_plot_5fisheries + rremove("xlab") + rremove("ylab"),
                    labels = c("A", "B", "C", "D"),
                    common.legend = T, legend = "top",
                    ncol = 2, nrow = 2, align = "hv")

annotate_figure(mean_scaled_indicator_plot,
                left = text_grob("Mean harvested trophic level",
                                 rot = 90, face = "bold", size = 15),
                bottom = text_grob("Standard deviation in harvested trophic level",
                                   face = "bold", size = 15))%>%
  ggexport(filename = "SI 7 Comparing number of fisheries.png",
           width = 800, height = 800)

##############################
# SI 8
# Sensitivity to price assumption
##############################

# Change line 278 in file "Master Project 2 HPC code.jl"

# from weighted_fish_price::Vector{Float64} = γ_fish*(bm[Int.(harvested_species)]/(mean(bm[num_nutrient+num_plant+1:index_food_web])))
# to weighted_fish_price::Vector{Float64} = γ_fish
# 
# Follow the instructions in read.me to repeat the experiment

# Create the plot with

p_persistance = ggscatter(filter(results, rel_persistence <= quantile(rel_persistence, probs = .95) &
                                   rel_persistence >= quantile(rel_persistence, probs = .05)),
                          x = "std_dev_harv_TP",
                          y = "mean_TP_harvested",
                          color = "rel_persistence",
                          xlab = "Standard deviation in harvested trophic level",
                          ylab = "Mean harvested trophic level",
                          legend.title = "Relative\nspecies\npersistence",
                          alpha = 0.5)+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  geom_point(data = filter(results, rel_persistence > quantile(rel_persistence, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, rel_persistence < quantile(rel_persistence, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

# (B) Food-web biomass change

p_biomass = ggscatter(filter(results, fw_rel_biom_change_not_harvested <= quantile(fw_rel_biom_change_not_harvested, probs = .95) &
                               fw_rel_biom_change_not_harvested >= quantile(fw_rel_biom_change_not_harvested, probs = .05)),
                      x = "std_dev_harv_TP",
                      y = "mean_TP_harvested",
                      color = "fw_rel_biom_change_not_harvested",
                      xlab = "Standard deviation in harvested trophic level",
                      ylab = "Mean harvested trophic level",
                      legend.title = "       Food web\nrelative biomass\n         change\n(non-harvested)",
                      alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, fw_rel_biom_change_not_harvested > quantile(fw_rel_biom_change_not_harvested, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, fw_rel_biom_change_not_harvested < quantile(fw_rel_biom_change_not_harvested, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)


# (C) Sustained total revenue

p_revenue = ggscatter(filter(results, fisheries_revenue_total <= quantile(fisheries_revenue_total, probs = .95) &
                               fisheries_revenue_total >= quantile(fisheries_revenue_total, probs = .05)),
                      x = "std_dev_harv_TP",
                      y = "mean_TP_harvested",
                      color = "fisheries_revenue_total",
                      xlab = "Standard deviation in harvested trophic level",
                      ylab = "Mean harvested trophic level",
                      legend.title = "Total\nsustained\nrevenue",
                      alpha = 0.5,)+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  geom_point(data = filter(results, fisheries_revenue_total > quantile(fisheries_revenue_total, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, fisheries_revenue_total < quantile(fisheries_revenue_total, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

# (D) Sustained total biomass catch

p_catch = ggscatter(filter(results, fisheries_catch_total <= quantile(fisheries_catch_total, probs = .95) &
                             fisheries_catch_total >= quantile(fisheries_catch_total, probs = .05)),
                    x = "std_dev_harv_TP",
                    y = "mean_TP_harvested",
                    color = "fisheries_catch_total",
                    xlab = "Standard deviation in harvested trophic level",
                    ylab = "Mean harvested trophic level",
                    legend.title = "Total\ncatch",
                    alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, fisheries_catch_total > quantile(fisheries_catch_total, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, fisheries_catch_total < quantile(fisheries_catch_total, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

indicators = 
  ggpubr::ggarrange(p_persistance + rremove("xlab") + rremove("ylab"),
                    p_biomass + rremove("xlab") + rremove("ylab"),
                    p_revenue + rremove("xlab") + rremove("ylab"),
                    p_catch + rremove("xlab") + rremove("ylab"),
                    labels = c("A", "B", "C", "D"),
                    common.legend = FALSE, legend = "top",
                    ncol = 2, nrow = 2, align = "hv")

# (E) Sustained fisheries

p_fisheries = ggscatter(results,
                        x = "std_dev_harv_TP",
                        y = "mean_TP_harvested",
                        color = "surviving_fisheries",
                        palette = c("#1A3399", "#3F85BB", "#8CDED9", "#E5E598", "#B48A2C", "#7E1900"),
                        xlab = "Standard deviation in harvested trophic level",
                        ylab = "Mean harvested trophic level",
                        legend.title = "Sustained fisheries ",
                        alpha = 0.5)+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)+
  font("xlab", size = 18, face = "bold")+
  font("ylab", size = 18, face = "bold")+
  font("xy.text", size = 16, face = "bold")+
  font("legend.title", size = 18, face = "bold")+
  font("legend.text", size = 16, face = "bold")+
  theme(strip.background = element_blank())+
  myTheme+
  guides(colour = guide_legend(override.aes = list(alpha = 1, size = 5)))


# (F) Overall effect indicator

mean_scaled_indicator_plot = ggscatter(filter(results, mean_scaled_indicator <= quantile(mean_scaled_indicator, probs = .95) &
                                                mean_scaled_indicator >= quantile(mean_scaled_indicator, probs = .05)),
                                       x = "std_dev_harv_TP",
                                       y = "mean_TP_harvested",
                                       color = "mean_scaled_indicator",
                                       xlab = "Standard deviation in harvested trophic level",
                                       ylab = "Mean harvested trophic level",
                                       legend.title = "Overall effect indicator",
                                       alpha = 0.5)+
  gradient_color(c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"))+
  theme(legend.text = element_text(angle = 30))+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  geom_point(data = filter(results, mean_scaled_indicator > quantile(mean_scaled_indicator, probs = .95)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#7E1900")+
  geom_point(data = filter(results, mean_scaled_indicator < quantile(mean_scaled_indicator, probs = .05)), 
             aes(x=std_dev_harv_TP,y=mean_TP_harvested), 
             size=2,
             alpha = 0.5,
             color = "#1A3399")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)

indicators = 
  ggpubr::ggarrange(p_persistance + rremove("xlab") + rremove("ylab"),
                    p_biomass + rremove("xlab") + rremove("ylab"),
                    p_revenue + rremove("xlab") + rremove("ylab"),
                    p_catch + rremove("xlab") + rremove("ylab"),
                    p_fisheries + rremove("xlab") + rremove("ylab"),
                    mean_scaled_indicator_plot + rremove("xlab") + rremove("ylab"),
                    
                    labels = c("A", "B", "C", "D", "E", "F"),
                    common.legend = FALSE, legend = "top",
                    ncol = 2, nrow = 2, align = "hv")


annotate_figure(ggpubr::ggarrange(indicators),
                left = text_grob("Mean harvested trophic level",
                                 rot = 90, face = "bold", size = 16),
                bottom = text_grob("Standard deviation in harvested trophic level",
                                   face = "bold", size = 16))%>%
  ggexport(filename = "SI 8 Price Sensitivity.png",
           width = 800, height = 800)

##############################
# SI 9
# Species persistence expressed as species richness
##############################


results = read.csv('~/CSV files/Biomass differences/Project 2 3 fish.csv')

dataset <- results %>% select(fw_id,
                              harvested_TP1, harvested_TP2, harvested_TP3, 
                              ext_pristine, num_species_after_harvest, ext_pristine) %>% 
  unique()

dataset = dataset %>% rowwise() %>% 
  mutate(mean_TL = mean(c(harvested_TP1, harvested_TP2, harvested_TP3)),
         sd_TL = sd(c(harvested_TP1, harvested_TP2, harvested_TP3)))
dataset$init_nbS = 130
dataset$rel_persistence = dataset$num_species_after_harvest / 130

myTheme <- theme_classic() + theme(legend.text = element_text(size = 12), 
                                   legend.title = element_text(size = 14))

filtered = subset(dataset, rel_persistence <= quantile(rel_persistence, probs = .95) &
                    rel_persistence >= quantile(rel_persistence, probs = .05))

filtered$rel_persistence = filtered$rel_persistence -1
p4 = ggplot(filtered,          
            aes(x = sd_TL,
                y = mean_TL,
                color = rel_persistence))+
  xlab("Standard deviation in harvested trophic level")+
  ylab("Mean harvested trophic level")+
  labs(color = "Relative\nspecies\npersistence")+
  
  geom_point(alpha = 0.5)+
  font("xy.text", size = 14, face = "bold")+
  font("legend.title", size = 12, face = "bold")+
  font("legend.text", size = 12, face = "bold")+
  scale_color_gradientn(colors = c("#1A3399","#2F5FAC","#428FC0","#60C3D4" ,"#AFE8D5",
                                   "#E3EBB1","#D9D26A", "#BA9532", "#9E5B19","#7E1900"),
                        limits = c(-0.3, 0))+
  myTheme
ggsave('Persistence_initial_richness.pdf')

##############################
# SI 10 
# Feeding motifs
##############################

# This is an image, there is no code. See "feeding motifs.ppt"

##############################
# SI 11
# Biomass per rounded trophic level
##############################

# As this uses information prior to harvesting, it doesn't matter which scenario file is used

fw_random <- fread("~/Werner_et_al_2025/CSV files/Biomass differences/Project 2 final random 3 fish.csv")

fw_project_2 = fw_random

fw_project_2 = filter(fw_project_2, biomass_pristine != 0.0)

fw_project_2$log_BM = log10(fw_project_2$body_mass)
fw_project_2$log_biomass_pristine = log10(fw_project_2$biomass_pristine)
fw_project_2$log_biomass_harvest = log10(fw_project_2$biomass_harvest)

fw_project_2$TP_rounded = round(fw_project_2$trophic / 0.5) * 0.5

fw_project_2 = fw_project_2 %>%
  left_join(
    fw_project_2 %>%
      group_by(food_web_ID, TP_rounded) %>%
      dplyr::summarize(TP_biomass_initial = sum(biomass_pristine),
      )%>%
      ungroup(),
    by = c("food_web_ID", "TP_rounded")
  )
fw_project_2$log_TP_biomass_initial = log10(fw_project_2$TP_biomass_initial)

ggboxplot(fw_project_2,
          x = "TP_rounded",
          y = "log_TP_biomass_initial",
          fill = "white",
          xlab = "Rounded trophic position",
          ylab = "Summed biomass at the beginning\nof the harvest simulation (log10)")+
  font("xlab", size = 14, face = "bold")+
  font("ylab", size = 14, face = "bold")+
  font("xy.text", size = 14, face = "bold")

ggsave("SI 11 Biomass per trophic level.png", width = 20, height = 20, units = "cm")

##############################
# SI 12
# Influx per rounded trophic level
##############################

# run interaction strength.jl

influx_data <- fread("~Werner_et_al_2025/extraction/SI Materials/Project 2 3 fish influx.csv")

colnames(influx_data) <- c('influx','trophic','fw_id')

influx_data = influx_data[-1,]

influx_data$influx = as.numeric(influx_data$influx)

influx_data = na.omit(influx_data)

influx_data$trophic = as.numeric(influx_data$trophic)

influx_data$TP_rounded = round(influx_data$trophic / 0.5) * 0.5

influx_data = influx_data %>%
  left_join(
    influx_data %>%
      group_by(fw_id, TP_rounded) %>%
      dplyr::summarize(sum_rounded_TP_influx = sum(influx),
      )%>%
      ungroup(),
    by = c("fw_id","TP_rounded")
  )

influx_data$log_sum_rounded_TP_influx = log10(influx_data$sum_rounded_TP_influx)

ggboxplot(influx_data,
          x = "TP_rounded",
          y = "log_sum_rounded_TP_influx",
          fill = "white",
          xlab = "Rounded trophic position",
          ylab = "Summed species influx at the beginning\nof the harvest simulation (log10)")+
  font("xlab", size = 14, face = "bold")+
  font("ylab", size = 14, face = "bold")+
  font("xy.text", size = 14, face = "bold")
ggsave("SI 12 Influx per trophic level.png", width = 20, height = 20, units = "cm")

##############################
# SI 13
# Table - No code
##############################


##############################
# SI 14
# Initial clearance value
##############################

######################################################################### <- missing


##############################
# SI 15
# Weighted fish price
##############################

results$log_harvested_BM1
# this plot was created based on data from Werner et al 2023 that used a single fishery
# You can approximate it by adding a new line on 94
# mean_log_BM = mean(log10(only_alive_at_beginning_of_harvest$body_mass))
# and mean_log_bm at the end of the list on lines 209, 234, 264
# run the script to create the results dataset

results$weighted_fish_price =  
  0.00129*(results$log_harvested_BM1/results$log_harvested_BM)

ggscatter(results,
          x = "log_BM",
          y = "weighted_fish_price",
          xlab = "Body mass (log10)",
          ylab = "Weighted fish price (\U20AC/s)")+
  font("xlab", size = 14, face = "bold")+
  font("ylab", size = 14, face = "bold")+
  font("xy.text", size = 14, face = "bold")

ggsave("SI 15 Weighted fish price.png", width = 20, height = 20, units = "cm")

##############################
# SI 16
# Bottom- or top-focused fishing
##############################

species_2_plot = ggscatter(results, 
                           x = "std_dev_harv_TP",
                           y = "mean_TP_harvested",
                           color = "sp2_test",
                           xlab = "Standard deviation in harvested trophic level",
                           ylab = "Mean harvested trophic level",
                           legend.title = "Fishing focus",
                           alpha = 0.5)+
  scale_color_manual(labels = c("Bottom", "Top"),
                     values = c("#E69F00","#0072B2"))+
  font("xy.text", size = 18, face = "bold")+
  font("legend.title", size = 16, face = "bold")+
  font("legend.text", size = 16, face = "bold")+
  geom_vline(linetype = "dashed", xintercept=0.5,size=0.5)+
  rremove("xlab") + 
  rremove("ylab")

annotate_figure(ggpubr::ggarrange(species_2_plot),
                left = text_grob("Mean harvested trophic level",
                                 rot = 90, face = "bold", size = 20),
                bottom = text_grob("Standard deviation in harvested trophic level",
                                   face = "bold", size = 20))%>%
  ggexport(filename = "SI 16 Fishing focus.png",
           width = 600, height = 600)

# then combine into the powerpoint file "Supplement"
