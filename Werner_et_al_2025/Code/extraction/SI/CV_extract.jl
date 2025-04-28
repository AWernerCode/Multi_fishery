using JLD2
using Statistics
using DataFrames
using CSV

## function to interpolate densities u
function u_at_t(t, tvec, u)

	rowsel = findall(tvec .< t)[end] |> x -> x:x+1
	reldist = (t - tvec[rowsel[1]]) / (tvec[rowsel[2]] - tvec[rowsel[1]])

	return u[rowsel[1], :] .+ ((u[rowsel[2], :] .- u[rowsel[1], :]) .* reldist)

end

## get vector of available data files
path_to_data = "~/saved food webs/3 fish/"

files = readdir(path_to_data)

## initialize data DataFrame
colnames = [:file, :scenario, :CV_all, :CV_mean, :CV_max, :CV_all_A, :CV_mean_A, :CV_max_A, :Harv_TL_mean, :Harv_TL_std]
n_col = length(colnames)

df = DataFrame(map(x -> Vector{Union{Missing, String, Float64}}(missing, length(files)), 1:n_col), colnames)
     
## define t values for which to interpolate densities:
# t_sel = collect(1:20000)
t_sel = collect(10:10:20000) # use this if it takes too long !

## extract data
for i in 1:length(files)
     
     println(i)

     # make sure to only extract scenarios and not pristine and the model parameters
     if length(split(files[i])) == 14

          # load data
          @load path_to_data*files[i] results_one_foodweb3

          # fill meta data
          df.file[i] = files[i]
          df.scenario[i] = split(files[i])[end] |> x -> split(x, ".")[1] |> x -> String(x)

          # get CVs
          # - interpolate densities:
          u_interpolated = map(x -> u_at_t(x, results_one_foodweb3[:, 1], results_one_foodweb3[:, 4:133]), t_sel) |>
               # - calculate densities at each t from 1:t_equi
               x -> hcat(x...) |>
               # - make it a matrix
               x -> hcat(results_one_foodweb3[1, 4:133], x) |>
               # - add first row of data to add initial densities at t = 0 (cannot be interpolated)
               x -> collect(transpose(x)) |>
               # - transpose so each row is density change of one species
               x -> hcat([0, t_sel...], x)
               # - add t as first column

          # - extract overall CV of the system
          df.CV_all[i] = sum(u_interpolated[:, 2:end], dims = 2) |>
               x -> std(x) / mean(x)

          # - calculate CV for each species
          CV_sp = std(u_interpolated[:, 2:end], dims = 1) ./ mean(u_interpolated[:, 2:end], dims = 1) |>
               x -> replace(x, NaN => 0) # NaN when dividing by zero (i.e. species is dead) - replace with zero, as CV would be zero !

          # - extract average CV (only alive species)
          df.CV_mean[i] = mean(CV_sp[u_interpolated[1, 2:end] .> 0])

          # - extract maximum CV
          df.CV_max[i] = maximum(CV_sp)

          # - extract overall CV of the system - animal only!
          df.CV_all_A[i] = sum(u_interpolated[:, 32:end], dims = 2) |>
               x -> std(x) / mean(x)
          
          # - extract average CV (only alive species) - animal only!
          df.CV_mean_A[i] = mean(CV_sp[31:end][u_interpolated[1, 32:end] .> 0])
     
          # - extract maximum CV - animal only!
          df.CV_max_A[i] = maximum(CV_sp[31:end])

          df.Harv_TL_mean[i] = mean(results_one_foodweb3[:, 164:166])

          df.Harv_TL_std[i] = std(results_one_foodweb3[:, 164:166])

     end
end

## remove empty lines (from pristine and model parameters)
df = df[map(!, ismissing.(df.file)), :]

## save data
CSV.write("~/Werner_et_al_2025/Code/extraction/SI Materials/CVs.csv", df)