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
library(data.table) # for faster reading and write of CSV files
# library(mgcv) # needed for GAMS
# library(stats)
library(grid)
library(egg) # to add annotations/labels over faceted plots
# library(FactoMineR)
library(ggforce)

library(scico) #  uniform and colourblind safe palettes
# 
# 
# library(ggvenn) # for Venn Diagrams
# 
# # load the file that the columns we calculate will be added
# # # # #
# fw_distance <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final distance 5 fish.csv")
# fw_balanced <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final balanced 5 fish.csv")
# fw_similar <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final similar 5 fish.csv")
# fw_random <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Biomass differences/Project 2 final random 5 fish.csv")
# 
# fw_project_2 = rbind(fw_distance,fw_balanced,fw_similar,fw_random)
# 
# results5 = c()
# 
# folder <- "C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2/CSV files/Food web links/5 fish/"
# 
# files <- list.files(folder, pattern = ".csv", full.names = TRUE)
# 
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
#   fw_id = regmatches(files[[i]], regexpr("[[:digit:]]{8}\\-[[:digit:]]{1,3}", files[[i]]))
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
#     # then compute the different results5 and parameters
# 
#     # what are the harvested species?
#     harvested_species = one_fw_one_sc[1,c("target_species1", "target_species2", "target_species3","target_species4","target_species5")]
#     harvested_species = unlist(harvested_species) -2 # because of nutrients
# 
#     modules_of_harvested = c(modularity[harvested_species[1]],modularity[harvested_species[2]],
#                              modularity[harvested_species[3]],modularity[harvested_species[4]],
#                              modularity[harvested_species[5]])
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
#     module_species3 = filter(asdf, modularity == modules_of_harvested[3])
#     module_species4 = filter(asdf, modularity == modules_of_harvested[4])
#     module_species5 = filter(asdf, modularity == modules_of_harvested[5])
# 
#     max_TP_in_harvested_module = NA
#     max_TP_in_harvested_module[1] = max(module_species1$trophic)
#     max_TP_in_harvested_module[2] = max(module_species2$trophic)
#     max_TP_in_harvested_module[3] = max(module_species3$trophic)
#     max_TP_in_harvested_module[4] = max(module_species4$trophic)
#     max_TP_in_harvested_module[5] = max(module_species5$trophic)
# 
#     # nb of modules that contains an harvested species
#     num_harvested_modules = length(unique(modularity[harvested_species]))
# 
#     # trophic positions of the harvested species
#     harvested_TP = unlist(one_fw_one_sc[1,c("target_trophic1", "target_trophic2", "target_trophic3","target_trophic4","target_trophic5")])
#     max_TP_harvested = max(harvested_TP)
#     min_TP_harvested = min(harvested_TP)
#     std_dev_harv_TP = sd(harvested_TP)
# 
#     # body mass of harvested species
#     log_harvested_BM = unlist(one_fw_one_sc[1,c("target_body_mass1", "target_body_mass2", "target_body_mass3","target_body_mass4","target_body_mass5")])
#     # this slows down loop computation - try to fix
#     log_harvested_BM[1] = log10(log_harvested_BM[1])
#     log_harvested_BM[2] = log10(log_harvested_BM[2])
#     log_harvested_BM[3] = log10(log_harvested_BM[3])
#     log_harvested_BM[4] = log10(log_harvested_BM[4])
#     log_harvested_BM[5] = log10(log_harvested_BM[5])
# 
#     # number of predator or prey species for harvested species
#     harvest_num_prey = unlist(one_fw_one_sc[1,c("target_num_prey1", "target_num_prey2", "target_num_prey3","target_num_prey4","target_num_prey5")])
#     harvest_num_pred = unlist(one_fw_one_sc[1,c("target_num_pred1", "target_num_pred2", "target_num_pred3","target_num_pred4","target_num_pred5")])
# 
#     harvested_total_num_prey = sum(harvest_num_prey[1],harvest_num_prey[2],harvest_num_prey[3],harvest_num_prey[4],harvest_num_prey[5])
#     harvested_total_num_pred = sum(harvest_num_pred[1],harvest_num_pred[2],harvest_num_pred[3],harvest_num_pred[4],harvest_num_pred[5])
#     harvested_total_connections = sum(harvest_num_prey[1],harvest_num_prey[2],harvest_num_prey[3],harvest_num_prey[4],harvest_num_prey[5],
#                                       harvest_num_pred[1],harvest_num_pred[2],harvest_num_pred[3],harvest_num_pred[4],harvest_num_pred[5])
# 
#     harvested_mean_num_prey = mean(harvest_num_prey[1],harvest_num_prey[2],harvest_num_prey[3],harvest_num_prey[4],harvest_num_prey[5])
#     harvested_mean_num_pred = mean(harvest_num_pred[1],harvest_num_pred[2],harvest_num_pred[3],harvest_num_pred[4],harvest_num_pred[5])
#     harvested_mean_connections = mean(harvest_num_prey[1],harvest_num_prey[2],harvest_num_prey[3],harvest_num_prey[4],harvest_num_prey[5],
#                                       harvest_num_pred[1],harvest_num_pred[2],harvest_num_pred[3],harvest_num_pred[4],harvest_num_pred[5])
# 
#     harvested_std_num_prey = sd(c(harvest_num_prey[1],harvest_num_prey[2],harvest_num_prey[3],harvest_num_prey[4],harvest_num_prey[5]))
#     harvested_std_num_pred = sd(c(harvest_num_pred[1],harvest_num_pred[2],harvest_num_pred[3],harvest_num_pred[4],harvest_num_pred[5]))
#     harvested_std_connections = sd(c(harvest_num_prey[1],harvest_num_prey[2],harvest_num_prey[3],harvest_num_prey[4],harvest_num_prey[5],
#                                      harvest_num_pred[1],harvest_num_pred[2],harvest_num_pred[3],harvest_num_pred[4],harvest_num_pred[5]))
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
#     prey_biom_final = unlist(one_fw_one_sc[1,c("prey_biomass1", "prey_biomass2", "prey_biomass3", "prey_biomass4", "prey_biomass5")])
#     prey_biom_total_final = sum(prey_biom_final[1],prey_biom_final[2],prey_biom_final[3],prey_biom_final[4],prey_biom_final[5])
# 
#     pred_biom_final = unlist(one_fw_one_sc[1,c("pred_biomass1", "pred_biomass2", "pred_biomass3", "pred_biomass4", "pred_biomass5")])
#     pred_biom_total_final = sum(pred_biom_final[1],pred_biom_final[2],pred_biom_final[3],pred_biom_final[4],pred_biom_final[5])
# 
#     prey_biom_initial = unlist(one_fw_one_sc[1,c("initial_prey_biomass1", "initial_prey_biomass2",
#                                                  "initial_prey_biomass3", "initial_prey_biomass4", "initial_prey_biomass5")])
#     prey_biom_total_initial = sum(prey_biom_initial[1],prey_biom_initial[2],prey_biom_initial[3],prey_biom_initial[4],prey_biom_initial[5])
# 
#     pred_biom_initial = unlist(one_fw_one_sc[1,c("initial_pred_biomass1", "initial_pred_biomass2", "initial_pred_biomass3",
#                                                  "initial_pred_biomass4","initial_pred_biomass5")])
#     pred_biom_total_initial = sum(pred_biom_initial[1],pred_biom_initial[2],pred_biom_initial[3],pred_biom_initial[4],pred_biom_initial[5])
# 
#     # save the biomass of harvested and fisheries
#     harvested_initial_biom = one_fw_one_sc$biomass_pristine[index_in_old_harvested]
# 
#     harvested_biom = one_fw_one_sc$biomass_harvest[index_in_old_harvested]
# 
#     # economics
#     fisheries_biom = unlist(one_fw_one_sc[1,c("vessels1", "vessels2", "vessels3", "vessels4", "vessels5")])
#     fishery_total = sum(fisheries_biom[1],fisheries_biom[2],fisheries_biom[3],fisheries_biom[4],fisheries_biom[5])
#     fishery_evenness = max(fisheries_biom[1],fisheries_biom[2],fisheries_biom[3],fisheries_biom[4],fisheries_biom[5]) / fishery_total
# 
#     fisheries_catch = unlist(one_fw_one_sc[1,c("catch1", "catch2", "catch3", "catch4", "catch5")])
#     fisheries_catch_total = sum(fisheries_catch[1],fisheries_catch[2],fisheries_catch[3],fisheries_catch[4],fisheries_catch[5])
# 
#     fisheries_fish_price = unlist(one_fw_one_sc[1,c("fish_price1", "fish_price2", "fish_price3", "fish_price4", "fish_price5")])
#     fisheries_fish_price_total = sum(fisheries_fish_price[1],fisheries_fish_price[2],fisheries_fish_price[3],fisheries_fish_price[4],fisheries_fish_price[5])
# 
#     fisheries_profit = unlist(one_fw_one_sc[1,c("profit1", "profit2", "profit3", "profit4", "profit5")])
#     fisheries_profit_total = sum(fisheries_profit[1],fisheries_profit[2],fisheries_profit[3],fisheries_profit[4],fisheries_profit[5])
# 
#     fisheries_cost = unlist(one_fw_one_sc[1,c("cost1", "cost2", "cost3", "cost4", "cost5")])
#     fisheries_cost_total = sum(fisheries_cost[1],fisheries_cost[2],fisheries_cost[3],fisheries_cost[4],fisheries_cost[5])
# 
#     fisheries_revenue = fisheries_profit+fisheries_cost
#     fisheries_revenue_total = fisheries_profit_total+fisheries_cost_total
# 
#     harvested_biomass_evenness = max(harvested_biom[1],harvested_biom[2],harvested_biom[3],harvested_biom[4],harvested_biom[5]) /
#       sum(harvested_biom[1],harvested_biom[2],harvested_biom[3],harvested_biom[4],harvested_biom[5])
# 
# 
#     num_extinct_fisheries = sum(one_fw_one_sc[1 ,c("vessels1", "vessels2", "vessels3", "vessels4", "vessels5")] == 0)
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
#     names(res) = c("fw_id","scenario","connectance","log_max_species_BM",
#                    "log_harvested_BM1", "log_harvested_BM2", "log_harvested_BM3","log_harvested_BM4","log_harvested_BM5",
#                    "mean_link_dist_harvested","max_TP_in_FW","mean_TP_in_FW","module_of_max_TP_in_FW",
#                    "num_species_before_harvest", "num_species_after_harvest",
#                    "persistence", "rel_persistence","mean_biom_rel_change","mean_biom_rel_change_harvested",
#                    "mean_biom_rel_change_not_harvested","fw_relative_biom_change","fw_rel_biom_change_not_harvested","num_harvested_modules",
#                    "module_of_harvested1","module_of_harvested2","module_of_harvested3","module_of_harvested4","module_of_harvested5",
#                    "max_TP_in_harvsp1_module","max_TP_in_harvsp2_module","max_TP_in_harvsp3_module","max_TP_in_harvsp4_module","max_TP_in_harvsp5_module",
#                    "harvested_TP1", "harvested_TP2","harvested_TP3","harvested_TP4","harvested_TP5","std_dev_harv_TP",
#                    "max_TP_harvested","min_TP_harvested",
#                    "harvested_extinctions","num_extinct_fisheries",
#                    "harvested_initial_biom1","harvested_initial_biom2","harvested_initial_biom3","harvested_initial_biom4","harvested_initial_biom5",
#                    "harvested_biom1", "harvested_biom2", "harvested_biom3","harvested_biom4","harvested_biom5",
#                    "harvested_biomass_evenness",
#                    "fisheries_biom1", "fisheries_biom2", "fisheries_biom3","fisheries_biom4","fisheries_biom5",
#                    "fishery_evenness","fishery_total",
#                    "fisheries_catch1","fisheries_catch2","fisheries_catch3","fisheries_catch4","fisheries_catch5",
#                    "fisheries_catch_total","fisheries_profit1","fisheries_profit2",
#                    "fisheries_profit3","fisheries_profit4","fisheries_profit5",
#                    "fisheries_profit_total","fisheries_cost1","fisheries_cost2",
#                    "fisheries_cost3","fisheries_cost4","fisheries_cost5","fisheries_cost_total","fisheries_revenue1","fisheries_revenue2",
#                    "fisheries_revenue3","fisheries_revenue4","fisheries_revenue5","fisheries_revenue_total",
#                    "prey_biom_final1","prey_biom_final2","prey_biom_final3","prey_biom_final4","prey_biom_final5",
#                    "prey_biom_total_final",
#                    "pred_biom_final1","pred_biom_final2",
#                    "pred_biom_final3","pred_biom_final4","pred_biom_final5","pred_biom_total_final",
#                    "prey_biom_initial1","prey_biom_initial2","prey_biom_initial3","prey_biom_initial4","prey_biom_initial5",
#                    "prey_biom_total_initial",
#                    "pred_biom_initial1","pred_biom_initial2",
#                    "pred_biom_initial3","pred_biom_initial4","pred_biom_initial5",
#                    "pred_biom_total_initial",
#                    "fisheries_fish_price1","fisheries_fish_price2",
#                    "fisheries_fish_price3","fisheries_fish_price4","fisheries_fish_price5","fisheries_fish_price_total",
#                    "harvest_num_prey1","harvest_num_prey2","harvest_num_prey3","harvest_num_prey4","harvest_num_prey5",
#                    "harvest_num_pred1","harvest_num_pred2","harvest_num_pred3","harvest_num_pred4","harvest_num_pred5",
#                    "harvested_total_num_prey","harvested_total_num_pred","harvested_total_connections",
#                    "harvested_mean_num_prey", "harvested_mean_num_pred", "harvested_mean_connections",
#                    "harvested_std_num_prey", "harvested_std_num_pred", "harvested_std_connections")
#     results5 = rbind.data.frame(results5, res)
#   }
# }
# 
# names(results5) = c("fw_id","scenario","connectance","log_max_species_BM",
#                     "log_harvested_BM1", "log_harvested_BM2", "log_harvested_BM3","log_harvested_BM4","log_harvested_BM5",
#                     "mean_link_dist_harvested","max_TP_in_FW","mean_TP_in_FW","module_of_max_TP_in_FW",
#                     "num_species_before_harvest", "num_species_after_harvest",
#                     "persistence", "rel_persistence","mean_biom_rel_change","mean_biom_rel_change_harvested",
#                     "mean_biom_rel_change_not_harvested","fw_relative_biom_change","fw_rel_biom_change_not_harvested","num_harvested_modules",
#                     "module_of_harvested1","module_of_harvested2","module_of_harvested3","module_of_harvested4","module_of_harvested5",
#                     "max_TP_in_harvsp1_module","max_TP_in_harvsp2_module","max_TP_in_harvsp3_module","max_TP_in_harvsp4_module","max_TP_in_harvsp5_module",
#                     "harvested_TP1", "harvested_TP2","harvested_TP3","harvested_TP4","harvested_TP5","std_dev_harv_TP",
#                     "max_TP_harvested","min_TP_harvested",
#                     "harvested_extinctions","num_extinct_fisheries",
#                     "harvested_initial_biom1","harvested_initial_biom2","harvested_initial_biom3","harvested_initial_biom4","harvested_initial_biom5",
#                     "harvested_biom1", "harvested_biom2", "harvested_biom3","harvested_biom4","harvested_biom5",
#                     "harvested_biomass_evenness",
#                     "fisheries_biom1", "fisheries_biom2", "fisheries_biom3","fisheries_biom4","fisheries_biom5",
#                     "fishery_evenness","fishery_total",
#                     "fisheries_catch1","fisheries_catch2","fisheries_catch3","fisheries_catch4","fisheries_catch5",
#                     "fisheries_catch_total","fisheries_profit1","fisheries_profit2",
#                     "fisheries_profit3","fisheries_profit4","fisheries_profit5",
#                     "fisheries_profit_total","fisheries_cost1","fisheries_cost2",
#                     "fisheries_cost3","fisheries_cost4","fisheries_cost5","fisheries_cost_total","fisheries_revenue1","fisheries_revenue2",
#                     "fisheries_revenue3","fisheries_revenue4","fisheries_revenue5","fisheries_revenue_total",
#                     "prey_biom_final1","prey_biom_final2","prey_biom_final3","prey_biom_final4","prey_biom_final5",
#                     "prey_biom_total_final",
#                     "pred_biom_final1","pred_biom_final2",
#                     "pred_biom_final3","pred_biom_final4","pred_biom_final5","pred_biom_total_final",
#                     "prey_biom_initial1","prey_biom_initial2","prey_biom_initial3","prey_biom_initial4","prey_biom_initial5",
#                     "prey_biom_total_initial",
#                     "pred_biom_initial1","pred_biom_initial2",
#                     "pred_biom_initial3","pred_biom_initial4","pred_biom_initial5",
#                     "pred_biom_total_initial",
#                     "fisheries_fish_price1","fisheries_fish_price2",
#                     "fisheries_fish_price3","fisheries_fish_price4","fisheries_fish_price5","fisheries_fish_price_total",
#                     "harvest_num_prey1","harvest_num_prey2","harvest_num_prey3","harvest_num_prey4","harvest_num_prey5",
#                     "harvest_num_pred1","harvest_num_pred2","harvest_num_pred3","harvest_num_pred4","harvest_num_pred5",
#                     "harvested_total_num_prey","harvested_total_num_pred","harvested_total_connections",
#                     "harvested_mean_num_prey", "harvested_mean_num_pred", "harvested_mean_connections",
#                     "harvested_std_num_prey", "harvested_std_num_pred", "harvested_std_connections")
# 
# fwrite(results5,file = "C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2//CSV files/Biomass differences/Project 2 5 fish.csv")

results5 <- read.csv("C:/Users/aw21sodo/Documents/Julia/Julia WD/phd-julia-code/Project_2//CSV files/Biomass differences/Project 2 5 fish.csv")

results5$scenario <- factor(results5$scenario, levels = c("similar","balanced","distance","random"))

results5 = results5%>%
  mutate(scenario = recode(scenario, "similar" = "Similar", "balanced" = "Balanced", "distance" = "Distance",
                           "random" = "Random"))
results5$fishery1_ext = 0
results5$fishery1_ext[results5$fisheries_biom1 == 0.0] = 1
results5$fishery2_ext = 0
results5$fishery2_ext[results5$fisheries_biom2 == 0.0] = 1
results5$fishery3_ext = 0
results5$fishery3_ext[results5$fisheries_biom3 == 0.0] = 1
results5$fishery4_ext = 0
results5$fishery4_ext[results5$fisheries_biom4 == 0.0] = 1
results5$fishery5_ext = 0
results5$fishery5_ext[results5$fisheries_biom5 == 0.0] = 1


results5$fishery1_ext = as.factor(results5$fishery1_ext)
results5$fishery2_ext = as.factor(results5$fishery2_ext)
results5$fishery3_ext = as.factor(results5$fishery3_ext)
results5$fishery4_ext = as.factor(results5$fishery4_ext)
results5$fishery5_ext = as.factor(results5$fishery5_ext)

results5$harvsp1_ext = 0
results5$harvsp1_ext[results5$harvested_biom1 == 0.0] = 1
results5$harvsp2_ext = 0
results5$harvsp2_ext[results5$harvested_biom2 == 0.0] = 1
results5$harvsp3_ext = 0
results5$harvsp3_ext[results5$harvested_biom3 == 0.0] = 1
results5$harvsp4_ext = 0
results5$harvsp4_ext[results5$harvested_biom4 == 0.0] = 1
results5$harvsp5_ext = 0
results5$harvsp5_ext[results5$harvested_biom5 == 0.0] = 1


results5$harvsp1_ext = as.factor(results5$harvsp1_ext)
results5$harvsp2_ext = as.factor(results5$harvsp2_ext)
results5$harvsp3_ext = as.factor(results5$harvsp3_ext)
results5$harvsp4_ext = as.factor(results5$harvsp4_ext)
results5$harvsp5_ext = as.factor(results5$harvsp5_ext)

results5$log_harvested_initial_biom1 = log10(results5$harvested_initial_biom1)
results5$log_harvested_initial_biom2 = log10(results5$harvested_initial_biom2)
results5$log_harvested_initial_biom3 = log10(results5$harvested_initial_biom3)
results5$log_harvested_initial_biom4 = log10(results5$harvested_initial_biom4)
results5$log_harvested_initial_biom5 = log10(results5$harvested_initial_biom5)

results5$fishery_evenness[is.na(results5$fishery_evenness)] = 0.0
results5$harvested_biomass_evenness[is.na(results5$harvested_biomass_evenness)] <- 0.0


results5$mean_TP_harvested = rowMeans(cbind.data.frame(as.numeric(results5$harvested_TP1),
                                                       as.numeric(results5$harvested_TP2),
                                                       as.numeric(results5$harvested_TP3),
                                                       as.numeric(results5$harvested_TP4),
                                                       as.numeric(results5$harvested_TP5)))

results5$persistence_without_harvested = (results5$num_species_after_harvest - 5) / (results5$num_species_before_harvest - 5)
results5$surviving_fisheries = 5 - results5$num_extinct_fisheries

results5$TP_diff_max1 = results5$harvested_TP1 - results5$max_TP_in_FW
results5$TP_diff_max2 = results5$harvested_TP2 - results5$max_TP_in_FW
results5$TP_diff_max3 = results5$harvested_TP3 - results5$max_TP_in_FW
results5$TP_diff_max4 = results5$harvested_TP4 - results5$max_TP_in_FW
results5$TP_diff_max5 = results5$harvested_TP5 - results5$max_TP_in_FW


results5$TP_diff_own_max1 = results5$harvested_TP1 - results5$max_TP_in_harvsp1_module
results5$TP_diff_own_max2 = results5$harvested_TP2 - results5$max_TP_in_harvsp2_module
results5$TP_diff_own_max3 = results5$harvested_TP3 - results5$max_TP_in_harvsp3_module
results5$TP_diff_own_max4 = results5$harvested_TP4 - results5$max_TP_in_harvsp4_module
results5$TP_diff_own_max5 = results5$harvested_TP5 - results5$max_TP_in_harvsp5_module

results5 = results5 %>%
  left_join(
    results5 %>%
      select(scenario, surviving_fisheries) %>%
      group_by(scenario, surviving_fisheries) %>%
      tally(name = "tally_surviving_fisheries") %>%
      ungroup(),
    by = c("scenario", "surviving_fisheries")
  )

results5 = results5 %>%
  left_join(
    results5 %>%
      select(scenario, surviving_fisheries,tally_surviving_fisheries) %>%
      group_by(scenario) %>%
      tally(name = "total_fisheries") %>%
      ungroup(),
    by = c("scenario"))

results5$log_mean_biom_rel_change = log10(results5$mean_biom_rel_change+1)
results5$log_mean_biom_rel_change_not_harvested = log10(results5$mean_biom_rel_change_not_harvested+1)
# temp = filter(results5, mean_biom_rel_change_harvested > -1.0)
results5$log_mean_biom_rel_change_harvested = log10(results5$mean_biom_rel_change_harvested+1)

results5$log_sum_biom_rel_change = log10(results5$sum_biom_rel_change+1)
results5$log_fw_rel_biom_change_not_harvested = log10(results5$fw_rel_biom_change_not_harvested+1)

results5$prey_biom_rel_change = (results5$prey_biom_total_initial-results5$prey_biom_total_final)/results5$prey_biom_total_final
results5$pred_biom_rel_change = (results5$pred_biom_total_initial-results5$pred_biom_total_final)/results5$pred_biom_total_final
results5$pred_biom_rel_change[results5$pred_biom_rel_change == Inf] = 0

results5$num_harvested_modules = as.factor(results5$num_harvested_modules)
results5$harvested_extinctions = as.factor(results5$harvested_extinctions)
# results5$surviving_fisheries = as.factor(results5$surviving_fisheries)
results5$modularity_as_max= as.factor(results5$modularity_as_max)
results5$modularity = as.factor(results5$modularity)

results5$harvested_total_connections1 = results5$harvest_num_pred1 + results5$harvest_num_prey1
results5$harvested_total_connections2 = results5$harvest_num_pred2 + results5$harvest_num_prey2
results5$harvested_total_connections3 = results5$harvest_num_pred3 + results5$harvest_num_prey3
results5$harvested_total_connections4 = results5$harvest_num_pred4 + results5$harvest_num_prey4
results5$harvested_total_connections5 = results5$harvest_num_pred5 + results5$harvest_num_prey5

results5$fraction_sustained_fisheries = results5$tally_surviving_fisheries / results5$total_fisheries

temp = results5$persistence
tmp2 <- ecdf(temp) # function to figure out the quantile position
results5$quantile_persistence = tmp2(temp) # calling that function to get the quantile position of each value !

temp = results5$fw_rel_biom_change_not_harvested
tmp2 <- ecdf(temp) # function to figure out the quantile position
results5$quantile_biomass = tmp2(temp) # calling that function to get the quantile position of each value !

temp = results5$fisheries_catch_total
tmp2 <- ecdf(temp) # function to figure out the quantile position
results5$quantile_catch = tmp2(temp) # calling that function to get the quantile position of each value !

temp = results5$fisheries_revenue_total
tmp2 <- ecdf(temp) # function to figure out the quantile position
results5$quantile_revenue = tmp2(temp) # calling that function to get the quantile position of each value !

results5$quantile_mean = apply(cbind(results5$quantile_persistence,results5$quantile_biomass,results5$quantile_catch,results5$quantile_revenue), 1, mean)

results5$rel_persistence_self_scale =  min(results5$rel_persistence)+
  (results5$rel_persistence - min(results5$rel_persistence))*(max(results5$rel_persistence) - min(results5$rel_persistence))/
  (max(results5$rel_persistence) - min(results5$rel_persistence))

results5$fw_rel_biom_change_not_harvested_self_scale =  min(results5$fw_rel_biom_change_not_harvested) +
  (results5$fw_rel_biom_change_not_harvested - min(results5$fw_rel_biom_change_not_harvested))*(max(results5$fw_rel_biom_change_not_harvested) - min(results5$fw_rel_biom_change_not_harvested))/
  (max(results5$fw_rel_biom_change_not_harvested) - min(results5$fw_rel_biom_change_not_harvested))

results5$fisheries_revenue_total_self_scale =  min(results5$fisheries_revenue_total)+
  (results5$fisheries_revenue_total - min(results5$fisheries_revenue_total))*(max(results5$fisheries_revenue_total) - min(results5$fisheries_revenue_total))/
  (max(results5$fisheries_revenue_total) - min(results5$fisheries_revenue_total))

results5$fisheries_catch_total_self_scale = min(results5$fisheries_catch_total) + 
  (results5$fisheries_catch_total - min(results5$fisheries_catch_total))*(max(results5$fisheries_catch_total) - min(results5$fisheries_catch_total))/
  (max(results5$fisheries_catch_total) - min(results5$fisheries_catch_total))

results5$mean_scaled_indicator = apply(cbind(results5$rel_persistence_self_scale,
                                     results5$fw_rel_biom_change_not_harvested_self_scale,
                                     results5$fisheries_revenue_total_self_scale,
                                     results5$fisheries_catch_total_self_scale), 1, mean)

results5$mean_scaled_indicator_eco = apply(cbind(results5$rel_persistence_self_scale,
                                         results5$fw_rel_biom_change_not_harvested_self_scale), 1, mean)
results5$mean_scaled_indicator_econ = apply(cbind(results5$fisheries_catch_total_self_scale,
                                          results5$fisheries_revenue_total_self_scale), 1, mean)


results5 = results5[,order(colnames(results5))]


results5$surviving_fisheries_self_scale = min(results5$surviving_fisheries) + 
  (results5$surviving_fisheries - min(results5$surviving_fisheries))*(max(results5$surviving_fisheries) - min(results5$surviving_fisheries))/
  (max(results5$surviving_fisheries) - min(results5$surviving_fisheries))


results5$mean_scaled_indicator = apply(cbind(results5$rel_persistence_self_scale,
                                            results5$fw_rel_biom_change_not_harvested_self_scale,
                                            results5$fisheries_revenue_total_self_scale,
                                            results5$fisheries_catch_total_self_scale,
                                            results5$surviving_fisheries_self_scale), 1, mean)
