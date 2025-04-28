using JLD2, CSV, DataFrames, DelimitedFiles

# how many fish?
# 2,3,4,5
fish = 3

harvesting_scenario = 1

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
C:\Users\AWerner\Desktop\Julia WD\phd-julia-code\Project 2\Werner_et_al_2025\Code\generation
scenario_name = choosing_scenario_name(harvesting_scenario)

include("Werner_et_al_2025\\Code\\generation\\Werner_et_al_2025_parameters.jl")
include("Werner_et_al_2025\\Code\\generation\\Werner_et_al_2025_function_set-up.jl")
include("Werner_et_al_2025\\Code\\generation\\Werner_et_al_2025_functional_response.jl")

path = "saved food webs\\$fish fish\\6 scenarios"

#reads everything in folder
file = String[]

for (root, dirs, files) in walkdir(path)
	global file

	for i in files
		if split(i, ".")[end] == "jld2"
			push!(file, joinpath(root, i))
		end
	end
end

# select parameters:

file_tmp = file[map(x -> split(x, "\\")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1] |> x -> !(x in ["balanced", "similar", "distance", "random", "pristine",
 "productivity","prices"]), file)]
# extract simulation ID for all scenarios:

simID = map(x -> split(x, "\\")[end] |> x -> split(x)[7] |> x -> split(x, ".")[1], file_tmp) # after 6th element
simID = unique(map(x -> split(x, "\\")[end] |> x -> split(x)[7] |> x -> split(x, ".")[1], file_tmp))

# pre-allocate Array
if fish == 1
	output = Array{Float64,2}(undef,1,30)
elseif fish == 2
	output = Array{Float64,2}(undef,1,47)
elseif fish == 3
	output = Array{Float64,2}(undef,1,3)
elseif fish == 4
	output = Array{Float64,2}(undef,1,81)
else
	output = Array{Float64,2}(undef,1,98)
end

for i in 1:length(simID)
# for i in 1:1

	temp_simID = simID[i]

	@load "saved food webs/$fish fish/6 scenarios/100 animal food web $fish FISH $temp_simID pristine.jld2" extinction_parameter one_foodweb_pristine_result bioS_pristine_end bioS_pristine_end_info # load bioS end values of pristine
	@load "saved food webs/$fish fish/6 scenarios/100 animal food web $fish FISH $temp_simID.jld2" q_one c ηpred ηprey K bm L foodWeb b h X ω e r S N v bioS trophic_level trophic_position num_nutrient num_plant num_animal num_vertebrate num_invertebrate index_food_web index_vessel index_clearance # load initial parameters of saved food web


    into_vec = zeros(num_animal) # initialize output vector

    influx(bioS, num_nutrient, num_plant, num_animal, e, extinction_parameter, bm,foodWeb, b, h, ω, q_one, c, into_vec)
	food_web_ID = fill(temp_simID,num_animal)

    output2 = hcat(into_vec, trophic_position[num_nutrient+num_plant+1:index_food_web], food_web_ID)

    output = vcat(output,output2)
	output = DataFrame(output, :auto)
  
	CSV.write("Project 2 $fish fish influx.csv", output, append=true)
end