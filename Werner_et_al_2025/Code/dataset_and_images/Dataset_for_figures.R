# Load necessary libraries

library(ggplot2)
library(ggpubr) # plots
library(igraph) # needed for calculating link distance
library(MuMIn)
library(tidyverse)
library(dplyr)
library(data.table) # for faster reading and write of CSV files
library(grid)
library(egg) # to add annotations/labels over faceted plots

library(scico) #  uniform and colourblind safe palettes

library(vegan) # used to calculate diversity

library(ggvenn) # for Venn Diagrams


# Load the data sets 
# Replace ~ with the file path of where the files are stored
fw_random <- fread("~/Project 2 final random 3 fish.csv")
fw_productivity <- fread("~/Project 2 final productivity 3 fish.csv")
fw_prices <- fread("~/Project 2 final prices 3 fish.csv")
fw_similar <- fread("~/Project 2 final similar 3 fish.csv")
fw_balanced <- fread("~/Project 2 final balanced 3 fish.csv")
fw_distance <- fread("~/Project 2 final distance 3 fish.csv")

# bind all data sets into one data set to start the extraction
fw_project_2 = rbind(fw_distance,fw_balanced,fw_similar,fw_random,fw_productivity,fw_prices)

results = c()

# this will run through every food web to determine food web links
folder <- "~/3 fish/"

files <- list.files(folder, pattern = ".csv", full.names = TRUE)

for (i in c(1:length(files))){

  # 1) food web specific things:
  # Link distance between species

  fw_csv = read.csv(files[[i]])
  fw_csv[fw_csv>0.0] = 1
  graph = graph_from_adjacency_matrix(as.matrix(fw_csv), mode = "undirected")
  dists_mat =  distances(graph)
  diag(dists_mat) = NA
  
  # compute modularity
  modules = cluster_louvain(graph)
  modularity = membership(modules)
  
  # basic R regular expression, finds a pattern within a string, 8 digits then dash then between 1 - 4 digits
  fw_id = regmatches(files[[i]], regexpr("[[:digit:]]{8}\\-[[:digit:]]{1,4}", files[[i]]))

  one_fw = subset(fw_project_2, food_web_ID == fw_id)
  
  # this will go through each scenario per food web
  for (sc in unique(one_fw$scenario)){

    one_fw_one_sc = subset(one_fw, scenario == sc)

    ext_pristine = unique(one_fw_one_sc$ext_pristine)

    ###########################
    # computing connectivity
    ###########################

    # removing species that went extinct prior to harvesting
    is.extinct = one_fw_one_sc$biomass_pristine == 0
    fw.after.pristine = fw_csv[!is.extinct, !is.extinct]
    num_l = sum(fw.after.pristine != 0)
    num_sp = sum(colSums(fw.after.pristine) > 0 | rowSums(fw.after.pristine) > 0)

    # what are the harvested species?
    harvested_species = one_fw_one_sc[1,c("target_species1", "target_species2", "target_species3")]
    harvested_species = unlist(harvested_species) -2 # because of nutrients
    
    # what modules are the harvested species in?
    modules_of_harvested = c(modularity[harvested_species[1]],modularity[harvested_species[2]],modularity[harvested_species[3]])
    
    # this is a legacy of how the array was created in Julia
    # the array contains 2 nutrients, 30 plants, and 130 animal species
    index_in_old_harvested = which(one_fw_one_sc$species_ID %in% harvested_species)

    # average link distance between harvested species
    mean_link_dist_harvested = mean(dists_mat[harvested_species, harvested_species], na.rm = TRUE)

    # finding the max TP (trophic position) on a FW (food web)
    # of what is alive at the beginning of the harvest simulation (we assume top down control)
    only_alive_at_beginning_of_harvest = filter(one_fw_one_sc, biomass_pristine > 0.0)
    max_TP_in_FW = max(only_alive_at_beginning_of_harvest$trophic)
    zxcv = filter(only_alive_at_beginning_of_harvest, trophic >1.0)
    mean_TP_in_FW = mean(zxcv$trophic)
    #what is the biggest species in the food web?
    max_species = max(only_alive_at_beginning_of_harvest$species_ID)
    module_of_max_TP_in_FW = modularity[max_species]

    qwer = as.numeric(modularity)
    asdf = cbind(one_fw_one_sc,qwer)

    #identifies 
    module_species1 = filter(asdf, modularity == modules_of_harvested[1])
    module_species2 = filter(asdf, modularity == modules_of_harvested[2])
    module_species3 = filter(asdf, modularity == modules_of_harvested[3])

    # what is the biggest trophic level in the module of species 1/2/3?
    max_TP_in_harvested_module = NA
    max_TP_in_harvested_module[1] = max(module_species1$trophic)
    max_TP_in_harvested_module[2] = max(module_species2$trophic)
    max_TP_in_harvested_module[3] = max(module_species3$trophic)

    # number of modules that contains an harvested species
    num_harvested_modules = length(unique(modularity[harvested_species]))

    # trophic positions of the harvested species
    harvested_TP = unlist(one_fw_one_sc[1,c("target_trophic1", "target_trophic2", "target_trophic3")])
    max_TP_harvested = max(harvested_TP)
    min_TP_harvested = min(harvested_TP)
    std_dev_harv_TP = sd(harvested_TP)

    harvested_metabolic = one_fw_one_sc$metabolic_type[harvested_species]

    # body mass of harvested species
    log_harvested_BM = unlist(one_fw_one_sc[1,c("target_body_mass1", "target_body_mass2", "target_body_mass3")])

    log_harvested_BM[1] = log10(log_harvested_BM[1])
    log_harvested_BM[2] = log10(log_harvested_BM[2])
    log_harvested_BM[3] = log10(log_harvested_BM[3])

    # number of extinctions
    # before harvest
    num_species_before_harvest = sum(one_fw_one_sc$biomass_pristine > 0.0)
    # after harvest
    num_species_after_harvest = sum(one_fw_one_sc$biomass_harvest > 0.0)
    # number of harvested species that went extinct
    num_harvested_extinct = sum(one_fw_one_sc$biomass_harvest[index_in_old_harvested] == 0.0)
    #persistence
    persistence = num_species_after_harvest / num_species_before_harvest
    # relative persistence
    rel_persistence = (num_species_after_harvest - num_species_before_harvest)/num_species_before_harvest

    # total food web biomass
    total_fw_biomass_initial = sum(one_fw_one_sc$biomass_pristine)
    total_fw_biomass_harvest = sum(one_fw_one_sc$biomass_harvest)

    # biomass change for harvested and non harvested species
    # mean shows average change per species, sum shows overall change in fw
    relative_biom_change = (one_fw_one_sc$biomass_harvest - one_fw_one_sc$biomass_pristine)/one_fw_one_sc$biomass_pristine

    mean_biom_rel_change = mean(relative_biom_change, na.rm = TRUE)
    mean_biom_rel_change_harvested = mean(relative_biom_change[index_in_old_harvested], na.rm = TRUE)
    mean_biom_rel_change_not_harvested = mean(relative_biom_change[-index_in_old_harvested], na.rm = TRUE)

    # relative food web biomass change
    fw_relative_biom_change =
      (sum(one_fw_one_sc$biomass_harvest, na.rm = TRUE) - sum(one_fw_one_sc$biomass_pristine, na.rm = TRUE))/
      sum(one_fw_one_sc$biomass_pristine, na.rm = TRUE)
    fw_rel_biom_change_not_harvested =
      (sum(one_fw_one_sc$biomass_harvest[-index_in_old_harvested], na.rm = TRUE) - sum(one_fw_one_sc$biomass_pristine[-index_in_old_harvested], na.rm = TRUE))/
      sum(one_fw_one_sc$biomass_pristine[-index_in_old_harvested], na.rm = TRUE)

    fw_total_biom_change_not_harvested = sum(abs(one_fw_one_sc$biomass_harvest[-index_in_old_harvested] - one_fw_one_sc$biomass_pristine[-index_in_old_harvested]), na.rm = TRUE)

    # save the biomass of harvested and fisheries
    harvested_initial_biom = one_fw_one_sc$biomass_pristine[index_in_old_harvested]

    harvested_biom = one_fw_one_sc$biomass_harvest[index_in_old_harvested]

    # economics
    fisheries_biom = unlist(one_fw_one_sc[1,c("vessels1", "vessels2", "vessels3")])
    fishery_total = sum(fisheries_biom[1],fisheries_biom[2],fisheries_biom[3])
    fishery_evenness = max(fisheries_biom[1],fisheries_biom[2],fisheries_biom[3]) / fishery_total

    fisheries_catch = unlist(one_fw_one_sc[1,c("catch1", "catch2", "catch3")])
    fisheries_catch_total = sum(fisheries_catch[1],fisheries_catch[2],fisheries_catch[3])

    fisheries_fish_price = unlist(one_fw_one_sc[1,c("fish_price1", "fish_price2", "fish_price3")])
    fisheries_fish_price_total = sum(fisheries_fish_price[1],fisheries_fish_price[2],fisheries_fish_price[3])

    fisheries_profit = unlist(one_fw_one_sc[1,c("profit1", "profit2", "profit3")])
    fisheries_profit_total = sum(fisheries_profit[1],fisheries_profit[2],fisheries_profit[3])

    fisheries_cost = unlist(one_fw_one_sc[1,c("cost1", "cost2", "cost3")])
    fisheries_cost_total = sum(fisheries_cost[1],fisheries_cost[2],fisheries_cost[3])

    fisheries_revenue = fisheries_profit+fisheries_cost
    fisheries_revenue_total = fisheries_profit_total+fisheries_cost_total

    harvested_biomass_evenness = max(harvested_biom[1],harvested_biom[2],harvested_biom[3]) / sum(harvested_biom[1],harvested_biom[2],harvested_biom[3])

    num_extinct_fisheries = sum(one_fw_one_sc[1 ,c("vessels1", "vessels2", "vessels3")] == 0)

    res = c()
    res = c(fw_id, sc,ext_pristine,log_max_species_BM, log_harvested_BM, mean_link_dist_harvested,
            max_TP_in_FW,mean_TP_in_FW,module_of_max_TP_in_FW, num_species_before_harvest,
            num_species_after_harvest, persistence, rel_persistence, mean_biom_rel_change,
            mean_biom_rel_change_harvested,mean_biom_rel_change_not_harvested,
            fw_relative_biom_change, fw_rel_biom_change_not_harvested,fw_total_biom_change_not_harvested,
            num_harvested_modules, modules_of_harvested,max_TP_in_harvested_module,
            harvested_TP, std_dev_harv_TP,max_TP_harvested,min_TP_harvested,
            num_harvested_extinct,num_extinct_fisheries,harvested_initial_biom,
            harvested_biom, harvested_biomass_evenness, fisheries_biom, fishery_evenness,fishery_total,
            fisheries_catch,fisheries_catch_total, fisheries_profit, fisheries_profit_total,
            fisheries_cost,fisheries_cost_total,fisheries_revenue,fisheries_revenue_total,
            fisheries_fish_price, fisheries_fish_price_total, harvested_metabolic,
            total_fw_biomass_initial, total_fw_biomass_harvest)

    names(res) = c("fw_id","scenario","ext_pristine","log_max_species_BM","log_harvested_BM1", "log_harvested_BM2", "log_harvested_BM3",
                   "mean_link_dist_harvested","max_TP_in_FW","mean_TP_in_FW","module_of_max_TP_in_FW",
                   "num_species_before_harvest", "num_species_after_harvest",
                   "persistence", "rel_persistence","mean_biom_rel_change","mean_biom_rel_change_harvested",
                   "mean_biom_rel_change_not_harvested","fw_relative_biom_change","fw_rel_biom_change_not_harvested",
                   "fw_total_biom_change_not_harvested","num_harvested_modules",
                   "module_of_harvested1","module_of_harvested2","module_of_harvested3",
                   "max_TP_in_harvsp1_module","max_TP_in_harvsp2_module","max_TP_in_harvsp3_module",
                   "harvested_TP1", "harvested_TP2","harvested_TP3","std_dev_harv_TP",
                   "max_TP_harvested","min_TP_harvested",
                   "harvested_extinctions","num_extinct_fisheries",
                   "harvested_initial_biom1","harvested_initial_biom2","harvested_initial_biom3",
                   "harvested_biom1", "harvested_biom2", "harvested_biom3",
                   "harvested_biomass_evenness",
                   "fisheries_biom1", "fisheries_biom2", "fisheries_biom3",
                   "fishery_evenness","fishery_total","fisheries_catch1","fisheries_catch2",
                   "fisheries_catch3","fisheries_catch_total","fisheries_profit1","fisheries_profit2",
                   "fisheries_profit3","fisheries_profit_total","fisheries_cost1","fisheries_cost2",
                   "fisheries_cost3","fisheries_cost_total","fisheries_revenue1","fisheries_revenue2",
                   "fisheries_revenue3","fisheries_revenue_total",
                   "fisheries_fish_price1","fisheries_fish_price2",
                   "fisheries_fish_price3","fisheries_fish_price_total",
                   "harvested_metabolic1","harvested_metabolic2","harvested_metabolic3",
                   "total_fw_biomass_initial", "total_fw_biomass_harvest")
    results = rbind.data.frame(results, res)


  }
}

names(results) = c("fw_id","scenario","ext_pristine","log_max_species_BM","log_harvested_BM1", "log_harvested_BM2", "log_harvested_BM3",
                   "mean_link_dist_harvested","max_TP_in_FW","mean_TP_in_FW","module_of_max_TP_in_FW",
                   "num_species_before_harvest", "num_species_after_harvest",
                   "persistence", "rel_persistence","mean_biom_rel_change","mean_biom_rel_change_harvested",
                   "mean_biom_rel_change_not_harvested","fw_relative_biom_change","fw_rel_biom_change_not_harvested",
                   "fw_total_biom_change_not_harvested","num_harvested_modules",
                   "module_of_harvested1","module_of_harvested2","module_of_harvested3",
                   "max_TP_in_harvsp1_module","max_TP_in_harvsp2_module","max_TP_in_harvsp3_module",
                   "harvested_TP1", "harvested_TP2","harvested_TP3","std_dev_harv_TP",
                   "max_TP_harvested","min_TP_harvested",
                   "harvested_extinctions","num_extinct_fisheries",
                   "harvested_initial_biom1","harvested_initial_biom2","harvested_initial_biom3",
                   "harvested_biom1", "harvested_biom2", "harvested_biom3",
                   "harvested_biomass_evenness",
                   "fisheries_biom1", "fisheries_biom2", "fisheries_biom3",
                   "fishery_evenness","fishery_total","fisheries_catch1","fisheries_catch2",
                   "fisheries_catch3","fisheries_catch_total","fisheries_profit1","fisheries_profit2",
                   "fisheries_profit3","fisheries_profit_total","fisheries_cost1","fisheries_cost2",
                   "fisheries_cost3","fisheries_cost_total","fisheries_revenue1","fisheries_revenue2",
                   "fisheries_revenue3","fisheries_revenue_total",
                   "fisheries_fish_price1","fisheries_fish_price2",
                   "fisheries_fish_price3","fisheries_fish_price_total",
                   "harvested_metabolic1","harvested_metabolic2","harvested_metabolic3",
                   "total_fw_biomass_initial", "total_fw_biomass_harvest")

fwrite(results,file = "~/Project 2 3 fish.csv")

results <- read.csv("~Project 2 3 fish.csv")

results$scenario <- factor(results$scenario, levels = c("random","productivity","prices","similar","balanced","distance"))

results = results%>%
  mutate(scenario = recode(scenario, "random" = "Random", "productivity" = "Productivity", "prices" = "Prices",
                           "similar" = "Similar", "balanced" = "Trophically-Balanced", "distance" = "Distanced"))

results$mean_TP_harvested = rowMeans(cbind.data.frame(as.numeric(results$harvested_TP1),
                                                      as.numeric(results$harvested_TP2),
                                                      as.numeric(results$harvested_TP3)))

results$surviving_fisheries = 3 - results$num_extinct_fisheries

results = results %>%
  left_join(
    results %>%
      select(scenario, surviving_fisheries) %>%
      group_by(scenario, surviving_fisheries) %>%
      tally(name = "tally_surviving_fisheries") %>%
      ungroup(),
    by = c("scenario", "surviving_fisheries")
  )

results = results %>%
  left_join(
    results %>%
      select(scenario, surviving_fisheries,tally_surviving_fisheries) %>%
      group_by(scenario) %>%
      tally(name = "total_fisheries") %>%
      ungroup(),
    by = c("scenario"))

 
results$log_fw_rel_biom_change_not_harvested = log10(results$fw_rel_biom_change_not_harvested+1)
results$log_fisheries_catch_total = log10(results$fisheries_catch_total+1)

results$fraction_sustained_fisheries = results$tally_surviving_fisheries / results$total_fisheries

# checking the impact of having the middle species be trophically closer to species 1 vs species 3 

results$TP_diff_12 = results$harvested_TP1 - results$harvested_TP2
results$TP_diff_23 = results$harvested_TP2 - results$harvested_TP3
results$TP_diff_13 = results$harvested_TP1 - results$harvested_TP3

results$sp2_test = NA
results$sp2_test[abs(results$TP_diff_12) >= abs(results$TP_diff_23)] = "Top"
results$sp2_test[abs(results$TP_diff_12) < abs(results$TP_diff_23)] = "Bottom"

# creating the self-scaled indicators
# persistence

results$rel_persistence_self_scale =  min(results$rel_persistence)+
  (results$rel_persistence - min(results$rel_persistence))*(max(results$rel_persistence) - min(results$rel_persistence))/
  (max(results$rel_persistence) - min(results$rel_persistence))

# biomass change
results$fw_rel_biom_change_not_harvested_self_scale =  min(results$fw_rel_biom_change_not_harvested) +
  (results$fw_rel_biom_change_not_harvested - min(results$fw_rel_biom_change_not_harvested))*(max(results$fw_rel_biom_change_not_harvested) - min(results$fw_rel_biom_change_not_harvested))/
  (max(results$fw_rel_biom_change_not_harvested) - min(results$fw_rel_biom_change_not_harvested))

# revenue
results$fisheries_revenue_total_self_scale =  min(results$fisheries_revenue_total)+
  (results$fisheries_revenue_total - min(results$fisheries_revenue_total))*(max(results$fisheries_revenue_total) - min(results$fisheries_revenue_total))/
  (max(results$fisheries_revenue_total) - min(results$fisheries_revenue_total))

# catch
results$fisheries_catch_total_self_scale = min(results$fisheries_catch_total) + 
  (results$fisheries_catch_total - min(results$fisheries_catch_total))*(max(results$fisheries_catch_total) - min(results$fisheries_catch_total))/
  (max(results$fisheries_catch_total) - min(results$fisheries_catch_total))

# surviving fisheries
results$surviving_fisheries_self_scale = min(results$surviving_fisheries) + 
  (results$surviving_fisheries - min(results$surviving_fisheries))*(max(results$surviving_fisheries) - min(results$surviving_fisheries))/
  (max(results$surviving_fisheries) - min(results$surviving_fisheries))

# overall effect indicator
results$mean_scaled_indicator = apply(cbind(results$rel_persistence_self_scale,
                                            results$fw_rel_biom_change_not_harvested_self_scale,
                                            results$fisheries_revenue_total_self_scale,
                                            results$fisheries_catch_total_self_scale,
                                            results$surviving_fisheries_self_scale), 1, mean)

# puts columns in alphabetical order
results = results %>% select(sort(names(results)))

