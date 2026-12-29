# Werner_et_al_2025_Generating_and_running_food_webs.jl

using JLD2, Roots, DataFrames, Distributions, DifferentialEquations, Random, Sundials, StatsBase, LightGraphs

include("Werner_et_al_2025_parameters.jl")
include("Werner_et_al_2025_function_set-up.jl")
include("Werner_et_al_2025_functional_response.jl")
include("Werner_et_al_2025_vectors_and_biomass.jl") # comment out if using loaded data

tmin = 0.0
tmax = 3153600000.0 # 100 years
tspan = (tmin,tmax)

replicate = join(ARGS[1:2], "-")
output_dir = ARGS[3]
file_name_parameters = "$output_dir/$num_animal animal food web $num_vessel_types FISH $replicate.jld2" 

target_species = 0 # Does harvesting take place? 0 is no, 1 is yes
const clearance_V_type = 4 # does not matter which clearance as long as the target species is 0

function generating_pristine(Ropt,γ,num_nutrient,num_plant,num_animal,num_vertebrate,num_invertebrate,num_vessel_types,index_food_web,index_vessel,index_clearance,index_extinction_parameter,size_callback_pristine,h0,ae_P,ae_A,x_P,x_V,x_InV,D)

    function condition(out, bioS, t, integrator)
        # extinction threshold for species
        out[1:(num_plant+num_animal)] .= bioS[(num_nutrient+1):(index_vessel-1)] .- 1e-6
    end

    function affect!(integrator, event_idx)
        integrator.p[1][event_idx+num_nutrient] = 0.0
        integrator.u[event_idx+num_nutrient] = 0.0
    end

    let num_extinct_base_vert = deepcopy(num_vertebrate)
        while (num_extinct_base_vert > (num_vertebrate * 0.25))
            extinction_parameter = ones(index_extinction_parameter)
            q_one, c, ηpred, ηprey, K, bm, L, foodWeb, b, h, X, ω, e, r, S, N, v, bioS, trophic_level, trophic_position = create_vec_parameter(Ropt, γ, num_nutrient, num_plant, num_animal,num_invertebrate,num_vertebrate, x_P, x_InV, x_V,h0,num_vessel_types,clearance_max,β_V,b0V,clearance_min, clearance_V_type)
            # run a pristine scenario = no harvest
            extinction_cb = VectorContinuousCallback(condition,affect!,length(size_callback_pristine),save_positions=(false,false))

            p = (extinction_parameter, D, S, K, v, r, X, num_nutrient, num_plant, num_animal, num_vessel_types, bm, foodWeb, b, q_one, ω, c, h, e, target_species, catch_max, b0V, μ, elasticity, clearance_V_type)

            no_fishing_prob = ODEProblem(dBdT,bioS,tspan,p)
            no_fishing_sol = solve(no_fishing_prob, CVODE_BDF(), abstol=1e-6,reltol=1e-3, callback = extinction_cb)
            num_extinct_base_vert = sum(no_fishing_sol.u[end][(num_nutrient+num_plant+num_invertebrate+1):index_food_web] .<= 0.0)

            @save file_name_parameters q_one c ηpred ηprey K bm L foodWeb b h X ω e r S N v bioS trophic_level trophic_position num_nutrient num_plant num_animal num_vertebrate num_invertebrate index_food_web index_vessel index_clearance
        end
    end

    @load file_name_parameters q_one c ηpred ηprey K bm L foodWeb b h X ω e r S N v bioS trophic_level trophic_position num_nutrient num_plant num_animal num_vertebrate num_invertebrate index_food_web index_vessel index_clearance

    extinction_cb = VectorContinuousCallback(condition,affect!,length(size_callback_pristine),save_positions=(false,false))
    extinction_parameter = ones(index_extinction_parameter)

    p = (extinction_parameter, D, S, K, v, r, X, num_nutrient, num_plant, num_animal, num_vessel_types, bm, foodWeb, b, q_one, ω, c, h, e, target_species, catch_max, b0V, μ, elasticity, clearance_V_type)
    no_fishing_prob = ODEProblem(dBdT,bioS,tspan,p)
    # We want to calculate steps
    no_fishing_sol = solve(no_fishing_prob, CVODE_BDF(), abstol=1e-6, reltol=1e-3, callback=extinction_cb)
    # no_fishing_sol = solve(no_fishing_prob, CVODE_BDF(), abstol=1e-6,reltol=1e-3, callback = extinction_cb)

    one_foodweb_pristine::Matrix{Float64} = hcat(no_fishing_sol.u...)'
    # if there is no saving callback
    extinct_pristine::Int64 = (sum(no_fishing_sol.u[end][num_nutrient+1:(index_vessel-1)] .<= 0.0))
    extinct_pristine_1::Vector{Int64} = fill(extinct_pristine,length((num_nutrient+num_plant+1):index_food_web))
    bioS_short::Vector{Float64} = no_fishing_sol.u[end][1:(index_vessel-1)] #used to calculate prey biomass
    prey_biomass = zeros(length((num_nutrient+num_plant+1):index_food_web))
    num_target_prey = zeros(length((num_nutrient+num_plant+1):index_food_web))
    pred_biomass = zeros(length((num_nutrient+num_plant+1):index_food_web))
    num_target_pred = zeros(length((num_nutrient+num_plant+1):index_food_web))

    for (j, i) in enumerate((num_nutrient+num_plant+1):index_food_web)
        prey_biomass[j] = sum(bioS_short[foodWeb[:,i] .> 0.0]) #used to calculate prey biomass
        num_target_prey[j] = convert(Float64,(sum(foodWeb[:,i] .> 0.0)))
        pred_biomass[j] = sum(bioS_short[foodWeb[i,:] .> 0.0]) #used to calculate pred biomass
        num_target_pred[j] = convert(Float64,(sum((foodWeb[i,:]) .> 0.0)))
    end
    fw_extra::Matrix{Float64} = hcat(prey_biomass,num_target_prey,pred_biomass,num_target_pred,extinct_pristine_1)

    one_foodweb_pristine_end::Vector{AbstractMatrix{Float64}} = [fw_extra, one_foodweb_pristine]
    pristine_prey_pred_info::Matrix{Float64} = one_foodweb_pristine_end[1] # prey_biomass,num_target_prey,pred_biomass,num_target_pred,extinct_pristine_1
    one_foodweb_pristine_result = one_foodweb_pristine_end[2] # biomass at end of pristine
    bioS_pristine_end::Vector{Float64} = one_foodweb_pristine_end[2][end,1:end]
    bioS_pristine_end_info::Matrix{Float64} = [bioS_pristine_end[(num_nutrient+num_plant+1):index_food_web] pristine_prey_pred_info]

	file_name_pristine = "$output_dir/$num_animal animal food web $num_vessel_types FISH $replicate pristine.jld2"

    @save file_name_pristine extinction_parameter one_foodweb_pristine_result bioS_pristine_end bioS_pristine_end_info
end

generating_pristine(Ropt,γ,num_nutrient,num_plant,num_animal,num_vertebrate,num_invertebrate,num_vessel_types,index_food_web,index_vessel,index_clearance,index_extinction_parameter,size_callback_pristine,h0,ae_P,ae_A,x_P,x_V,x_InV,D)

###############################
# Initializing simulation run #
###############################

target_species = 1 # does harvesting take place? 0 is no, 1 is yes

function running_harvest_simulations()
	for i = 1:6
		# loading food web parameters
		@load "$output_dir/100 animal food web $num_vessel_types FISH $replicate.jld2" q_one c ηpred ηprey K bm L foodWeb b h X ω e r S N v bioS trophic_level trophic_position num_nutrient num_plant num_animal num_vertebrate num_invertebrate index_food_web index_vessel index_clearance # load initial parameters of saved food web
		# loading pristine food web biomasses
		@load "$output_dir/100 animal food web $num_vessel_types FISH $replicate pristine.jld2" extinction_parameter one_foodweb_pristine_result bioS_pristine_end bioS_pristine_end_info # load bioS end values of pristine

		harvesting_scenario = i
		# 1 - random
		# 2 - similar trophic position
		# 3 - balanced harvesting
		# 4 - greatest distance between species
		# 5 - species with the highest productivity
		# 6 - species with the highest weighted fish price

		function choosing_scenario_name(harvesting_scenario)
			if harvesting_scenario === 1
				harvesting_scenario_name = "random"
			elseif harvesting_scenario === 2
				harvesting_scenario_name = "similar"
			elseif harvesting_scenario === 3
				harvesting_scenario_name = "balanced"
            elseif harvesting_scenario === 4
				harvesting_scenario_name = "distance"
            elseif harvesting_scenario === 5
				harvesting_scenario_name = "productivity"
			else
				harvesting_scenario_name = "prices"
			end
		end

		scenario_name = choosing_scenario_name(harvesting_scenario)

		################################
		# Selecting species to harvest #
		################################

		animal_species_ID = collect(num_nutrient+num_plant+1:num_nutrient+num_plant+num_animal)

		function choosing_harvested_species(animal_species_ID,num_nutrient,num_plant,num_animal,harvesting_scenario)
			let chosen_animal_species = ones(num_vessel_types)
				if harvesting_scenario === 1 # random selection
					harvesting_range = num_animal
					chosen_animal_species = StatsBase.sample(animal_species_ID[1:harvesting_range], num_vessel_types; replace=false)
					while (0.0 in bioS_pristine_end[chosen_animal_species])
						chosen_animal_species = StatsBase.sample(animal_species_ID[1:harvesting_range], num_vessel_types; replace=false)
					end
					chosen_animal_species = sort(chosen_animal_species)
					return Int.(chosen_animal_species)

				elseif harvesting_scenario === 2 # similar trophic position
					trophic_position_range= rand(1:4)
					if trophic_position_range === 1
						harvesting_range = findall(x -> 2.0 .<= x .<= 3.0, trophic_position[animal_species_ID])
					elseif trophic_position_range === 2
						harvesting_range = findall(x -> 3.0 .<= x .<= 4.0, trophic_position[animal_species_ID])
					elseif trophic_position_range === 3
						harvesting_range = findall(x -> 4.0 .<= x .<= 5.0, trophic_position[animal_species_ID])
					else
						harvesting_range = findall(x -> 5.0 .<= x .<= 6.0, trophic_position[animal_species_ID])
					end

					while sum(bioS_pristine_end[harvesting_range] .> 0.0) < num_vessel_types
						trophic_position_range = rand(1:4)
						if trophic_position_range === 1
							harvesting_range = findall(x -> 2.0 .<= x .<= 3.0, trophic_position[animal_species_ID])
						elseif trophic_position_range === 2
							harvesting_range = findall(x -> 3.0 .<= x .<= 4.0, trophic_position[animal_species_ID])
						elseif trophic_position_range === 3
							harvesting_range = findall(x -> 4.0 .<= x .<= 5.0, trophic_position[animal_species_ID])
						else
							harvesting_range = findall(x -> 5.0 .<= x .<= 6.0, trophic_position[animal_species_ID])
						end
					end
					chosen_animal_species = StatsBase.sample(animal_species_ID[harvesting_range], num_vessel_types; replace=false)
					while (0.0 in bioS_pristine_end[chosen_animal_species])
						chosen_animal_species = StatsBase.sample(animal_species_ID[harvesting_range], num_vessel_types; replace=false)
					end
					chosen_animal_species = sort(chosen_animal_species)
					return Int.(chosen_animal_species)

				elseif harvesting_scenario === 3 # balanced harvesting
					chosen_animal = zeros(num_vessel_types)
					balanced_division = round(num_animal/num_vessel_types ;digits=0)
					for i = 1:num_vessel_types
						if i === num_vessel_types
							chosen_animal[i] = rand((animal_species_ID[Int((i-1)*balanced_division+1):end]),1)[1]
						else
							chosen_animal[i] = rand((animal_species_ID[Int((i-1)*balanced_division+1):Int(i*balanced_division)]),1)[1]
						end
					end
					chosen_animal_species = sort(chosen_animal)
					while (0.0 in bioS_pristine_end[Int.(chosen_animal_species)])
						for i = 1:num_vessel_types
							if i === num_vessel_types
								chosen_animal[i] = rand((animal_species_ID[Int((i-1)*balanced_division+1):end]),1)[1]
							else
								chosen_animal[i] = rand((animal_species_ID[Int((i-1)*balanced_division+1):Int(i*balanced_division)]),1)[1]
							end
						end
						chosen_animal_species = chosen_animal
					end
					chosen_animal_species = sort(chosen_animal)
					#add nutrients and plants back into food web
					return Int.(chosen_animal_species)

				elseif harvesting_scenario === 4 #furthest distance
					foodWeb2 = foodWeb[(num_nutrient+num_plant+1):end,(num_nutrient+num_plant+1):end]
					link_distance_graph = DiGraph(foodWeb2)
					LD_graph2 = SimpleGraph(link_distance_graph) # LD is link_distance
					LD_graph2_results = floyd_warshall_shortest_paths(LD_graph2)
					LD_graph3 = LD_graph2_results.dists
					# finding harvestable species with 3 or more links
					harvesting_range = [(i,j) for i = 1:nv(LD_graph2) for j in i+1:nv(LD_graph2) if LD_graph3[i,j] >= 3]
					# randomly selecting two species farthest apart
					species_furthest_apart = getindex(harvesting_range,rand(1:length(harvesting_range)))

					chosen_animal = zeros(2)
					chosen_animal[1] = species_furthest_apart[1]
					chosen_animal[2] = species_furthest_apart[2]
					# selecting common species for species_furthest_apart
					furthest_common_species = num_vessel_types-2
					# selecting common species for species_furthest_apart
					for i = 1:(num_vessel_types-2)
						sum(LD_graph3[:,Int.(chosen_animal)],dims = 2) |>
						x -> findall(vec(x .== maximum(x))) |>
						x -> rand(x) |>
						x -> push!(chosen_animal, x)
					end
					# return chosen_animal
					chosen_animal_species = sort(chosen_animal)
					#add nutrients and plants back into food web
					chosen_animal_species .+= num_nutrient+num_plant

					while (0.0 in bioS_pristine_end[Int.(chosen_animal_species)])
						species_furthest_apart = getindex(harvesting_range,rand(1:length(harvesting_range)))
						chosen_animal = zeros(2)
						chosen_animal[1] = species_furthest_apart[1]
						chosen_animal[2] = species_furthest_apart[2]
						# selecting common species for species_furthest_apart
						furthest_common_species = num_vessel_types-2
						# selecting common species for species_furthest_apart
						for i = 1:(num_vessel_types-2)
							sum(LD_graph3[:,Int.(chosen_animal)],dims = 2) |>
							x -> findall(vec(x .== maximum(x))) |>
							x -> rand(x) |>
							x -> push!(chosen_animal, x)
						end
						chosen_animal_species = chosen_animal
						#add nutrients and plants back into food web
						chosen_animal_species .+= num_nutrient+num_plant
					end
					chosen_animal_species = sort(chosen_animal_species)
					return Int.(chosen_animal_species)
                
                elseif harvesting_scenario === 5 #most productive species
					# finding the harvestable species with highest productivity (influx - metabolism of a species)
					# at the end of the pristine
					into_vec = zeros(num_animal) # initialize output vector

					influx(bioS, num_nutrient, num_plant, num_animal, e, extinction_parameter, bm,foodWeb, b, h, ω, q_one, c, into_vec)

					# productivity is energy in minus metabolic demands
					productivity = into_vec .- (X[animal_species_ID].*bioS_pristine_end[animal_species_ID])

					chosen_animal_species = (sortperm(productivity, rev=true)[1:3]) .+ (num_nutrient+num_plant) 
					# cannot choose exinct species to harvest as extinct species have 0 productivity
					chosen_animal_species = sort(chosen_animal_species)
					return Int.(chosen_animal_species)
					
                else #most expensive fish by weight
					# calculate and select the harvestesable species with the highest fish price
					chosen_animal_species = (sortperm(γ_fish.*extinction_parameter[animal_species_ID].*(bm[animal_species_ID]./
					(mean(bm[animal_species_ID]))), rev=true)[1:3]) .+ (num_nutrient+num_plant)
					
                    chosen_animal_species = sort(chosen_animal_species)
                    return Int.(chosen_animal_species)
                end
            end
		end
		harvested_species::Vector{Int64} = choosing_harvested_species(animal_species_ID,num_nutrient,num_plant,num_animal,harvesting_scenario)
		weighted_fish_price::Vector{Float64} = γ_fish*(bm[Int.(harvested_species)]/(mean(bm[num_nutrient+num_plant+1:index_food_web])))

		####################
		# Preparing solver #
		####################

		bioS::Vector{Float64} = bioS_pristine_end # ensures pristine end is harvest scenario beginning
		pristine_extinct::Float64 = bioS_pristine_end_info[:,end][1]

		catch_F = zeros(num_vessel_types)
		catch_for_price_calculation = zeros(num_vessel_types)
		fish_price = zeros(num_vessel_types)
		revenue = zeros(num_vessel_types)
		cost_V = zeros(num_vessel_types)
		cost_F = zeros(num_vessel_types)
		profit = zeros(num_vessel_types)

		p = (extinction_parameter, D, S, K, v, r, X, num_nutrient, num_plant, num_animal, num_vessel_types, bm,
		foodWeb, b, q_one, ω, c, h, e, target_species, catch_max, b0V, μ, elasticity, clearance_V_type,harvested_species, weighted_fish_price,
		maintenance,clearance_cost_scale,gear,catch_F,catch_for_price_calculation,fish_price,revenue, cost_V,cost_F,profit)

		########################
		# extinction callback #
		########################

		function condition(out, bioS, t, integrator)
			# extinction threshold for species
			out[1:(num_plant+num_animal)] .= bioS[(num_nutrient+1):(index_vessel-1)] .- 1e-6
			# extinction threshold for vessels
			out[(num_plant+num_animal+1):(num_plant+num_animal+num_vessel_types)] .= bioS[index_vessel:(index_clearance-1)] .- 1e-10
			# keeping clearnance below maximum clearance
			out[(num_plant+num_animal+num_vessel_types+1):(num_plant+num_animal+num_vessel_types+num_clearance_types)] .= bioS[index_clearance:end] .- clearance_max
			# keeing clearance above minimum clearance
			out[(num_plant+num_animal+num_vessel_types+num_clearance_types+1):(num_plant+num_animal+num_vessel_types+num_clearance_types+num_clearance_types)] .= bioS[index_clearance:end] .- clearance_min
		end

		function affect!(integrator, event_idx)
			# extinction threshold for species
			if event_idx in 1:(num_plant+num_animal)
				integrator.p[1][event_idx+num_nutrient] = 0.0 # need to add nutrients and out together, to get correct bioS index
				integrator.u[event_idx+num_nutrient] = 0.0
				# extinction threshold for vessels
			elseif event_idx in (num_plant+num_animal+1):(num_plant+num_animal+num_vessel_types)
				integrator.p[1][event_idx+num_nutrient] = 0.0
				integrator.u[event_idx+num_nutrient] = 0.0
				# keeping clearnance below maximum clearance
			elseif event_idx in (num_plant+num_animal+num_vessel_types+1):(num_plant+num_animal+num_vessel_types+num_clearance_types)
				integrator.u[event_idx+num_nutrient] = clearance_max - 1e-6
				# keeping clearance above minimum clearance
			else
				integrator.u[event_idx+num_nutrient] = clearance_min + 1e-6
			end
		end

		###################
		# Saving callback #
		###################

		function saving_func(bioS,t,integrator)

			ind_clear = index_clearance:(index_clearance+(num_vessel_types-1))
			ind_vessel = index_vessel:(index_vessel+(num_vessel_types-1))

			catch_F = @. (catch_max*bioS[Int.(harvested_species)]/(catch_max/bioS[ind_clear]+bioS[Int.(harvested_species)]))*bioS[ind_vessel]*extinction_parameter[ind_vessel]
			catch_for_price_calculation = deepcopy(catch_F)
			catch_for_price_calculation[catch_for_price_calculation .<1e-6] .= 1e-6
			fish_price = @. (catch_for_price_calculation/weighted_fish_price)^(1.0/elasticity)
			revenue = fish_price.*catch_F

			cost_V = @. maintenance+clearance_cost_scale*(bioS[ind_clear]*1.0/gear) # removes clearance cost associated with gear
			cost_F = @. cost_V*bioS[ind_vessel]*extinction_parameter[ind_vessel]

			profit = @. revenue - cost_F

			# used to calculate summed prey or predator biomass
			# removed nutrients, vessels, and clearances from
			bioS_short = bioS[(1+num_nutrient):(index_vessel-1)] #used to calculate prey biomass
			foodWeb_short = foodWeb[(1+num_nutrient):end,(1+num_nutrient):end]#
			harvested_species_short = harvested_species .- num_nutrient
			# for more than one harvested species
			prey_biomass = map(x -> sum(bioS_short[vec(foodWeb_short[:,x] .> 0.0)]), harvested_species_short)
			pred_biomass = map(x -> sum(bioS_short[vec(foodWeb_short[x,:] .> 0.0)]), harvested_species_short)
			ext_vessel = [sum(bioS[(index_vessel):(index_vessel+(num_vessel_types-1))] .<= 0.0)]
			body_mass = bm[Int.(harvested_species)]
			tp = trophic_position[Int.(harvested_species)]
			return [hcat(harvested_species, catch_F, fish_price, cost_F, profit, prey_biomass, pred_biomass, body_mass, tp)...]

		end

		saved_values = SavedValues(Float64, Vector{Float64}) # first Float64 is for time, rest are for # interested variables

		# using same time steps as solver
		cb_save = SavingCallback(saving_func, saved_values, saveat=Vector{eltype(saved_values.t)}()) #saves at same tstep as solver
		extinction_cb = VectorContinuousCallback(condition,affect!,length(size_callback_fishing),save_positions=(false,false))
		cb_set = CallbackSet(extinction_cb,cb_save)

		##################
		# running solver #
		##################

		fishing_prob = ODEProblem(dBdT,bioS,tspan,p)
		# We want to calculate steps
		# fishing_sol = solve(fishing_prob, CVODE_BDF(), abstol=1e-6,reltol=1e-3, callback=cb_set)
		fishing_sol = solve(fishing_prob, CVODE_BDF(), abstol=1e-6,reltol=1e-3, callback=cb_set)

		###########################################################################
		# creating dataframe with time, solver output, and saving callback values #
		###########################################################################

		results_one_foodweb = [fishing_sol.t hcat(fishing_sol.u...)']
		df_results_one_foodweb = DataFrame(results_one_foodweb,:auto)
		# remove duplicates in both (I think)
		results_one_foodweb2 = Matrix(unique(DataFrame(df_results_one_foodweb), 1))
		save_one_foodweb2 = Matrix(unique(DataFrame(hcat(saved_values.t, hcat(saved_values.saveval...)'), :auto)))

		##################
		# Saving Results #
		##################

		if size(results_one_foodweb2)[1] == size(save_one_foodweb2)[1]
			results_one_foodweb3 = [results_one_foodweb2 save_one_foodweb2[:, 2:end]]

			file_name_high = "$output_dir/$num_animal animal food web $num_vessel_types FISH $replicate cl 4 high pristine InV fisheries $scenario_name.jld2"

			@save file_name_high results_one_foodweb3

		else
			file_name_high_web = "$output_dir/$num_animal animal food web $num_vessel_types FISH $replicate cl 4 high pristine InV fisheries $scenario_name-sol only.jld2"

			file_name_high_save = "$output_dir/$num_animal animal food web $num_vessel_types FISH $replicate cl 4 high pristine InV fisheries $scenario_name-save only.jld2"

			@save file_name_high_web results_one_foodweb2
			@save file_name_high_save save_one_foodweb2
		end
	end
end

running_harvest_simulations()
