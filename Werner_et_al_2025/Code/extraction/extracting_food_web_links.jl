# how many fish?
# 2,3,4,5
fish = 3

path = "saved food webs\\$fish fish\\6 scenarios"

using JLD2, CSV, DataFrames, DelimitedFiles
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

# select all files of each scenarios including 'pristine'
# this is to check if the correct number of files are found for each scenario

# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "pristine"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "random"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "similar"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "balanced"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "distance"]

# select parameters:

file_tmp = file[map(x -> split(x, "\\")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1] |> x -> !(x in ["balanced", "similar", "distance", "random",
 "pristine", "productivity","prices"]), file)]

# extract simulation ID for all scenarios:

simID = map(x -> split(x, "\\")[end] |> x -> split(x)[7] |> x -> split(x, ".")[1], file_tmp) # after 6th element
simID = unique(map(x -> split(x, "\\")[end] |> x -> split(x)[7] |> x -> split(x, ".")[1], file_tmp))

for i in 1:length(simID)
	temp_simID = simID[i]

	@load "saved food webs/$fish fish/6 scenarios/100 animal food web $fish FISH $temp_simID.jld2"  q_one c ηpred ηprey K bm L foodWeb b h X ω e r S N v bioS trophic_level trophic_position num_nutrient num_plant num_animal num_vertebrate num_invertebrate index_food_web index_vessel index_clearance # load initial parameters of saved food web
	foodWeb = foodWeb[3:end,3:end]
	foodWeb = DataFrame(foodWeb, :auto)
	CSV.write("Links in food web 100 $fish fish $temp_simID.csv", foodWeb)
end
