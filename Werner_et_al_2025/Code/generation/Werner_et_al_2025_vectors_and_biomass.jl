# Werner_et_al_2025_vectors_and_biomass.jl

###############################################################
#####      Creating vectors of parameters  ####################
###############################################################
function create_vec_parameter(Ropt, γ, num_nutrient, num_plant, num_animal,num_invertebrate,num_vertebrate, x_P, x_InV, x_V,h0,num_vessel_types,clearance_max,β_V,b0V,clearance_min, clearance_V_type)
    ## used to generate L, foodWeb, bm
    # Hill exponent
    q_one::Float64 = rand(Normal(0.5,0.2))+1.0 #adding 1 directly to save calculations

    ## Used in feeding function
    # Consumer interference, the proportion of time a consumer spends encountering con-specifics
    c::Float64 = rand(Normal(0.8,0.2))

    ## Used in Handling Time (h)
    # Predator exponent
    ηpred::Float64 = rand(Normal(-0.48,0.03))
    # Prey exponent
    ηprey::Float64 = rand(Normal(-0.66,0.02))

    ##Used in calculating the change in nutrient concentration
    # Half saturation density of nutrient, or nutrient uptake efficiency
    K::Matrix{Float64} = rand(Uniform(0.1,0.2), num_nutrient, num_plant)
    ##
    bm::Vector{Float64}, L::Matrix{Float64}, foodWeb::Matrix{Float64} = create_foodWeb(index_food_web,Ropt, γ, num_nutrient, num_plant, num_invertebrate,num_vertebrate)

    # Resource-specific capture coefficient
    b = zeros(size(foodWeb))
    b::Matrix{Float64} = create_b(foodWeb, num_nutrient,num_plant, bm, L,b)
    # Handling time
    h = zeros(size(foodWeb))
    h::Matrix{Float64} = create_h(foodWeb, num_nutrient, bm, h0, ηpred, ηprey,h )
    # Metabolic rate
    X = zeros(length(bm))
    X::Vector{Float64} = create_X(bm, num_nutrient, num_plant,num_invertebrate, x_P, x_InV, x_V,X)
    # Relative consumption rate (1/num resource species i)
    ω = zeros(length(bm))
    ω::Vector{Float64} = create_ω(bm, num_nutrient, num_plant, foodWeb,ω)
    # Assimilation efficiency
    e = zeros(length(bm))
    e::Vector{Float64} = create_e(bm, num_nutrient, num_plant, ae_P, ae_A,e)
    # Intrinstic plant growth rate
    r::Vector{Float64} = @. bm[(num_nutrient+1):(num_nutrient+num_plant)] ^ (-0.25)
    # Nutrient supply concentration
    S = zeros(num_nutrient)
    S::Vector{Float64} = create_S(num_nutrient,S)
    # Nutrient concentrations
    N = zeros(num_nutrient)
    N::Vector{Float64} = create_N(num_nutrient,S,N)
    # Relative nutrient content in plant species' biomass
    v = zeros(num_nutrient)
    v::Vector{Float64} = create_v(num_nutrient,v)

    ###############################################################
    ##########      Defining starting biomasses   #################
    ###############################################################

    #initial biomass of species with random uniformly distributed values between 0 & 10
    bioS = zeros(index_food_web+num_vessel_types+num_clearance_types)
    bioS[1:index_food_web] = create_bioS(bioS,bm, num_nutrient, num_plant, N, num_invertebrate,num_vertebrate,index_food_web)
    # Adding randomly uniformly distributed value for the initial vessel
    bioS[index_food_web+1:index_food_web+num_vessel_types] .= rand(Uniform(0.0001,0.001), num_vessel_types)
    # starting_clearance::Vector{Float64} = fill(create_clearance_V(clearance_max,bioS,β_V,b0V,clearance_min, clearance_V_type), num_vessel_types)
    # bioS = vcat(bioS, starting_clearance)
    bioS[index_food_web+num_vessel_types+1:index_food_web+num_vessel_types+num_clearance_types] .= create_clearance_V(clearance_max,bioS,β_V,b0V,clearance_min, clearance_V_type)
    # basic trophic position, i.e. 1, 2, 3
    # Calculates basic trophic level of species
    trophic::Matrix{Float64} = create_trophic(foodWeb,bm,num_nutrient,num_plant)
    trophic_level = trophic[1,:]

    # Weighted trophic position i.e. 1, 2, 2.3, ect.
    # Calculates basic trophic level of species
    feeding_rate = create_feeding_rate(num_nutrient,num_plant, bm, foodWeb, bioS, b, h, ω, q_one, c)
    trophic_position = create_trophic_position(bm, num_nutrient,feeding_rate)

    return (q_one, c, ηpred, ηprey, K, bm, L, foodWeb, b, h, X, ω, e, r, S, N, v, bioS, trophic_level, trophic_position)
end
