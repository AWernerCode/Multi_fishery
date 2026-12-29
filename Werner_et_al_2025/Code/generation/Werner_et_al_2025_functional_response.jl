# Werner_et_al_2025_functional_response.jl
##### File for Functional Responses#####

# Includes Feeding Function and Differential Equation for nutrients, plants, animals, vessel, and clearance rate

#Feeding Function
function FF(num_nutrient, bm, foodWeb, pred, prey, bioS, b, h, ω, q_one, c)

    sumF = 0.0
    for k in num_nutrient+1:length(bm)
        if foodWeb[k, pred] !== 0.0
            sumF  = sumF+b[k, pred]*abs(bioS[k])^q_one
        end
    end
    return (((ω[pred]*b[prey, pred]*abs(bioS[prey])^q_one)/(1.0+c*abs(bioS[pred])+ω[pred]*h[pred]*sumF))/bm[pred])
end

# Calculating the change in biomass of nutrients, plants, animals, vessels, and clearance
function dBdT(dB, bioS, p, t)

    # extinction_parameter[1], D[2], S[3], K[4], v[5], r[6], X[7], num_nutrient[8], num_plant[9], num_animal[10],
    # num_vessel_types[11], bm[12], foodWeb[13], b[14], q_one[15], ω[16], c[17], h[18], e[19], target_species[20],
    # catch_max[21], b0V[22], μ[23], elasticity[24], clearance_V_type[25], harvested_species[26], weighted_fish_price[27],
    # maintenance,clearance_cost_scale,gear,catch_F,catch_for_price_calculations,fish_price,revenue, cost_V,cost_F,profit

    # the parameter prepresented by p[#] is first given in a commented formula followed by the formula using the p[#]

    dB .= 0.0 # not always, but if removed, results in [CVODES ERROR]  CVode
    # At t = 0 and h = 0.412902, the corrector convergence test failed repeatedly or with |h| = hmin.

    for i = (num_nutrient+1):(index_clearance-1)
        # if iszero(extinction_parameter[i])
        if iszero(p[1][i])
            bioS[i] = 0.0 #safety against https://github.com/SciML/OrdinaryDiffEq.jl/issues/1651
        end
    end

    if target_species == 1
        # rate of change in clearance rate
        # dB[index_clearance:index_clearance+(num_vessel_types-1)] .= 0.0

        # for i = (num_vessel_types-1)
        #     dB[index_clearance+i] = 0.0
        # end
        ind_clear = index_clearance:(index_clearance+(num_vessel_types-1))
        ind_vessel = index_vessel:(index_vessel+(num_vessel_types-1))

        # catch_F = @. (catch_max*bioS[harvested_species]/(catch_max/bioS[ind_clear]+bioS[harvested_species]))*bioS[ind_vessel]
        catch_F = @. (catch_max*bioS[p[26]]/(catch_max/bioS[ind_clear]+bioS[p[26]]))*bioS[ind_vessel]*p[1][ind_vessel]
        # max price to prevent infinite values
        catch_for_price_calculation = deepcopy(catch_F)
        catch_for_price_calculation[catch_for_price_calculation .<1e-6] .= 1e-6

        # fish_price = @. (catch_for_price_calculation/weighted_fish_price)^(1.0/elasticity)
        fish_price = @. (catch_for_price_calculation/p[27])^(1.0/elasticity)
        revenue = @. fish_price*catch_F
        cost_V = @. maintenance+clearance_cost_scale*(bioS[ind_clear]*1.0/gear) # removes clearance cost associated with gear

        # cost_F = @. cost_V*bioS[ind_vessel]*extinction_parameter[ind_vessel]
        cost_F = @. cost_V*bioS[ind_vessel]*p[1][ind_vessel]

        profit = @. revenue - cost_F

        dB[ind_vessel] = @. μ*profit
        # dB[ind_clear] = @. 365.25*µ*profit # can only buy/sell vessels once a year
        dB[ind_clear] = @. 30*µ*profit # can only buy/sell vessels once a month

    end

    # Rate of change in plant biomass
    for i = (num_nutrient+1):(num_nutrient+num_plant)
        if bioS[i] == 0.0
            dB[i] = 0.0
        else
            # growth = r[i-num_nutrient]*CalcG(bioS[1:num_nutrient], K, i-num_nutrient)*bioS[i]
            growth = p[6][i-num_nutrient]*CalcG(bioS[1:num_nutrient], p[4], i-num_nutrient)*bioS[i]*p[1][i]
            # We use bioS[] because the nutrient amount changes (bioS) and not the initial amount of nutrients (N)
            #i-2 because CalcG only has 30 elements, and we need to specify not to include nutrients
            # metabolism = X[i]*bioS[i]
            metabolism = p[7][i]*bioS[i]*p[1][i]
            dB[i] = growth-metabolism
            #then remove consumption by herbivory
            let
                total = 0.0
                for j in (num_nutrient+num_plant+1):(index_food_web)
                    # total = total + bioS[j]*FF(num_nutrient, bm, foodWeb, j, i, bioS, b, h, ω, q_one, c)
                    total = total + bioS[j]*FF(num_nutrient, p[12], p[13], j, i, bioS, p[14], p[18], p[16], p[15], p[17])
                end
                # dB[i]-total*extinction_parameter[i]
                dB[i] = dB[i]-total
            end
        end
    end

    # Rate of change in animal biomass
    for i = (num_nutrient+num_plant+1):(index_food_web)
        # if p[1][i] == 0.0
        if bioS[i] == 0.0
            dB[i] = 0.0
        else
            let into = 0.0, out = 0.0 # harvest_amount = 0.0
                for j in num_nutrient+1:(index_food_web)
                    # First consumption on prey
                    # if foodWeb[j,i] !== 0.0
                    if p[13][j,i] !== 0.0
                        # Here i is a 'per capita effect'.
                        # It means that it will express the total consumption of 1 gram of i
                        # into = into+e[j]*bioS[i]*extinction_parameter[i]*FF(num_nutrient, bm, foodWeb, i, j, bioS, b, h, ω, q_one, c)
                        into = into+p[19][j]*bioS[i]*p[1][i]*FF(num_nutrient, p[12], p[13], i, j, bioS, p[14], p[18], p[16], p[15], p[17])
                    end
                    # As the biomass of i is not only 1 gram, we have to
                    # multiply by the biomass of i to obtain the total consumption

                    # Now consumption by predators
                    # if foodWeb[i, j] !== 0.0
                    if p[13][i, j] !== 0.0
                        # out = out+FF(num_nutrient, bm, foodWeb, j, i, bioS, b, h, ω, q_one, c)*bioS[j]
                        out = out+FF(num_nutrient, p[12], p[13], j, i, bioS, p[14], p[18], p[16], p[15], p[17])*bioS[j]
                    end
                end
                # metabolism = X[i]*bioS[i]*extinction_parameter[i]
                metabolism = p[7][i]*bioS[i]*p[1][i]

                if target_species == 1
                    #  harvested_species[26]
                    if i in p[26]
                        # harvested is a vector containing the indices
                        # of the harvested species in bioS
                        #  harvested_species[26]
                        fishery_on_target = findfirst(isequal(i), p[26])
                        dB[i] = into-out-metabolism-catch_F[fishery_on_target]
                    else
                    dB[i] = into-out-metabolism
                    end
                else
                    dB[i] = into-out-metabolism
                end
            end
        end
    end

    # for nutrients
    # nutrient 1
    # replenishment = D*(S[1]-bioS[1])
    replenishment = D*(p[3][1]-bioS[1])
    let
        uptake = 0.0 #this goes here to make each nutrient start at 0 and not just the first one
        for j = 1:num_plant
            # uptake = uptake + v[1]*r[j]*CalcG(bioS[1:num_nutrient], K, j)*bioS[j+num_nutrient] #j refers to plants
            uptake = uptake + p[5][1]*p[6][j]*CalcG(bioS[1:num_nutrient], p[4], j)*bioS[j+num_nutrient] #j refers to plants
        end
        dB[1] = replenishment - uptake
    end
    # nutrient 2
    # replenishment = D*(S[2]-bioS[2])
    replenishment = D*(p[3][2]-bioS[2])
    let
        uptake = 0.0 #this goes here to make each nutrient start at 0 and not just the first one
        # for j in eachindex(index_plant)
        for j = 1:num_plant
            # uptake = uptake + v[2]*r[j]*CalcG(bioS[1:num_nutrient], K, j)*bioS[j+num_nutrient] #j refers to plants
            uptake = uptake + p[5][2]*p[6][j]*CalcG(bioS[1:num_nutrient], p[4], j)*bioS[j+num_nutrient] #j refers to plants
        end
        dB[2] = replenishment - uptake
    end
end

# Calculate influx:
# The sum of fluxes entering each non-basal species is saved in the vector into_vec

function influx(bioS, num_nutrient, num_plant, num_animal, e, extinction_parameter, bm,foodWeb, b, h, ω, q_one, c, into_vec)
    for i = (num_nutrient+num_plant+1):(num_nutrient+num_plant+num_animal)
        index = i - (num_nutrient+num_plant)
        for j in num_nutrient+1:(num_nutrient+num_plant+num_animal)
            into_vec[index] = into_vec[index]+e[j]*bioS[i]*extinction_parameter[i]*FF(num_nutrient, bm, foodWeb, i, j, bioS, b, h, ω, q_one, c)
        end
    end
    return into_vec
end
