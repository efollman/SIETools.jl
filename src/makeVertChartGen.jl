#=
Work in progress script to batch proccess parsed sie data and plot channels, currently it is semi-configurable through optional paramaters.
A lot of things are still hardcoded however, working on fully generalizing
=#

function makeChart(chVoVin::Union{Vector{<:Vector{<:SomatSIE.AbstractChannel}},Vector{<:SomatSIE.AbstractChannel}}; plotRange::Tuple{<:Real, <:Real} = (NaN,NaN), DSthreshold::Integer = 10000, rowSize::Tuple{<:Integer,<:Integer} = (1000,300), heightRatio::Vector{<:Real} = Vector{Float64}([]), cycleColor::Bool = true, table::DataFrame = DataFrame(), tablePos::Real = 0)
    chVoV::Vector{Vector{SomatSIE.AbstractChannel}} = []
    
    if !(chVoVin isa Vector{<:Vector})
        for ch in chVoVin
            push!(chVoV,Vector{SomatSIE.AbstractChannel}([ch]))
        end
    else
        chVoV = chVoVin
    end

    if DSthreshold <= 3
        @warn "invalid DSThreshold, reverting to default 10000"
        DSthreshold = 10000
    end

    N::UInt = length(chVoV)

    if isempty(heightRatio)
        heightRatio = fill(1,N)
    end

    while length(heightRatio) < N
        push!(heightRatio,1)
    end

    heightRatio = heightRatio[1:N]
    colorFlag::Bool = false

    plotWidth::UInt = rowSize[1]
    rowHeight::UInt = rowSize[2]
    F = Figure(size = (plotWidth, round(rowHeight*sum(heightRatio))))
    axV = []
    colori::UInt = 1
    for (chV,ratio,i) in zip(chVoV,heightRatio,1:N)

        units::String = ""
        name::String = ""

        if haskey(chV[1].dims[2].tags, "core:units")
            units = chV[1].dims[2].tags["core:units"]
        end

        if tablePos != 0 && i >= tablePos
            tableoff = 1
        else
            tableoff = 0
        end

        axi = Axis(F[Int64(i+tableoff),1];
            #title = name, 
            #ylabel = units,

            #xticks = WilkinsonTicks(10),
            #yticks = WilkinsonTicks(10),
            #width = plotWidth,
            #height = rowHeight*heightRatio[i],
        )
        rowsize!(F.layout,i,Auto(ratio))
        #Threads.@threads

        if length(chV) > 1
            colorFlag = true
        end

        if cycleColor == false || colorFlag == true
            colori = 1
        end

        if length(chV) == 1
            colorFlag = false
        end
        
        for ch in chV
            if name == ""
                name = name*"Ch"*string(ch.id)*": "*ch.name
            else
                name = name*", "*"Ch"*string(ch.id)*": "*ch.name
            end

            if ch.dims[1].tags["core:units"] != "Seconds"
                @warn "Time units not \"Seconds\" is $(ch.dims[2].tags["core:units"])"
            end

            axi.title = name

            if plotRange !== (NaN,NaN)
                lower_bound = plotRange[1]
                upper_bound = plotRange[2]
                condition = findall((time .>= lower_bound) .& (time .<= upper_bound))
                time = time[condition]
                data = data[condition]
            end

            time = Vector{Float64}(ch.dims[1])
            data = Vector{Float64}(ch.dims[2])

            time,data = lttb(time,data,DSthreshold);

            lines!(axi, time, data;
                color = Cycled(colori),
                label = ch.name,
                #rasterize = 1,
            )
            colori += 1

        end

        if i == N
            axi.xlabel = ("Time (Seconds)") # change to pull from tags in case it isnt seconds some day
        end
        
        if length(chV) > 1
            #axislegend(framevisible = false, position = :lt)
            Legend(F[Int64(i),2],axi)
        end
        linkxaxes!(content(F[1,1]),axi)

        axi.yticks = LinearTicks(10)
        axi.xticks = LinearTicks(20)

    end

    if tablePos != 0
        axt = Axis(F[Int64(tablePos),1])
        hidedecorations!(axt)
        render_table(axt,table)
        
    end

    rowgap!(F.layout,5)
    return F
    empty!(F)
end