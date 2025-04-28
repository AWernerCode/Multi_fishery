using JLD2, CSV, DataFrames, ShiftedArrays

# how many fish?
# 2, 3, 4, 5
fish = 3

path = "saved food webs\\$fish fish\\6 scenarios"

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

scenario_name = choosing_scenario_name(harvesting_scenario)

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

# # select all files of each scenarios including 'pristine'
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "pristine"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "random"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "similar"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "balanced"]
# file_tmp = file[map(x -> split(x, "/")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1], file) .== "distance"]
# select parameters:
file_tmp = file[map(x -> split(x, "\\")[end] |> y -> split(y)[end] |> y -> split(y, ".")[1] |> x -> !(x in ["balanced", "similar", "distance", "random","pristine", "productivity","prices"]), file)]

# extract simulation ID for all scenarios:
# splits at the 6th element in string
simID = map(x -> split(x, "\\")[end] |> x -> split(x)[7] |> x -> split(x, ".")[1], file_tmp)
# simID = replace.(simID, ('-'=>'_',))

#%%
# load parameters for each simulation group (pristine to distance)

# pre-allocate Array
if fish == 1
	output = Array{Float64,2}(undef,1,30)
elseif fish == 2
	output = Array{Float64,2}(undef,1,47)
elseif fish == 3
	output = Array{Float64,2}(undef,1,64)
elseif fish == 4
	output = Array{Float64,2}(undef,1,81)
else
	output = Array{Float64,2}(undef,1,98)
end

for i in 1:length(simID)

	temp_simID = simID[i]

	@load "saved food webs/$fish fish/6 scenarios/100 animal food web $fish FISH $temp_simID pristine.jld2" extinction_parameter one_foodweb_pristine_result bioS_pristine_end bioS_pristine_end_info # load bioS end values of pristine
	@load "saved food webs/$fish fish/6 scenarios/100 animal food web $fish FISH $temp_simID.jld2" q_one c ηpred ηprey K bm L foodWeb b h X ω e r S N v bioS trophic_level trophic_position num_nutrient num_plant num_animal num_vertebrate num_invertebrate index_food_web index_vessel index_clearance # load initial parameters of saved food web
	@load "saved food webs/$fish fish/6 scenarios/100 animal food web $fish FISH $temp_simID cl 4 high pristine InV fisheries $scenario_name.jld2" results_one_foodweb3

	if fish == 1
		if results_one_foodweb3[end,1] < 3153500000.0 # 3153500000.0 is the number of seconds in 100 years, this is to verify the simulations finished within time
			continue
		end
	elseif fish == 2
		if results_one_foodweb3[end,1] < 3153500000.0 || length(results_one_foodweb3[end, 138:139]) !== length(unique(results_one_foodweb3[end, 138:139]))
			continue
		end
	elseif fish == 3
		if results_one_foodweb3[end,1] < 3153500000.0 || length(results_one_foodweb3[end, 140:142]) !== length(unique(results_one_foodweb3[end, 140:142]))
			continue
		end
	elseif fish == 4
		if results_one_foodweb3[end,1] < 3153500000.0 || length(results_one_foodweb3[end, 142:145]) !== length(unique(results_one_foodweb3[end, 142:145]))
			continue
		end
	else
		if results_one_foodweb3[end,1] < 3153500000.0 || length(results_one_foodweb3[end, 144:148]) !== length(unique(results_one_foodweb3[end, 144:148]))
			continue
		end
	end

	# information from [i] pristine scenario
	bioS_pristine_end_info_1 = bioS_pristine_end_info # biomass at end of pristine # prey_biomass,num_target_prey,pred_biomass,num_target_pred,extinct_pristine_1
	one_foodweb_pristine_result_1 = one_foodweb_pristine_result[end,(num_nutrient+1):(num_nutrient+num_plant+num_animal)]
	one_foodweb_pristine_result_1 = [one_foodweb_pristine_result_1 trophic_position[3:end] bm[3:end]]

	# information from [i]harvesting scenario

	df_high_1 = results_one_foodweb3
	fw_1 = fill(temp_simID,size(results_one_foodweb3,1))
	scenario2= fill("$scenario_name",size(results_one_foodweb3,1))
	maintenance_type2 = fill("high",size(results_one_foodweb3,1)) # this is the same for all simulations
	num_animal_fill2 = fill("$num_animal",size(results_one_foodweb3,1)) # this is the same for all simulations
	df_high_1 = [results_one_foodweb3 fw_1 scenario2 maintenance_type2 num_animal_fill2]
	df_high_1 = DataFrame(df_high_1,:auto)

	# colnames is the same for all harvesting scenario
	if fish == 1
	    colnames=["time","bioS1","bioS2","bioS3","bioS4","bioS5","bioS6","bioS7","bioS8","bioS9","bioS10","bioS11","bioS12","bioS13","bioS14","bioS15","bioS16","bioS17","bioS18","bioS19","bioS20","bioS21","bioS22","bioS23","bioS24","bioS25","bioS26","bioS27","bioS28","bioS29","bioS30","bioS31","bioS32","bioS33","bioS34","bioS35","bioS36","bioS37","bioS38","bioS39","bioS40","bioS41","bioS42","bioS43","bioS44","bioS45","bioS46","bioS47","bioS48","bioS49","bioS50","bioS51","bioS52","bioS53","bioS54","bioS55","bioS56","bioS57","bioS58","bioS59","bioS60","bioS61","bioS62","bioS63","bioS64","bioS65","bioS66","bioS67","bioS68","bioS69","bioS70","bioS71","bioS72","bioS73","bioS74","bioS75","bioS76","bioS77","bioS78","bioS79","bioS80","bioS81","bioS82","bioS83","bioS84","bioS85","bioS86","bioS87","bioS88","bioS89","bioS90","bioS91","bioS92","bioS93","bioS94","bioS95","bioS96","bioS97","bioS98","bioS99","bioS100","bioS101","bioS102","bioS103","bioS104","bioS105","bioS106","bioS107","bioS108","bioS109","bioS110","bioS111","bioS112","bioS113","bioS114","bioS115","bioS116","bioS117","bioS118","bioS119","bioS120","bioS121","bioS122","bioS123","bioS124","bioS125","bioS126","bioS127","bioS128","bioS129","bioS130","bioS131","bioS132","vessel1","clearance1","target_species1", "catch1","fish_price1","cost1","profit1","prey_biomass1","pred_biomass1","targ_body_mass1","targ_troph1","food_web","scenario","maintenance_type","num_animal"]
	elseif fish == 2
		colnames=["time","bioS1","bioS2","bioS3","bioS4","bioS5","bioS6","bioS7","bioS8","bioS9","bioS10","bioS11","bioS12","bioS13","bioS14","bioS15","bioS16","bioS17","bioS18","bioS19","bioS20","bioS21","bioS22","bioS23","bioS24","bioS25","bioS26","bioS27","bioS28","bioS29","bioS30","bioS31","bioS32","bioS33","bioS34","bioS35","bioS36","bioS37","bioS38","bioS39","bioS40","bioS41","bioS42","bioS43","bioS44","bioS45","bioS46","bioS47","bioS48","bioS49","bioS50","bioS51","bioS52","bioS53","bioS54","bioS55","bioS56","bioS57","bioS58","bioS59","bioS60","bioS61","bioS62","bioS63","bioS64","bioS65","bioS66","bioS67","bioS68","bioS69","bioS70","bioS71","bioS72","bioS73","bioS74","bioS75","bioS76","bioS77","bioS78","bioS79","bioS80","bioS81","bioS82","bioS83","bioS84","bioS85","bioS86","bioS87","bioS88","bioS89","bioS90","bioS91","bioS92","bioS93","bioS94","bioS95","bioS96","bioS97","bioS98","bioS99","bioS100","bioS101","bioS102","bioS103","bioS104","bioS105","bioS106","bioS107","bioS108","bioS109","bioS110","bioS111","bioS112","bioS113","bioS114","bioS115","bioS116","bioS117","bioS118","bioS119","bioS120","bioS121","bioS122","bioS123","bioS124","bioS125","bioS126","bioS127","bioS128","bioS129","bioS130","bioS131","bioS132","vessel1","vessel2","clearance1","clearance2","target_species1","target_species2", "catch1","catch2","fish_price1","fish_price2", "cost1","cost2", "profit1","profit2","prey_biomass1","prey_biomass2", "pred_biomass1","pred_biomass2", "targ_body_mass1", "targ_body_mass2","targ_troph1","targ_troph2","food_web","scenario","maintenance_type","num_animal"]
	elseif fish == 3
		colnames=["time","bioS1","bioS2","bioS3","bioS4","bioS5","bioS6","bioS7","bioS8","bioS9","bioS10","bioS11","bioS12","bioS13","bioS14","bioS15","bioS16","bioS17","bioS18","bioS19","bioS20","bioS21","bioS22","bioS23","bioS24","bioS25","bioS26","bioS27","bioS28","bioS29","bioS30","bioS31","bioS32","bioS33","bioS34","bioS35","bioS36","bioS37","bioS38","bioS39","bioS40","bioS41","bioS42","bioS43","bioS44","bioS45","bioS46","bioS47","bioS48","bioS49","bioS50","bioS51","bioS52","bioS53","bioS54","bioS55","bioS56","bioS57","bioS58","bioS59","bioS60","bioS61","bioS62","bioS63","bioS64","bioS65","bioS66","bioS67","bioS68","bioS69","bioS70","bioS71","bioS72","bioS73","bioS74","bioS75","bioS76","bioS77","bioS78","bioS79","bioS80","bioS81","bioS82","bioS83","bioS84","bioS85","bioS86","bioS87","bioS88","bioS89","bioS90","bioS91","bioS92","bioS93","bioS94","bioS95","bioS96","bioS97","bioS98","bioS99","bioS100","bioS101","bioS102","bioS103","bioS104","bioS105","bioS106","bioS107","bioS108","bioS109","bioS110","bioS111","bioS112","bioS113","bioS114","bioS115","bioS116","bioS117","bioS118","bioS119","bioS120","bioS121","bioS122","bioS123","bioS124","bioS125","bioS126","bioS127","bioS128","bioS129","bioS130","bioS131","bioS132","vessel1","vessel2","vessel3","clearance1","clearance2","clearance3","target_species1","target_species2","target_species3", "catch1","catch2","catch3", "fish_price1","fish_price2","fish_price3", "cost1","cost2","cost3", "profit1","profit2","profit3", "prey_biomass1","prey_biomass2","prey_biomass3", "pred_biomass1","pred_biomass2","pred_biomass3", "targ_body_mass1", "targ_body_mass2","targ_body_mass3","targ_troph1","targ_troph2","targ_troph3","food_web","scenario","maintenance_type","num_animal"]
	elseif fish == 4
		colnames=["time","bioS1","bioS2","bioS3","bioS4","bioS5","bioS6","bioS7","bioS8","bioS9","bioS10","bioS11","bioS12","bioS13","bioS14","bioS15","bioS16","bioS17","bioS18","bioS19","bioS20","bioS21","bioS22","bioS23","bioS24","bioS25","bioS26","bioS27","bioS28","bioS29","bioS30","bioS31","bioS32","bioS33","bioS34","bioS35","bioS36","bioS37","bioS38","bioS39","bioS40","bioS41","bioS42","bioS43","bioS44","bioS45","bioS46","bioS47","bioS48","bioS49","bioS50","bioS51","bioS52","bioS53","bioS54","bioS55","bioS56","bioS57","bioS58","bioS59","bioS60","bioS61","bioS62","bioS63","bioS64","bioS65","bioS66","bioS67","bioS68","bioS69","bioS70","bioS71","bioS72","bioS73","bioS74","bioS75","bioS76","bioS77","bioS78","bioS79","bioS80","bioS81","bioS82","bioS83","bioS84","bioS85","bioS86","bioS87","bioS88","bioS89","bioS90","bioS91","bioS92","bioS93","bioS94","bioS95","bioS96","bioS97","bioS98","bioS99","bioS100","bioS101","bioS102","bioS103","bioS104","bioS105","bioS106","bioS107","bioS108","bioS109","bioS110","bioS111","bioS112","bioS113","bioS114","bioS115","bioS116","bioS117","bioS118","bioS119","bioS120","bioS121","bioS122","bioS123","bioS124","bioS125","bioS126","bioS127","bioS128","bioS129","bioS130","bioS131","bioS132","vessel1","vessel2","vessel3","vessel4","clearance1","clearance2","clearance3","clearance4","target_species1","target_species2","target_species3","target_species4", "catch1","catch2","catch3","catch4", "fish_price1","fish_price2","fish_price3","fish_price4","cost1","cost2","cost3","cost4", "profit1","profit2","profit3","profit4", "prey_biomass1","prey_biomass2","prey_biomass3","prey_biomass4", "pred_biomass1","pred_biomass2","pred_biomass3","pred_biomass4", "targ_body_mass1", "targ_body_mass2","targ_body_mass3","targ_body_mass4","targ_troph1","targ_troph2","targ_troph3","targ_troph4","food_web","scenario","maintenance_type","num_animal"]
	else
		colnames=["time","bioS1","bioS2","bioS3","bioS4","bioS5","bioS6","bioS7","bioS8","bioS9","bioS10","bioS11","bioS12","bioS13","bioS14","bioS15","bioS16","bioS17","bioS18","bioS19","bioS20","bioS21","bioS22","bioS23","bioS24","bioS25","bioS26","bioS27","bioS28","bioS29","bioS30","bioS31","bioS32","bioS33","bioS34","bioS35","bioS36","bioS37","bioS38","bioS39","bioS40","bioS41","bioS42","bioS43","bioS44","bioS45","bioS46","bioS47","bioS48","bioS49","bioS50","bioS51","bioS52","bioS53","bioS54","bioS55","bioS56","bioS57","bioS58","bioS59","bioS60","bioS61","bioS62","bioS63","bioS64","bioS65","bioS66","bioS67","bioS68","bioS69","bioS70","bioS71","bioS72","bioS73","bioS74","bioS75","bioS76","bioS77","bioS78","bioS79","bioS80","bioS81","bioS82","bioS83","bioS84","bioS85","bioS86","bioS87","bioS88","bioS89","bioS90","bioS91","bioS92","bioS93","bioS94","bioS95","bioS96","bioS97","bioS98","bioS99","bioS100","bioS101","bioS102","bioS103","bioS104","bioS105","bioS106","bioS107","bioS108","bioS109","bioS110","bioS111","bioS112","bioS113","bioS114","bioS115","bioS116","bioS117","bioS118","bioS119","bioS120","bioS121","bioS122","bioS123","bioS124","bioS125","bioS126","bioS127","bioS128","bioS129","bioS130","bioS131","bioS132","vessel1","vessel2","vessel3","vessel4","vessel5","clearance1","clearance2","clearance3","clearance4","clearance5","target_species1","target_species2","target_species3","target_species4","target_species5", "catch1","catch2","catch3","catch4","catch5", "fish_price1","fish_price2","fish_price3","fish_price4","fish_price5","cost1","cost2","cost3","cost4","cost5", "profit1","profit2","profit3","profit4","profit5", "prey_biomass1","prey_biomass2","prey_biomass3","prey_biomass4","prey_biomass5", "pred_biomass1","pred_biomass2","pred_biomass3","pred_biomass4","pred_biomass5", "targ_body_mass1", "targ_body_mass2","targ_body_mass3","targ_body_mass4","targ_body_mass5","targ_troph1","targ_troph2","targ_troph3","targ_troph4","targ_troph5","food_web","scenario","maintenance_type","num_animal"]
	end
	rename!(df_high_1,colnames)

	# needed to find last time step of harvesting scenario
	time_search_high_1 = findall(iszero, df_high_1[:,:time])
	ranges_high_1 = @views (:).(time_search_high_1[1:end-1], time_search_high_1[2:end] .- 1)
	asdf_1 = time_search_high_1[end]:(size(df_high_1,1))
	ranges_high_1 = [ranges_high_1...,asdf_1]

	# final results
	ranges_high_final_1 = reduce(vcat, [last(x)] for x in ranges_high_1)
	df_high_ranges_final_1 = df_high_1[ranges_high_final_1,:]

	# now to start extracting data for R

	# "biomass_pristine", "trophic", "body_mass", "species_ID" # ext_pristine
	food_web_1_1 = hcat(one_foodweb_pristine_result_1[:,1],one_foodweb_pristine_result_1[:,2],one_foodweb_pristine_result_1[:,3],[1.0:1.0:(index_food_web-2);],repeat([bioS_pristine_end_info_1[1,end]],(index_food_web-2)))

	#  # biomass harvest
	food_web_1_2 = Matrix(df_high_ranges_final_1[:, (1+num_nutrient+1):(1+index_food_web)])'

	# target species, target body, target troph, food web, scenario, maintenance_type, num_animal
	if fish == 1
		food_web_1_3 = repeat(hcat(df_high_ranges_final_1[!,:target_species1],df_high_ranges_final_1[!,:targ_body_mass1],df_high_ranges_final_1[!,:targ_troph1],df_high_ranges_final_1[!,:food_web],df_high_ranges_final_1[!,:scenario],df_high_ranges_final_1[!,:maintenance_type],df_high_ranges_final_1[!,:num_animal]), (index_food_web-2))
	elseif fish == 2
		food_web_1_3 = repeat(hcat(df_high_ranges_final_1[!,:target_species1],df_high_ranges_final_1[!,:target_species2],df_high_ranges_final_1[!,:targ_body_mass1],df_high_ranges_final_1[!,:targ_body_mass2],df_high_ranges_final_1[!,:targ_troph1],df_high_ranges_final_1[!,:targ_troph2],df_high_ranges_final_1[!,:food_web],df_high_ranges_final_1[!,:scenario],df_high_ranges_final_1[!,:maintenance_type],df_high_ranges_final_1[!,:num_animal]), (index_food_web-2))
	elseif fish == 3
		food_web_1_3 = repeat(hcat(df_high_ranges_final_1[!,:target_species1],df_high_ranges_final_1[!,:target_species2],df_high_ranges_final_1[!,:target_species3],df_high_ranges_final_1[!,:targ_body_mass1],df_high_ranges_final_1[!,:targ_body_mass2],df_high_ranges_final_1[!,:targ_body_mass3],df_high_ranges_final_1[!,:targ_troph1],df_high_ranges_final_1[!,:targ_troph2],df_high_ranges_final_1[!,:targ_troph3],df_high_ranges_final_1[!,:food_web],df_high_ranges_final_1[!,:scenario],df_high_ranges_final_1[!,:maintenance_type],df_high_ranges_final_1[!,:num_animal]), (index_food_web-2))
	elseif fish == 4
		food_web_1_3 = repeat(hcat(df_high_ranges_final_1[!,:target_species1],df_high_ranges_final_1[!,:target_species2],df_high_ranges_final_1[!,:target_species3],df_high_ranges_final_1[!,:target_species4],df_high_ranges_final_1[!,:targ_body_mass1],df_high_ranges_final_1[!,:targ_body_mass2],df_high_ranges_final_1[!,:targ_body_mass3],df_high_ranges_final_1[!,:targ_body_mass4],df_high_ranges_final_1[!,:targ_troph1],df_high_ranges_final_1[!,:targ_troph2],df_high_ranges_final_1[!,:targ_troph3],df_high_ranges_final_1[!,:targ_troph4],df_high_ranges_final_1[!,:food_web],df_high_ranges_final_1[!,:scenario],df_high_ranges_final_1[!,:maintenance_type],df_high_ranges_final_1[!,:num_animal]), (index_food_web-2))
	else
		food_web_1_3 = repeat(hcat(df_high_ranges_final_1[!,:target_species1],df_high_ranges_final_1[!,:target_species2],df_high_ranges_final_1[!,:target_species3],df_high_ranges_final_1[!,:target_species4],df_high_ranges_final_1[!,:target_species5],df_high_ranges_final_1[!,:targ_body_mass1],df_high_ranges_final_1[!,:targ_body_mass2],df_high_ranges_final_1[!,:targ_body_mass3],df_high_ranges_final_1[!,:targ_body_mass4],df_high_ranges_final_1[!,:targ_body_mass5],df_high_ranges_final_1[!,:targ_troph1],df_high_ranges_final_1[!,:targ_troph2],df_high_ranges_final_1[!,:targ_troph3],df_high_ranges_final_1[!,:targ_troph4],df_high_ranges_final_1[!,:targ_troph5],df_high_ranges_final_1[!,:food_web],df_high_ranges_final_1[!,:scenario],df_high_ranges_final_1[!,:maintenance_type],df_high_ranges_final_1[!,:num_animal]), (index_food_web-2))
	end

	# num tar prey # num tar pred # biomass target pristine # biomass target harvest # minus 2 for nutrients, plus 1 for time
	if fish == 1
	    food_web_1_4 = repeat(hcat([bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),5]],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species1] - 2),1],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species1] + 1)]]),(index_food_web-2))
	elseif fish == 2
		food_web_1_4 = repeat(hcat([bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),5]],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species1] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species2] - 2),1],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species1] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species2] + 1)]]),(index_food_web-2))
	elseif fish == 3
		food_web_1_4 = repeat(hcat([bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species3] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species3] - 32),5]],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species1] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species2] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species3] - 2),1],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species1] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species2] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species3] + 1)]]),(index_food_web-2))
	elseif fish == 4
		food_web_1_4 = repeat(hcat([bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species3] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species4] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species3] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species4] - 32),5]],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species1] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species2] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species3] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species4] - 2),1],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species1] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species2] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species3] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species4] + 1)]]),(index_food_web-2))
	else
		food_web_1_4 = repeat(hcat([bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species3] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species4] - 32),3]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species5] - 32),3]],
		[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species1] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species2] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species3] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species4] - 32),5]],[bioS_pristine_end_info_1[Int(df_high_ranges_final_1[1,:target_species5] - 32),5]],
		one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species1] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species2] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species3] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species4] - 2),1],one_foodweb_pristine_result_1[Int(df_high_ranges_final_1[1,:target_species5] - 2),1],
		[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species1] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species2] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species3] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species4] + 1)]],[df_high_ranges_final_1[1,Int(df_high_ranges_final_1[1,:target_species5] + 1)]]),(index_food_web-2))
	end

	# metabolic_type, num_prey,num_pred
	food_web_1_5 = hcat(vcat(fill("plant",num_plant),fill("invertebrate",num_invertebrate),fill("vertebrate",num_vertebrate)),vcat(fill(0.0,num_plant),bioS_pristine_end_info_1[:,3]),vcat(fill(0.0,num_plant),bioS_pristine_end_info_1[:,5]))

	#fish_price #cost #profit #vessels #clearance # prey_biomass #pred_biomass
	if fish == 1
	    food_web_1_6 = repeat(df_high_ranges_final_1[!,[:catch1,:fish_price1,:cost1,:profit1,:vessel1,:clearance1,:prey_biomass1,:pred_biomass1]], (index_food_web-2))
	elseif fish == 2
		food_web_1_6 = repeat(df_high_ranges_final_1[!,[:catch1,:catch2,:fish_price1,:fish_price2,:cost1,:cost2,:profit1,:profit2,:vessel1,:vessel2,:clearance1,:clearance2,:prey_biomass1,:prey_biomass2,:pred_biomass1,:pred_biomass2]], (index_food_web-2))
	elseif fish == 3
		food_web_1_6 = repeat(df_high_ranges_final_1[!,[:catch1,:catch2,:catch3,:fish_price1,:fish_price2,:fish_price3,:cost1,:cost2,:cost3,:profit1,:profit2,:profit3,:vessel1,:vessel2,:vessel3,:clearance1,:clearance2,:clearance3,:prey_biomass1,:prey_biomass2,:prey_biomass3,:pred_biomass1,:pred_biomass2,:pred_biomass3]], (index_food_web-2))
	elseif fish == 4
		food_web_1_6 = repeat(df_high_ranges_final_1[!,[:catch1,:catch2,:catch3,:catch4,:fish_price1,:fish_price2,:fish_price3,:fish_price4,:cost1,:cost2,:cost3,:cost4,:profit1,:profit2,:profit3,:profit4,:vessel1,:vessel2,:vessel3,:vessel4,:clearance1,:clearance2,:clearance3,:clearance4,:prey_biomass1,:prey_biomass2,:prey_biomass3,:prey_biomass4,:pred_biomass1,:pred_biomass2,:pred_biomass3,:pred_biomass4]], (index_food_web-2))
	else
		food_web_1_6 = repeat(df_high_ranges_final_1[!,[:catch1,:catch2,:catch3,:catch4,:catch5,:fish_price1,:fish_price2,:fish_price3,:fish_price4,:fish_price5,:cost1,:cost2,:cost3,:cost4,:cost5,:profit1,:profit2,:profit3,:profit4,:profit5,:vessel1,:vessel2,:vessel3,:vessel4,:vessel5,:clearance1,:clearance2,:clearance3,:clearance4,:clearance5,:prey_biomass1,:prey_biomass2,:prey_biomass3,:prey_biomass4,:prey_biomass5,:pred_biomass1,:pred_biomass2,:pred_biomass3,:pred_biomass4,:pred_biomass5]], (index_food_web-2))
	end

	food_web_1_6 = Matrix(food_web_1_6)

	# initial prey biomass, initial pred biomass
	if fish == 1
		temp_food_web_1_7 = collect(df_high_1[1,[:prey_biomass1,:pred_biomass1]])'
	elseif fish == 2
		temp_food_web_1_7 = collect(df_high_1[1,[:prey_biomass1,:prey_biomass2,:pred_biomass1,:pred_biomass2]])'
	elseif fish == 3
		temp_food_web_1_7 = collect(df_high_1[1,[:prey_biomass1,:prey_biomass2,:prey_biomass3,:pred_biomass1,:pred_biomass2,:pred_biomass3]])'
	elseif fish == 4
		temp_food_web_1_7 = collect(df_high_1[1,[:prey_biomass1,:prey_biomass2,:prey_biomass3,:prey_biomass4,:pred_biomass1,:pred_biomass2,:pred_biomass3,:pred_biomass4]])'
	else
		temp_food_web_1_7 = collect(df_high_1[1,[:prey_biomass1,:prey_biomass2,:prey_biomass3,:prey_biomass4,:prey_biomass5,:pred_biomass1,:pred_biomass2,:pred_biomass3,:pred_biomass4,:pred_biomass5]])'
	end

	food_web_1_7 = vcat(repeat(temp_food_web_1_7, (index_food_web-2)))

	food_web_1_10 = hcat(food_web_1_1,food_web_1_2,food_web_1_3,food_web_1_4,food_web_1_5,food_web_1_6,food_web_1_7)
	output = vcat(output,food_web_1_10)
end

output = output[2:end,:]

if fish == 1
	colnames=[:biomass_pristine,:trophic,:body_mass,:species_ID,:ext_pristine,:biomass_harvest,:target_species1,:target_body_mass1,:target_trophic1,:food_web_ID,:scenario,:maintenance_type,:num_animal,:target_num_prey1,:target_num_pred1,:target_biomass_pristine1,:target_biomass_harvest1,:metabolic_type,:num_prey,:num_pred,:catch1,:fish_price1,:cost1,:profit1,:vessels1,:clearance1,:prey_biomass1,:pred_biomass1,:initial_prey_biomass1,:initial_pred_biomass1]
elseif fish == 2
	colnames=[:biomass_pristine,:trophic,:body_mass,:species_ID,:ext_pristine,:biomass_harvest,:target_species1,:target_species2,:target_body_mass1,:target_body_mass2,:target_trophic1,:target_trophic2,:food_web_ID,:scenario,:maintenance_type,:num_animal,:target_num_prey1,:target_num_prey2,:target_num_pred1,:target_num_pred2,:target_biomass_pristine1,:target_biomass_pristine2,:target_biomass_harvest1,:target_biomass_harvest2,:metabolic_type,:num_prey,:num_pred,:catch1,:catch2,:fish_price1,:fish_price2,:cost1,:cost2,:profit1,:profit2,:vessels1,:vessels2,:clearance1,:clearance2,:prey_biomass1,:prey_biomass2, :pred_biomass1,:pred_biomass2,:initial_prey_biomass1,:initial_prey_biomass2, :initial_pred_biomass1,:initial_pred_biomass2]
elseif fish == 3
	colnames=[:biomass_pristine,:trophic,:body_mass,:species_ID,:ext_pristine,:biomass_harvest,:target_species1,:target_species2,:target_species3,:target_body_mass1,:target_body_mass2,:target_body_mass3,:target_trophic1,:target_trophic2,:target_trophic3,:food_web_ID,:scenario,:maintenance_type,:num_animal,:target_num_prey1,:target_num_prey2,:target_num_prey3,:target_num_pred1,:target_num_pred2,:target_num_pred3,:target_biomass_pristine1,:target_biomass_pristine2,:target_biomass_pristine3,:target_biomass_harvest1,:target_biomass_harvest2,:target_biomass_harvest3,:metabolic_type,:num_prey,:num_pred,:catch1,:catch2,:catch3,:fish_price1,:fish_price2,:fish_price3,:cost1,:cost2,:cost3,:profit1,:profit2,:profit3,:vessels1,:vessels2,:vessels3,:clearance1,:clearance2,:clearance3,:prey_biomass1,:prey_biomass2,:prey_biomass3, :pred_biomass1,:pred_biomass2,:pred_biomass3,:initial_prey_biomass1,:initial_prey_biomass2,:initial_prey_biomass3, :initial_pred_biomass1,:initial_pred_biomass2,:initial_pred_biomass3]
elseif fish == 4
	colnames=[:biomass_pristine,:trophic,:body_mass,:species_ID,:ext_pristine,:biomass_harvest,:target_species1,:target_species2,:target_species3,:target_species4,:target_body_mass1,:target_body_mass2,:target_body_mass3,:target_body_mass4,:target_trophic1,:target_trophic2,:target_trophic3,:target_trophic4,:food_web_ID,:scenario,:maintenance_type,:num_animal,:target_num_prey1,:target_num_prey2,:target_num_prey3,:target_num_prey4,:target_num_pred1,:target_num_pred2,:target_num_pred3,:target_num_pred4,:target_biomass_pristine1,:target_biomass_pristine2,:target_biomass_pristine3,:target_biomass_pristine4,:target_biomass_harvest1,:target_biomass_harvest2,:target_biomass_harvest3,:target_biomass_harvest4,:metabolic_type,:num_prey,:num_pred,:catch1,:catch2,:catch3,:catch4,:fish_price1,:fish_price2,:fish_price3,:fish_price4,:cost1,:cost2,:cost3,:cost4,:profit1,:profit2,:profit3,:profit4,:vessels1,:vessels2,:vessels3,:vessels4,:clearance1,:clearance2,:clearance3,:clearance4,:prey_biomass1,:prey_biomass2,:prey_biomass3,:prey_biomass4,:pred_biomass1,:pred_biomass2,:pred_biomass3,:pred_biomass4,:initial_prey_biomass1,:initial_prey_biomass2,:initial_prey_biomass3,:initial_prey_biomass4, :initial_pred_biomass1,:initial_pred_biomass2,:initial_pred_biomass3,:initial_pred_biomass4]
else
	colnames=[:biomass_pristine,:trophic,:body_mass,:species_ID,:ext_pristine,:biomass_harvest,:target_species1,:target_species2,:target_species3,:target_species4,:target_species5,:target_body_mass1,:target_body_mass2,:target_body_mass3,:target_body_mass4,:target_body_mass5,:target_trophic1,:target_trophic2,:target_trophic3,:target_trophic4,:target_trophic5,:food_web_ID,:scenario,:maintenance_type,:num_animal,:target_num_prey1,:target_num_prey2,:target_num_prey3,:target_num_prey4,:target_num_prey5,:target_num_pred1,:target_num_pred2,:target_num_pred3,:target_num_pred4,:target_num_pred5,:target_biomass_pristine1,:target_biomass_pristine2,:target_biomass_pristine3,:target_biomass_pristine4,:target_biomass_pristine5,:target_biomass_harvest1,:target_biomass_harvest2,:target_biomass_harvest3,:target_biomass_harvest4,:target_biomass_harvest5,:metabolic_type,:num_prey,:num_pred,:catch1,:catch2,:catch3,:catch4,:catch5,:fish_price1,:fish_price2,:fish_price3,:fish_price4,:fish_price5,:cost1,:cost2,:cost3,:cost4,:cost5,:profit1,:profit2,:profit3,:profit4,:profit5,:vessels1,:vessels2,:vessels3,:vessels4,:vessels5,:clearance1,:clearance2,:clearance3,:clearance4,:clearance5,:prey_biomass1,:prey_biomass2,:prey_biomass3,:prey_biomass4,:prey_biomass5,:pred_biomass1,:pred_biomass2,:pred_biomass3,:pred_biomass4,:pred_biomass5,:initial_prey_biomass1,:initial_prey_biomass2,:initial_prey_biomass3,:initial_prey_biomass4,:initial_prey_biomass5, :initial_pred_biomass1,:initial_pred_biomass2,:initial_pred_biomass3,:initial_pred_biomass4,:initial_pred_biomass5]
end

output = DataFrame(output, colnames)

CSV.write("Project 2 final $scenario_name $fish fish.csv", output)
