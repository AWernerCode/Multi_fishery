# Werner_et_al_2025_parameters.jl

###############################################################
##### Definition of global parameters #########################
###############################################################

    # Used to generate L, foodWeb, bm
# Optimal consumer-resource body-mass ratio
const Ropt = 100.0
# Ricker function width
const γ = 2.0
# Number of nutrients
const num_nutrient = 2
# Number of plant species
const num_plant = 30
# Number of animal species
const num_animal = 100
# Number of vertebrate species
const num_vertebrate = round(Int, (num_animal*(1/3)))
# Number of invertebrate species
const num_invertebrate = round(Int, (num_animal*(2/3)))
# Number of vessel 'species'
const num_vessel_types = 3
# Number of clearance types
const num_clearance_types = num_vessel_types

const index_food_web = num_nutrient+num_plant+num_animal
const index_vessel = num_nutrient+num_plant+num_animal+1
const index_clearance = num_nutrient+num_plant+num_animal+num_vessel_types+1
const index_extinction_parameter = num_nutrient+num_plant+num_animal+num_vessel_types+num_clearance_types
# Assigning length for callbacks
const size_callback_pristine = zeros(num_plant+num_animal)
const size_callback_fishing = zeros(num_plant+num_animal+num_vessel_types+num_clearance_types+num_clearance_types)

const non_species = num_nutrient+num_vessel_types+num_clearance_types
# const living_things = (num_nutrient+num_plant+1:num_nutrient+num_plant+num_animal)

# const index_animal = zeros(num_animal)
const index_plant = zeros(num_plant) # is used
const index_plant_animal = zeros(num_plant+num_animal)
const index_fw_size = zeros(num_nutrient+num_plant+num_animal)
    # used in Handling Time (h)
# scaling constant
const h0 = 0.4

    # used in calculating the change in biomass of Animal or Plant
    # NOTE called conversion efficiency in Schneider et al., 2016
# assimilation efficiency herbivore
const ae_P = 0.545 # NOTE From Lang et al., 2017 ORIGINAL value 0.45 from Schneider et al., 2016
# assimilation efficiency carnivore
const ae_A = 0.906 # NOTE From Lang et al., 2017 ORIGINAL value  0.85 from Schneider et al., 2016
# metabolic rate scaling constant of a plant (scaling coefficient, or intercept)
const x_P = 0.138 # ORIGINAL value 0.138 from Schneider et al., 2016
# metabolic rate scaling constant of vertebrate (fish) (scaling coefficient, or intercept)
const x_V = 0.88  # NOTE ORIGINAL value 0.314 from Schneider  Bland et al., 2019
# metabolic rate scaling constant of an invertebrate (scaling coefficient, or intercept)
const x_InV = 0.314  # NOTE ORIGINAL value 0.314 from Schneider, Bland et al., 2019

    #used in calculating the change in nutrient concentration
# Global nutrient turnover rate (rate of replenishment)
const D = 0.25 # Original

    # Used in harvest or exploitation

# maximum fish a vessel can catch (g/s) -
# const catch_max = 23.0 # Ayunda et al., 2018, listed as 5 gross tonnes capacity, with fishing trips 2.5 days = 23 g/s
const catch_max = 200.0 # Ayunda et al., 2018, listed as 5 gross tonnes capacity, with fishing trips 2.5 days = 23 g/s

# Economic flexibility - how quickly boat density changes per euro of net loss or gain
const μ = 0.01 # Glaum et al., 2019 - unpublish = 1 (g*m-2 €-1)
# Average speed of vessel (m/s)
const V_speed = 1.5 # (FAO, 1980) NOTE original 1.5 m/s = 5.6 km/hr towing speed

# width of the fishing net (m)
# const fish_net = 3.0 # (FAO, 1980) 3.0 m
const fish_net = 15.0 # (FAO, 1980) 3.0 m # scaled down for 23 g/s conversion

# gear used in fishing (m^2/s)
const gear = V_speed * fish_net

# fraction of day spent on fishing activities
# const fish_hour = 0.58 # (ILO, 2004) 14 hours/24 hours
const fish_hour = 0.9 # (ILO, 2004) 14 hours/24 hours

# part of fish_hour spent actively fishing (i.e. not travelling to/from fishing areas)
# const fish_active = 0.5
const fish_active = 0.9

# maximum fraction of days spent fishing
const fish_day_max = 0.69 # non-Chinese, 0.62 Chinese (Guiet et al., 2019) 250.5 days/365 days, 227 days/365 days
# minimum fraction of days spent fishing
const fish_day_min = 0.40 # 12*12 = 144 (FAO, 2001) 144/365
# maximum clearance rate of a vessel (m2*s-1)
const clearance_max = gear*fish_hour*fish_active*fish_day_max
# minimum clearance rate of a vessel (m2*s-1)
const clearance_min = gear*fish_hour*fish_active*fish_day_min
# half saturation density of the vessel (g*m-2)
const b0V = 16.0 # 0.5
# constant elasticity of demand
const elasticity = -1.15 # Costello et al., 2016
# fish price coefficient, the price when only 1 gram of fish harvested (€*g-1) mean average from (SEAFDEC, 2015) Indonesia
const γ_fish = 0.00129 #0.00129
# How cost scales in relation to an increased or decreased  rate
const clearance_cost_scale = 0.07 # NOTE Guessing (€*m-2)
# cost of maintaining a vessel ready to leave port

# const maintenance = 0.00009 # (€*s-1) (FAO, 2001) techno-economic performance, using an Indian 13m boat
const maintenance = 0.06

# Power-law relationship scaling exponent for vessel clearance
const β_V = 2.0
