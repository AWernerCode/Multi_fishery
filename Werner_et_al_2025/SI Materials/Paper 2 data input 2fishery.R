# 
# # we don"t need all these packages for this file but I don"t remember which ones are actually used_
# 
library(ggplot2)
library(ggpubr) # plots
# library(nlme) # needed for model making (drege)
library(igraph) # needed for calculating link distance
# library(gamair)
library(MuMIn)
library(tidyverse)
library(dplyr)
# library(magrittr) # piping
# library(data.table) # for faster reading and write of CSV files
# library(mgcv) # needed for GAMS
# library(stats)
library(grid)
library(egg) # to add annotations/labels over faceted plots
# library(FactoMineR)
library(ggforce)

library(scico) #  uniform and colourblind safe palettes
# 
# load the file that the columns we calculate will be added
#
# fw_distance <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final distance 2 fish.csv")
# fw_balanced <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final balanced 2 fish.csv")
# fw_similar <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final similar 2 fish.csv")
# fw_random <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final random 2 fish.csv")
# 
# fw_project_2 = rbind(fw_distance,fw_balanced,fw_similar,fw_random)
# 
# results2 = c()
# 
# folder <- "C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Food web links/2 fish/"
# 
# files <- list.files(folder, pattern = ".csv", full.names = TRUE)
# for (i in c(1:length(files))){
# 
#   # 1) food web specific things:
#   # Link distance between species
# 
#   fw_csv = read.csv(files[[i]])
#   fw_csv[fw_csv>0.0] = 1
#   graph = graph_from_adjacency_matrix(as.matrix(fw_csv), mode = "undirected")
#   dists_mat =  shortest.paths(graph)
#   diag(dists_mat) = NA
#   # compute modularity
#   modules = cluster_louvain(graph)
#   modularity = membership(modules)
# 
#   fw_id = regmatches(files[[i]], regexpr("[[:digit:]]{8}\\-[[:digit:]]{1,4}", files[[i]]))
# 
#   # fw_id = regmatches(files[[i]], regexpr("[[:digit:]]{3}\\_[[:digit:]]{1,3}", files[[i]]))
#     # basic R regular expression, finds a pattern within a string, 7 digits then dash then between 1 -3 digits
# 
#   one_fw = subset(fw_project_2, food_web_ID == fw_id)
# 
#   for (sc in unique(one_fw$scenario)){
# 
#     one_fw_one_sc = subset(one_fw, scenario == sc)
#     # computes connectivity
# 
#     is.extinct = one_fw_one_sc$biomass_pristine == 0
#     fw.after.pristine = fw_csv[!is.extinct, !is.extinct]
#     num_l = sum(fw.after.pristine != 0)
#     num_sp = sum(colSums(fw.after.pristine) > 0 | rowSums(fw.after.pristine) > 0)
#     connectance = num_l/(num_sp*num_sp)
# 
#     # then compute the different results2 and parameters
# 
#     # what are the harvested species?
#     harvested_species = one_fw_one_sc[1,c("target_species1", "target_species2")]
#     harvested_species = unlist(harvested_species) -2 # because of nutrients
# 
#     modules_of_harvested = c(modularity[harvested_species[1]],modularity[harvested_species[2]])
# 
#     index_in_old_harvested = which(one_fw_one_sc$species_ID %in% harvested_species)
# 
#     # average link distance between harvested species
#     mean_link_dist_harvested = mean(dists_mat[harvested_species, harvested_species], na.rm = TRUE)
# 
#     # find max TP of what is alive at the beginning of the harvest simulation (we assume top down control)
#     only_alive_at_beginning_of_harvest = filter(one_fw_one_sc, biomass_pristine > 0.0)
#     max_TP_in_FW = max(only_alive_at_beginning_of_harvest$trophic)
#     zxcv = filter(only_alive_at_beginning_of_harvest, trophic >1.0)
#     mean_TP_in_FW = mean(zxcv$trophic)
#     log_max_species_BM = log10(max(only_alive_at_beginning_of_harvest$body_mass))
#     max_species = max(only_alive_at_beginning_of_harvest$species_ID)
#     module_of_max_TP_in_FW = modularity[max_species]
# 
#     qwer = as.numeric(modularity)
#     asdf = cbind(one_fw_one_sc,qwer)
# 
#     module_species1 = filter(asdf, modularity == modules_of_harvested[1])
#     module_species2 = filter(asdf, modularity == modules_of_harvested[2])
# 
#     max_TP_in_harvested_module = NA
#     max_TP_in_harvested_module[1] = max(module_species1$trophic)
#     max_TP_in_harvested_module[2] = max(module_species2$trophic)
# 
#     # nb of modules that contains an harvested species
#     num_harvested_modules = length(unique(modularity[harvested_species]))
# 
#     # trophic positions of the harvested species
#     harvested_TP = unlist(one_fw_one_sc[1,c("target_trophic1", "target_trophic2")])
#     max_TP_harvested = max(harvested_TP)
#     min_TP_harvested = min(harvested_TP)
#     std_dev_harv_TP = sd(harvested_TP)
# 
#     # body mass of harvested species
#     log_harvested_BM = unlist(one_fw_one_sc[1,c("target_body_mass1", "target_body_mass2")])
#     # this slows down loop computation - try to fix
#     log_harvested_BM[1] = log10(log_harvested_BM[1])
#     log_harvested_BM[2] = log10(log_harvested_BM[2])
# 
#     # number of predator or prey species for harvested species
#     harvest_num_prey = unlist(one_fw_one_sc[1,c("target_num_prey1", "target_num_prey2")])
#     harvest_num_pred = unlist(one_fw_one_sc[1,c("target_num_pred1", "target_num_pred2")])
# 
#     harvested_total_num_prey = sum(harvest_num_prey[1],harvest_num_prey[2])
#     harvested_total_num_pred = sum(harvest_num_pred[1],harvest_num_pred[2])
#     harvested_total_connections = sum(harvest_num_prey[1],harvest_num_prey[2],harvest_num_pred[1],harvest_num_pred[2])
# 
#     harvested_mean_num_prey = mean(harvest_num_prey[1],harvest_num_prey[2])
#     harvested_mean_num_pred = mean(harvest_num_pred[1],harvest_num_pred[2])
#     harvested_mean_connections = mean(harvest_num_prey[1],harvest_num_prey[2],harvest_num_pred[1],harvest_num_pred[2])
# 
#     harvested_std_num_prey = sd(c(harvest_num_prey[1],harvest_num_prey[2]))
#     harvested_std_num_pred = sd(c(harvest_num_pred[1],harvest_num_pred[2]))
#     harvested_std_connections = sd(c(harvest_num_prey[1],harvest_num_prey[2],harvest_num_pred[1],harvest_num_pred[2]))
# 
#     # nb of extinctions
#     num_species_before_harvest = sum(one_fw_one_sc$biomass_pristine > 0.0)
#     num_species_after_harvest = sum(one_fw_one_sc$biomass_harvest > 0.0)
#     persistence = num_species_after_harvest / num_species_before_harvest
#     rel_persistence = (num_species_after_harvest - num_species_before_harvest)/num_species_before_harvest
#     num_harvested_extinct = sum(one_fw_one_sc$biomass_harvest[index_in_old_harvested] == 0.0)
# 
#     # biomass change for harvested and non harvested species
#     # mean shows average change per species, sum shows overall change in fw
#     relative_biom_change = (one_fw_one_sc$biomass_harvest - one_fw_one_sc$biomass_pristine)/one_fw_one_sc$biomass_pristine
# 
#     mean_biom_rel_change = mean(relative_biom_change, na.rm = TRUE)
#     mean_biom_rel_change_harvested = mean(relative_biom_change[index_in_old_harvested], na.rm = TRUE)
#     mean_biom_rel_change_not_harvested = mean(relative_biom_change[-index_in_old_harvested], na.rm = TRUE)
# 
#     fw_relative_biom_change =
#       (sum(one_fw_one_sc$biomass_harvest, na.rm = TRUE) - sum(one_fw_one_sc$biomass_pristine, na.rm = TRUE))/
#       sum(one_fw_one_sc$biomass_pristine, na.rm = TRUE)
#     fw_rel_biom_change_not_harvested =
#       (sum(one_fw_one_sc$biomass_harvest[-index_in_old_harvested], na.rm = TRUE) - sum(one_fw_one_sc$biomass_pristine[-index_in_old_harvested], na.rm = TRUE))/
#       sum(one_fw_one_sc$biomass_pristine[-index_in_old_harvested], na.rm = TRUE)
# 
#     # how much does predator or prey biomass change?
#     prey_biom_final = unlist(one_fw_one_sc[1,c("prey_biomass1", "prey_biomass2")])
#     prey_biom_total_final = sum(prey_biom_final[1],prey_biom_final[2])
# 
#     pred_biom_final = unlist(one_fw_one_sc[1,c("pred_biomass1", "pred_biomass2")])
#     pred_biom_total_final = sum(pred_biom_final[1],pred_biom_final[2])
# 
#     prey_biom_initial = unlist(one_fw_one_sc[1,c("initial_prey_biomass1", "initial_prey_biomass2")])
#     prey_biom_total_initial = sum(prey_biom_initial[1],prey_biom_initial[2])
# 
#     pred_biom_initial = unlist(one_fw_one_sc[1,c("initial_pred_biomass1", "initial_pred_biomass2")])
#     pred_biom_total_initial = sum(pred_biom_initial[1],pred_biom_initial[2])
# 
# 
#     # save the biomass of harvested and fisheries
#     harvested_initial_biom = one_fw_one_sc$biomass_pristine[index_in_old_harvested]
# 
#     harvested_biom = one_fw_one_sc$biomass_harvest[index_in_old_harvested]
# 
#     # economics
#     fisheries_biom = unlist(one_fw_one_sc[1,c("vessels1", "vessels2")])
#     fishery_total = sum(fisheries_biom[1],fisheries_biom[2])
#     fishery_evenness = max(fisheries_biom[1],fisheries_biom[2]) / fishery_total
# 
#     fisheries_catch = unlist(one_fw_one_sc[1,c("catch1", "catch2")])
#     fisheries_catch_total = sum(fisheries_catch[1],fisheries_catch[2])
# 
#     fisheries_fish_price = unlist(one_fw_one_sc[1,c("fish_price1", "fish_price2")])
#     fisheries_fish_price_total = sum(fisheries_fish_price[1],fisheries_fish_price[2])
# 
#     fisheries_profit = unlist(one_fw_one_sc[1,c("profit1", "profit2")])
#     fisheries_profit_total = sum(fisheries_profit[1],fisheries_profit[2])
# 
#     fisheries_cost = unlist(one_fw_one_sc[1,c("cost1", "cost2")])
#     fisheries_cost_total = sum(fisheries_cost[1],fisheries_cost[2])
# 
#     fisheries_revenue = fisheries_profit+fisheries_cost
#     fisheries_revenue_total = fisheries_profit_total+fisheries_cost_total
# 
#     harvested_biomass_evenness = max(harvested_biom[1],harvested_biom[2]) / sum(harvested_biom[1],harvested_biom[2])
# 
# 
#     num_extinct_fisheries = sum(one_fw_one_sc[1 ,c("vessels1", "vessels2")] == 0)
# 
#     res = c()
#     res = c(fw_id, sc,connectance,log_max_species_BM, log_harvested_BM, mean_link_dist_harvested,
#             max_TP_in_FW,mean_TP_in_FW,module_of_max_TP_in_FW, num_species_before_harvest,
#             num_species_after_harvest, persistence, rel_persistence, mean_biom_rel_change,
#             mean_biom_rel_change_harvested,mean_biom_rel_change_not_harvested,
#             fw_relative_biom_change, fw_rel_biom_change_not_harvested,
#             num_harvested_modules, modules_of_harvested,max_TP_in_harvested_module,
#             harvested_TP, std_dev_harv_TP,max_TP_harvested,min_TP_harvested,
#             num_harvested_extinct,num_extinct_fisheries,harvested_initial_biom,
#             harvested_biom,harvested_biomass_evenness, fisheries_biom,fishery_evenness,fishery_total,
#             fisheries_catch,fisheries_catch_total, fisheries_profit, fisheries_profit_total,
#             fisheries_cost,fisheries_cost_total,fisheries_revenue,fisheries_revenue_total,
#             prey_biom_final,prey_biom_total_final,pred_biom_final,pred_biom_total_final,
#             prey_biom_initial,prey_biom_total_initial,pred_biom_initial,pred_biom_total_initial,
#             fisheries_fish_price, fisheries_fish_price_total, harvest_num_prey,
#             harvest_num_pred,harvested_total_num_prey,harvested_total_num_pred,harvested_total_connections,
#             harvested_mean_num_prey, harvested_mean_num_pred, harvested_mean_connections,
#             harvested_std_num_prey, harvested_std_num_pred, harvested_std_connections)
# 
#     names(res) = c("fw_id","scenario","connectance","log_max_species_BM","log_harvested_BM1", "log_harvested_BM2",
#                    "mean_link_dist_harvested","max_TP_in_FW","mean_TP_in_FW","module_of_max_TP_in_FW",
#                    "num_species_before_harvest", "num_species_after_harvest",
#                    "persistence", "rel_persistence","mean_biom_rel_change","mean_biom_rel_change_harvested",
#                    "mean_biom_rel_change_not_harvested","fw_relative_biom_change","fw_rel_biom_change_not_harvested",
#                    "num_harvested_modules", "module_of_harvested1","module_of_harvested2",
#                    "max_TP_in_harvsp1_module","max_TP_in_harvsp2_module",
#                    "harvested_TP1", "harvested_TP2","std_dev_harv_TP",
#                    "max_TP_harvested","min_TP_harvested",
#                    "harvested_extinctions","num_extinct_fisheries",
#                    "harvested_initial_biom1","harvested_initial_biom2",
#                    "harvested_biom1", "harvested_biom2",
#                    "harvested_biomass_evenness",
#                    "fisheries_biom1", "fisheries_biom2",
#                    "fishery_evenness","fishery_total","fisheries_catch1","fisheries_catch2",
#                    "fisheries_catch_total","fisheries_profit1","fisheries_profit2",
#                    "fisheries_profit_total","fisheries_cost1","fisheries_cost2",
#                    "fisheries_cost_total","fisheries_revenue1","fisheries_revenue2",
#                    "fisheries_revenue_total",
#                    "prey_biom_final1","prey_biom_final2","prey_biom_total_final",
#                    "pred_biom_final1","pred_biom_final2",
#                    "pred_biom_total_final",
#                    "prey_biom_initial1","prey_biom_initial2","prey_biom_total_initial",
#                    "pred_biom_initial1","pred_biom_initial2",
#                    "pred_biom_total_initial",
#                    "fisheries_fish_price1","fisheries_fish_price2",
#                    "fisheries_fish_price_total",
#                    "harvest_num_prey1","harvest_num_prey2",
#                    "harvest_num_pred1","harvest_num_pred2",
#                    "harvested_total_num_prey","harvested_total_num_pred","harvested_total_connections",
#                    "harvested_mean_num_prey", "harvested_mean_num_pred", "harvested_mean_connections",
#                    "harvested_std_num_prey", "harvested_std_num_pred", "harvested_std_connections")
#     results2 = rbind.data.frame(results2, res)
#   }
# }
# 
# names(results2) = c("fw_id","scenario","connectance","log_max_species_BM","log_harvested_BM1", "log_harvested_BM2",
#                    "mean_link_dist_harvested","max_TP_in_FW","mean_TP_in_FW","module_of_max_TP_in_FW",
#                    "num_species_before_harvest", "num_species_after_harvest",
#                    "persistence", "rel_persistence","mean_biom_rel_change","mean_biom_rel_change_harvested",
#                    "mean_biom_rel_change_not_harvested","fw_relative_biom_change","fw_rel_biom_change_not_harvested",
#                    "num_harvested_modules", "module_of_harvested1","module_of_harvested2",
#                    "max_TP_in_harvsp1_module","max_TP_in_harvsp2_module",
#                    "harvested_TP1", "harvested_TP2","std_dev_harv_TP",
#                    "max_TP_harvested","min_TP_harvested",
#                    "harvested_extinctions","num_extinct_fisheries",
#                    "harvested_initial_biom1","harvested_initial_biom2",
#                    "harvested_biom1", "harvested_biom2",
#                    "harvested_biomass_evenness",
#                    "fisheries_biom1", "fisheries_biom2",
#                    "fishery_evenness","fishery_total","fisheries_catch1","fisheries_catch2",
#                    "fisheries_catch_total","fisheries_profit1","fisheries_profit2",
#                    "fisheries_profit_total","fisheries_cost1","fisheries_cost2",
#                    "fisheries_cost_total","fisheries_revenue1","fisheries_revenue2",
#                    "fisheries_revenue_total",
#                    "prey_biom_final1","prey_biom_final2","prey_biom_total_final",
#                    "pred_biom_final1","pred_biom_final2",
#                    "pred_biom_total_final",
#                    "prey_biom_initial1","prey_biom_initial2","prey_biom_total_initial",
#                    "pred_biom_initial1","pred_biom_initial2",
#                    "pred_biom_total_initial",
#                    "fisheries_fish_price1","fisheries_fish_price2",
#                    "fisheries_fish_price_total",
#                    "harvest_num_prey1","harvest_num_prey2",
#                    "harvest_num_pred1","harvest_num_pred2",
#                    "harvested_total_num_prey","harvested_total_num_pred","harvested_total_connections",
#                    "harvested_mean_num_prey", "harvested_mean_num_pred", "harvested_mean_connections",
#                    "harvested_std_num_prey", "harvested_std_num_pred", "harvested_std_connections")

# fwrite(results2,file = "C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2//CSV files/Biomass differences/Project 2 2 fish.csv")

results2 <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2//CSV files/Biomass differences/Project 2 2 fish.csv")

results2$scenario <- factor(results2$scenario, levels = c("similar","balanced","distance","random"))

results2 = results2%>%
  mutate(scenario = recode(scenario, "similar" = "Similar", "balanced" = "Balanced", "distance" = "Distance",
                           "random" = "Random"))
results2$fishery1_ext = 0
results2$fishery1_ext[results2$fisheries_biom1 == 0.0] = 1
results2$fishery2_ext = 0
results2$fishery2_ext[results2$fisheries_biom2 == 0.0] = 1

results2$fishery1_ext = as.factor(results2$fishery1_ext)
results2$fishery2_ext = as.factor(results2$fishery2_ext)

results2$harvsp1_ext = 0
results2$harvsp1_ext[results2$harvested_biom1 == 0.0] = 1
results2$harvsp2_ext = 0
results2$harvsp2_ext[results2$harvested_biom2 == 0.0] = 1

results2$harvsp1_ext = as.factor(results2$harvsp1_ext)
results2$harvsp2_ext = as.factor(results2$harvsp2_ext)

results2$log_harvested_initial_biom1 = log10(results2$harvested_initial_biom1)
results2$log_harvested_initial_biom2 = log10(results2$harvested_initial_biom2)

results2$fishery_evenness[is.na(results2$fishery_evenness)] = 0.0
results2$harvested_biomass_evenness[is.na(results2$harvested_biomass_evenness)] <- 0.0


results2$mean_TP_harvested = rowMeans(cbind.data.frame(as.numeric(results2$harvested_TP1),
                                                      as.numeric(results2$harvested_TP2)))

results2$persistence_without_harvested = (results2$num_species_after_harvest - 2) / (results2$num_species_before_harvest -2)
results2$surviving_fisheries = 2 - results2$num_extinct_fisheries

results2$TP_diff_12 = results2$harvested_TP1 - results2$harvested_TP2

results2$TP_diff_max1 = results2$harvested_TP1 - results2$max_TP_in_FW
results2$TP_diff_max2 = results2$harvested_TP2 - results2$max_TP_in_FW

results2$TP_diff_own_max1 = results2$harvested_TP1 - results2$max_TP_in_harvsp1_module
results2$TP_diff_own_max2 = results2$harvested_TP2 - results2$max_TP_in_harvsp2_module

results2$biom_diff_12 = results2$fisheries_biom1 - results2$fisheries_biom2

results2$modularity_as_max = NA
results2$modularity_as_max[results2$module_of_harvested2 == results2$module_of_max_TP_in_FW] = "2 is same"
results2$modularity_as_max[results2$module_of_harvested1 == results2$module_of_max_TP_in_FW] = "1 is same"
results2$modularity_as_max[results2$module_of_harvested1 == results2$module_of_max_TP_in_FW &
                            results2$module_of_harvested2 == results2$module_of_max_TP_in_FW] = "1 & 2 are same"
results2$modularity_as_max[results2$module_of_harvested1 == results2$module_of_max_TP_in_FW &
                            results2$module_of_harvested2 == results2$module_of_max_TP_in_FW &
                            results2$module_of_harvested3 == results2$module_of_max_TP_in_FW] = "all same"
results2$modularity_as_max[results2$module_of_harvested1 != results2$module_of_max_TP_in_FW &
                            results2$module_of_harvested2 != results2$module_of_max_TP_in_FW &
                            results2$module_of_harvested3 != results2$module_of_max_TP_in_FW] = "all different"

results2$modularity = NA
results2$modularity[results2$module_of_harvested2 == results2$module_of_harvested1 &
                     results2$module_of_harvested1 == results2$module_of_harvested3 &
                     results2$module_of_harvested2 == results2$module_of_harvested3] = "all same"
results2$modularity[results2$module_of_harvested2 != results2$module_of_harvested1 &
                     results2$module_of_harvested1 != results2$module_of_harvested3 &
                     results2$module_of_harvested2 != results2$module_of_harvested3] = "all different"
results2$modularity[results2$module_of_harvested2 == results2$module_of_harvested1 &
                     results2$module_of_harvested1 != results2$module_of_harvested3 &
                     results2$module_of_harvested2 != results2$module_of_harvested3] = "1_2"

results2 = results2 %>%
  left_join(
    results2 %>%
      select(scenario, surviving_fisheries) %>%
      group_by(scenario, surviving_fisheries) %>%
      tally(name = "tally_surviving_fisheries") %>%
      ungroup(),
    by = c("scenario", "surviving_fisheries")
  )

results2 = results2 %>%
  left_join(
    results2 %>%
      select(scenario, surviving_fisheries,tally_surviving_fisheries) %>%
      group_by(scenario) %>%
      tally(name = "total_fisheries") %>%
      ungroup(),
    by = c("scenario"))

results2$log_mean_biom_rel_change = log10(results2$mean_biom_rel_change+1)
results2$log_mean_biom_rel_change_not_harvested = log10(results2$mean_biom_rel_change_not_harvested+1)
# temp = filter(results2, mean_biom_rel_change_harvested > -1.0)
results2$log_mean_biom_rel_change_harvested = log10(results2$mean_biom_rel_change_harvested+1)

results2$log_sum_biom_rel_change = log10(results2$sum_biom_rel_change+1)
results2$log_fw_rel_biom_change_not_harvested = log10(results2$fw_rel_biom_change_not_harvested+1)

results2$prey_biom_rel_change = (results2$prey_biom_total_initial-results2$prey_biom_total_final)/results2$prey_biom_total_final
results2$pred_biom_rel_change = (results2$pred_biom_total_initial-results2$pred_biom_total_final)/results2$pred_biom_total_final
results2$pred_biom_rel_change[results2$pred_biom_rel_change == Inf] = 0

results2$num_harvested_modules = as.factor(results2$num_harvested_modules)
results2$harvested_extinctions = as.factor(results2$harvested_extinctions)
# results2$surviving_fisheries = as.factor(results2$surviving_fisheries)
results2$modularity_as_max= as.factor(results2$modularity_as_max)
results2$modularity = as.factor(results2$modularity)

results2$harvested_total_connections1 = results2$harvest_num_pred1 + results2$harvest_num_prey1
results2$harvested_total_connections2 = results2$harvest_num_pred2 + results2$harvest_num_prey2

results2$fraction_sustained_fisheries = results2$tally_surviving_fisheries / results2$total_fisheries

temp = results2$persistence
tmp2 <- ecdf(temp) # function to figure out the quantile position
results2$quantile_persistence = tmp2(temp) # calling that function to get the quantile position of each value !

temp = results2$fw_rel_biom_change_not_harvested
tmp2 <- ecdf(temp) # function to figure out the quantile position
results2$quantile_biomass = tmp2(temp) # calling that function to get the quantile position of each value !

temp = results2$fisheries_catch_total
tmp2 <- ecdf(temp) # function to figure out the quantile position
results2$quantile_catch = tmp2(temp) # calling that function to get the quantile position of each value !

temp = results2$fisheries_revenue_total
tmp2 <- ecdf(temp) # function to figure out the quantile position
results2$quantile_revenue = tmp2(temp) # calling that function to get the quantile position of each value !

results2$quantile_mean = apply(cbind(results2$quantile_persistence,results2$quantile_biomass,results2$quantile_catch,results2$quantile_revenue), 1, mean)

results2$rel_persistence_self_scale =  min(results2$rel_persistence)+
  (results2$rel_persistence - min(results2$rel_persistence))*(max(results2$rel_persistence) - min(results2$rel_persistence))/
  (max(results2$rel_persistence) - min(results2$rel_persistence))

results2$fw_rel_biom_change_not_harvested_self_scale =  min(results2$fw_rel_biom_change_not_harvested) +
  (results2$fw_rel_biom_change_not_harvested - min(results2$fw_rel_biom_change_not_harvested))*(max(results2$fw_rel_biom_change_not_harvested) - min(results2$fw_rel_biom_change_not_harvested))/
  (max(results2$fw_rel_biom_change_not_harvested) - min(results2$fw_rel_biom_change_not_harvested))

results2$fisheries_revenue_total_self_scale =  min(results2$fisheries_revenue_total)+
  (results2$fisheries_revenue_total - min(results2$fisheries_revenue_total))*(max(results2$fisheries_revenue_total) - min(results2$fisheries_revenue_total))/
  (max(results2$fisheries_revenue_total) - min(results2$fisheries_revenue_total))

results2$fisheries_catch_total_self_scale = min(results2$fisheries_catch_total) + 
  (results2$fisheries_catch_total - min(results2$fisheries_catch_total))*(max(results2$fisheries_catch_total) - min(results2$fisheries_catch_total))/
  (max(results2$fisheries_catch_total) - min(results2$fisheries_catch_total))

results2$mean_scaled_indicator = apply(cbind(results2$rel_persistence_self_scale,
                                     results2$fw_rel_biom_change_not_harvested_self_scale,
                                     results2$fisheries_revenue_total_self_scale,
                                     results2$fisheries_catch_total_self_scale), 1, mean)

results2$mean_scaled_indicator_eco = apply(cbind(results2$rel_persistence_self_scale,
                                         results2$fw_rel_biom_change_not_harvested_self_scale), 1, mean)
results2$mean_scaled_indicator_econ = apply(cbind(results2$fisheries_catch_total_self_scale,
                                          results2$fisheries_revenue_total_self_scale), 1, mean)


results2 = results2[,order(colnames(results2))]

results2$surviving_fisheries_self_scale = min(results2$surviving_fisheries) + 
  (results2$surviving_fisheries - min(results2$surviving_fisheries))*(max(results2$surviving_fisheries) - min(results2$surviving_fisheries))/
  (max(results2$surviving_fisheries) - min(results2$surviving_fisheries))


results2$mean_scaled_indicator = apply(cbind(results2$rel_persistence_self_scale,
                                            results2$fw_rel_biom_change_not_harvested_self_scale,
                                            results2$fisheries_revenue_total_self_scale,
                                            results2$fisheries_catch_total_self_scale,
                                            results2$surviving_fisheries_self_scale), 1, mean)
