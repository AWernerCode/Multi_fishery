# This folder corresponds to code use for the paper:
# "Maintaining ecological stability for the sustainable economic yield of multispecies fisheries in complex food webs"
#
# You need the following Julia packages: JLD2, Roots, DataFrames, Distributions, DifferentialEquations, Random, Sundials, StatsBase, LightGraphs
#
# To generate food webs and run simulations, you use 'Werner_et_al_2025_Generating_and_running_food_webs.jl' and adapt pathnames
# This was designed to run on a high performance cluster
# 
# You need the following files:
# Werner_et_al_2025_functional_response.jl
# Werner_et_al_2025_function_set-up.jl
# Werner_et_al_2025_parameters.jl
# Werner_et_al_2025_vectors_and_biomass.jl
# 
# If you change the number of fisheries, you need to change this number in:
# Werner_et_al_2025_Generating_and_running_food_webs.jl - line 21
#
# Folder contents

├── Werner_et_al_2025                  
│    ├── Code
│         ├── generation ----------------------------	# used to set up and run simulations
│            ├── Werner_et_al_2025_function_set-up.jl ------	# functions called by 'Werner_et_al_2025_Generating_and_running_food_webs.jl'
│            ├── Function set-up InV fisheries.jl --- 	# takes parameters from 'Werner_et_al_2025_vectors_and_biomass.jl'
│            |---------------------------------------- 	# to create a unique food web structure
│            ├── Werner_et_al_2025_Generating_and_running_food_webs.jl -------	# this run and calls all other files in this folder
│            ├── Werner_et_al_2025_parameters.jl -------	# non-changing parameters for all food webs
│            ├── Werner_et_al_2025_vectors_and_biomass.jl -	# generates unique parameters per food web 
│       ├── extraction ------------------------------	# used after running simulations to extract data for processing in R
│            ├── extracting_data_for_R_file.jl ------	# need to specify number of fisheries and harvest scenario
│            ├── extracting_food_web_links.jl	------	# need to specify number of fisheries
│            ├── SI ---------------------------------	# 
│            	├── CV_extract.jl --------------------------------	# Used to calculate the coefficient of variation - SI 2  
│            	├── interaction strength.jl-----------------------	# Used to calculate the interaction strengths - SI 12
│       ├── dataset_and_images
│            	├── Dataset_for_figures.R -----------------------	# Used to calculate the interaction strengths - SI 12
│            	├── Figures_for_paper.R -----------------------	# Used to calculate the interaction strengths - SI 12
