# using Distributions, DifferentialEquations, Random #, BenchmarkTools

# L is a link matrix, foodWeb is the probability of links existing
# bm is the body mass of species

function create_foodWeb(index_food_web,Ropt, γ, num_nutrient, num_plant, num_invertebrate,num_vertebrate)

    function create_L(index_food_web,bm, Ropt, γ, num_nutrient, num_plant,num_invertebrate,num_vertebrate,L)
         for pred in 1:index_food_web, prey in 1:index_food_web
            L[prey, pred] = ((bm[pred]/(bm[prey]*Ropt)) * exp(1.0-(bm[pred]/(bm[prey]*Ropt))))^γ
        end
        # Weak links (Lij <p) are removed
        L[L .<= 0.01] .= 0.0
        L[:,1:(num_nutrient+num_plant)] .= 0.0
        L[1:(num_nutrient),:] .= 0.0
        return L
    end

    # preallocating arrays
    foodWeb = zeros(index_food_web, index_food_web)
    L = zeros(size(foodWeb))
    bm = zeros(index_food_web)
    let
        condition1::Bool = true
        condition2::Bool = true

        while (condition1 || condition2) == true

            bm[num_nutrient+1:(num_nutrient+num_plant)] = sort(10 .^(rand(Uniform(0,6), num_plant))) # NOTE original Schneider et al., 2016 (0,6)
            bm[(num_nutrient+num_plant+1):(num_nutrient+num_plant+num_invertebrate)] = sort(10 .^(rand(Uniform(2, 6), num_invertebrate))) # NOTE original Schneider et al., 2016 (2,12)
            bm[(num_nutrient+num_plant+num_invertebrate+1):end] = sort(10 .^(rand(Uniform(4, 10), num_vertebrate))) # NOTE original Schneider et al., 2016 (2,12)

            L::Matrix{Float64} = create_L(index_food_web,bm, Ropt, γ, num_nutrient, num_plant,num_invertebrate,num_vertebrate,L)
            foodWeb = deepcopy(L)
            # checks if a species does not interact with other species (no links)
            condition1 = any(sum(foodWeb[(num_nutrient +1):end,(num_nutrient +1):end], dims=1) + sum(foodWeb[(num_nutrient +1):end, (num_nutrient +1):end], dims=2)' .=== 0.0)
            # checks if a consumer doesn't have a resource
            condition2 = any(sum(foodWeb[:,(num_nutrient + num_plant + 1):end], dims = 1) .=== 0.0)
        end
    end
    return bm, L, foodWeb
end

# Resource-specific capture coefficient
function create_b(foodWeb, num_nutrient,num_plant, bm, L,b)
     for pred in num_nutrient+1:length(bm), prey in num_nutrient+1:length(bm)
        if prey in num_nutrient+1:num_nutrient+num_plant #indicates herbivory
            b0 = 3500.0 # #NOTE Remo changed from ORIGINAL 50 based on simulations
            #β[j] becomes β[i] as it doesn't make sense to have two different values when both species move
            #limitation: omnivore has two different speeds for meat and plant foraging
            β = 0.19  # Hirt et al., 2017: power law relationship scaling, average value #NOTE how to add ± 0.04?
            b[prey,pred] = @. b0*(bm[pred]^β)*1.0*L[prey,pred]
        else #everything else is omnivore or carnivore
            #NOTE everything else now gives values to animals but NOT nutrients, which are still set to 0.0
            b0 = 15.0 # #NOTE Remo changed from ORIGINAL 50 based on simulations
            β = 0.42  # Hirt et al., 2017 #NOTE how to add ± 0.05 ?
            b[prey,pred] = @. b0*(bm[pred]^β)*(bm[prey]^β)*L[prey,pred]
        end
    end
    return b
end

# Handling time of animals (g/s)
function create_h(foodWeb, num_nutrient, bm, h0, ηpred, ηprey,h)
     for pred in num_nutrient+1:length(bm), prey in num_nutrient+1:length(bm)
        h[prey,pred] = h0*(bm[pred]^ηpred)*(bm[prey]^ηprey)
    end
    return h
end

# metabolic demand of plants and animals
function create_X(bm, num_nutrient, num_plant,num_invertebrate, x_P, x_InV, x_V,X)
    @. X[num_nutrient+1:(num_nutrient+num_plant)] = x_P*bm[num_nutrient+1:(num_nutrient+num_plant)]^(-0.25) # scaling exponent, or slope
    @. X[(num_nutrient+num_plant+1):(num_nutrient+num_plant+num_invertebrate)] = x_InV*bm[(num_nutrient+num_plant+1):(num_nutrient+num_plant+num_invertebrate)]^(-0.15) # From Bland et al., 2019
    @. X[(num_nutrient+num_plant+num_invertebrate+1):end] = x_V*bm[(num_nutrient+num_plant+num_invertebrate+1):end]^(-0.11) # from Bland et al., 2019
    return X
end

# Relative consumption rate for animals (1/num resource species i)
function create_ω(bm, num_nutrient, num_plant, foodWeb,ω)
    ω[(num_nutrient+num_plant+1):end] = 1.0 ./ sum(foodWeb[:,(num_nutrient+num_plant+1):end],dims=1)
    return ω
end

# Assimilation efficiency
function create_e(bm, num_nutrient, num_plant, ae_P, ae_A,e)
    e[(num_nutrient+1):(num_nutrient+num_plant)] .= ae_P
    e[(num_nutrient+num_plant+1):end] .= ae_A
    return e
end

# Nutrient supply concentrations
function create_S(num_nutrient,S)
    while (S[1] <= 0.0 || S[2] <= 0.0)
        S[1] = rand(Normal(100,2)) # NOTE (Normal(10,2))
        S[2] = rand(Normal(100,2))# NOTE (Normal(10,2))
    end
    return S
end

# Nutrient concentrations
function create_N(num_nutrient,S,N)
    N[1] = rand(Uniform(S[1]/2.0,S[1]))
    N[2] = rand(Uniform(S[2]/2.0,S[2]))
    return N
end

# Plant species growth factor
function CalcG(N, K, i)
    return min(N[1]/(K[1,i]+N[1]), N[2]/(K[2,i]+N[2]))
end

# Relative nutrient content in plant species' biomass
function create_v(num_nutrient,v)
    v[1] = 1.0
    v[2] = 0.5
    return v
end

# Biomass of nutrients and species
function create_bioS(bioS,bm, num_nutrient, num_plant, N, num_invertebrate,num_vertebrate,index_food_web)
    bioS[1:num_nutrient] = N
    bioS[num_nutrient+1:(num_nutrient+num_plant)] = rand(Uniform(0,10), num_plant)
    bioS[(num_nutrient+num_plant+1):(num_nutrient+num_plant+num_invertebrate)] = rand(Uniform(0,10), num_invertebrate)
    bioS[(num_nutrient+num_plant+num_invertebrate+1):index_food_web] = rand(Uniform(0,10), num_vertebrate)
    return bioS[1:index_food_web]
end

### Calculating trophic positions ###

# Basic trophic position, i.e. 1, 2, 3
# Calculating the basic trophic level of species in the food web

function create_trophic(foodWeb,bm,num_nutrient,num_plant)
    trophic = deepcopy(foodWeb)
    trophic[:,1:num_nutrient] .= 0.0
    trophic[:,num_nutrient+1:(num_nutrient+num_plant)] .= 1.0

 # ind is for index # [1, :] slices first row of array and saves as vector

    index_herb::Vector{Int} = findall(x -> x === 0.0, sum(trophic[(num_nutrient+num_plant+1):end,(num_nutrient+num_plant+1):end], dims=1)[1, :])
    trophic[:,collect((num_nutrient+num_plant+1):end)[index_herb]] .= 2.0 # indictes herbivory

    index_carn::Vector{Int} = findall(x -> x === 0.0, sum(trophic[num_nutrient+1:(num_nutrient+num_plant),(num_nutrient+num_plant+1):end], dims=1)[1, :])
    trophic[:,collect((num_nutrient+num_plant+1):end)[index_carn]] .= 4.0 # indictes carnivory

    index_omni::Vector{Int} = findall(x -> x < length(bm), sum(trophic[num_nutrient+1:end,(num_nutrient+num_plant+1):end], dims=1)[1, :])
    trophic[:,collect((num_nutrient+num_plant+1):end)[index_omni]] .= 3.0 # indictes omnivory
    return trophic
end

# Weighted trophic position i.e. 1, 2, 2.3, ect.
function create_feeding_rate(num_nutrient,num_plant, bm, foodWeb, bioS, b, h, ω, q_one, c)
    feeding_rate = zeros(size(foodWeb))
    sumF = 0.0
    #pred will take values between (num_nutrient+num_plant+1) and length(bm)
     for pred in (num_nutrient+num_plant+1):length(bm), prey in num_nutrient+1:length(bm) #prey will take values between 3 and length(bm)
         for k in num_nutrient+1:length(bm)
            if foodWeb[k, pred] !== 0.0
                sumF = sumF+b[k, pred]*abs(bioS[k])^q_one
            end
        end
        feeding_rate[prey,pred] = ((ω[pred]*b[prey, pred]*abs(bioS[prey])^q_one)/(1.0+c*abs((bioS[pred])+ω[pred]*h[pred]*sumF))/bm[pred])
    end
    return feeding_rate
end

function create_trophic_position(bm, num_nutrient,feeding_rate)
    trophic_position = zeros(length(bm))
     for i = num_nutrient+1:length(bm)
        sum(feeding_rate[:, i]) === 0.0 ? trophic_position[i] = 1.0 : trophic_position[i] = 1.0 + sum(trophic_position .* (feeding_rate[:, i] ./ sum(feeding_rate[:, i])))
        # This does not work if an animal of a lower trophic level eats an animal of a higher level i.e. niche model, if the prey has body mass larger than
    end
    return trophic_position
end

### Clearance rates###
# finding intercept of clearance 1 and clearance 3

function find_clearance_intercept(clearance_max, clearance_min,β_V,b0V)
    demand(x) = @. 1.0/((1.0/(clearance_max + clearance_min))*x^β_V/(b0V^β_V+x^β_V)+1.0/clearance_max)
    boom(x) = @. (clearance_max - clearance_min)*x^β_V/(b0V^β_V+x^β_V)+clearance_min
    delta(x) = demand(x) - boom(x)
    static::Float64 = find_zero(delta, (0.1, 250.0), Bisection(),xatol=1e-6) # xatol=1e-6 sets tolerance and stops from using too much memory
    # assumption that starting target biomass falls between 0.1 and 250 g
    clearance_intercept::Float64 = demand(static)
    return clearance_intercept
end

# function create_clearance_V(clearance_max,bioS,β_V,b0V,clearance_min, harvested_species,clearance_V_type)
function create_clearance_V(clearance_max,bioS,β_V,b0V,clearance_min, clearance_V_type)
    # println(clearance_V_type)
    # if clearance_V_type === 1
    #     clearance_V = 1.0/((1.0/(clearance_max + clearance_min))*bioS[target_species]^β_V/(b0V^β_V+bioS[target_species]^β_V)+1/clearance_max)
    # elseif clearance_V_type === 2
    #     clearance_V = find_clearance_intercept(clearance_max, clearance_min,β_V,b0V)
    # elseif clearance_V_type === 3
    #     clearance_V = (clearance_max - clearance_min)*bioS[target_species]^β_V/(b0V^β_V+bioS[target_species]^β_V)+clearance_min
    # elseif clearance_V_type === 4
    #     clearance_V = find_clearance_intercept(clearance_max, clearance_min,β_V,b0V)
    # end
    if clearance_V_type === 4
        clearance_V = find_clearance_intercept(clearance_max, clearance_min,β_V,b0V)
    end

    return clearance_V
end