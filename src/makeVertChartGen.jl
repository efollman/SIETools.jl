#=
Function to batch proccess parsed sie data and plot channels, Semi-configurable but mostly optimized for ease of use.

This desperately needs a refactor at some point, control flow is kind of a bodged mess in a mega function right now and its not ideal to work on.
=#

function makeChart(chVoVin::Union{Vector{<:Vector{<:SomatSIE.Channel}},Vector{<:SomatSIE.Channel}};
    title::String = "",
    plotRange::Tuple{<:Real, <:Real} = (NaN,NaN),
    DSthreshold::Integer = 10000,
    rowSize::Tuple{<:Integer,<:Integer} = (1000,300),
    heightRatio::Vector{<:Real} = Vector{Float64}([]),
    cycleColor::Bool = true,
    table::DataFrame = DataFrame(),
    tablePos::Real = 0,
    showChNum = true,
    )::Makie.Figure

    chVoV::Vector{Vector{SomatSIE.Channel}} = []
    
    if !(chVoVin isa Vector{<:Vector})
        for ch in chVoVin
            push!(chVoV,Vector{SomatSIE.Channel}([ch]))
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
    colori::UInt = 1
    for (chV,ratio,i) in zip(chVoV,heightRatio,1:N)

        datamin = Inf
        datamax = -Inf

        units::String = ""
        name::String = ""

        units = chV[1].data.units

        if tablePos != 0 && i >= tablePos
            tableoff = 1
        else
            tableoff = 0
        end

        axi = Axis(F[Int64(i+tableoff),1];
            #title = name, 
            ylabel = units,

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

            if showChNum == true
                chName = "Ch"*string(ch.id)*": "*ch.name
            else
                chName = ch.name
            end

            if name == ""
                name = name*chName
            else
                name = name*", "*chName
            end

            if ch.time.units != "Seconds"
                @warn "Time units not \"Seconds\" is $(ch.time.units)"
            end

            

            time = ch.time.vec
            data = ch.data.vec

            if plotRange !== (NaN,NaN)
                lower_bound = plotRange[1]
                upper_bound = plotRange[2]
                condition = findall((time .>= lower_bound) .& (time .<= upper_bound))
                time = @view time[condition]
                data = @view data[condition]
            end

            time,data = lttb(time,data,DSthreshold);

            datamin_t = minimum(filter(!isnan,data))
            datamax_t = maximum(filter(!isnan,data))

            if datamin_t < datamin datamin = datamin_t end
            if datamax_t > datamax datamax = datamax_t end

            lines!(axi, time, data;
                color = Cycled(colori),
                label = ch.name,
                #rasterize = 1,
            )
            colori += 1

        end

        axi.title = name

        if i == N
            axi.xlabel = ("Time (Seconds)") # change to pull from tags in case it isnt seconds some day
        end
        
        if length(chV) > 1
            #axislegend(framevisible = false, position = :lt)
            Legend(F[Int64(i),2],axi)
        end

        linkxaxes!(content(F[1,1]),axi)

        #if ratio*rowSize[2] >= 150
        #    axi.yticks = LinearTicks(10)
        #end
        #axi.yticks = LinearTicks(round(Int,10*ratio))
        #axi.yticks = WilkinsonTicks(round(Int,ratio*10); k_min = round(Int,ratio*8), k_max = round(Int,ratio*15))

        myyticks = Makie.PlotUtils.optimize_ticks(datamin,datamax; 
            k_min = 3, 
            k_max = round(Int,ratio*12),
            k_ideal = round(Int,ratio*8),
            strict_span = false,
            granularity_weight = 1/4,
            simplicity_weight = 1/8,
            coverage_weight = 1/2,
            niceness_weight = 1/8,
            )[1] #consider implementing extended wilkinsons to make sure this is actually done correctly cuz the workarounds are tiring

        axi.yticks = myyticks

        
        range = datamax - datamin
        tmin = minimum(myyticks)
        tmax = maximum(myyticks)
        ymin = minimum([datamin - range * 0.05;tmin])
        ymax = maximum([datamax + range * 0.05;tmax])

        ylims!(axi,(ymin,ymax))
        
        axi.xticks = WilkinsonTicks(20; k_min = 15, k_max = 25,
                granularity_weight = 1/2,
                simplicity_weight = 1/6,
                coverage_weight = 1,
                niceness_weight = 1/4,
            )

        if i != N
            axi.xticksvisible = false
            axi.xticklabelsvisible = false
        else
            
            axi.xticklabelrotation = -(2*pi)/8

            #=if timeMax > 120
                axi.xtickformat = ticks -> ["$(round(Int,(t ÷ 60))):$(round(Int,(t-60*(t ÷ 60))))" for t in ticks]
            end=# 
            # fun minute formating idea, ultimately introduces way more problems than its worth rn. should also be an option probably rather than auto-detect.
        end

    end

    if tablePos != 0
        axt = Axis(F[Int64(tablePos),1])
        hidedecorations!(axt)
        render_table(axt,table)
        
    end

    if title != ""
        Label(F[0,1], title, fontsize = 18, font = :bold, tellwidth = false)
    end

    #Bodgin for ylabel alignment
    axV = [c for c in F.content if c isa Axis]
    for ax in axV
        reset_limits!(ax)
    end
    yspace = maximum(tight_yticklabel_spacing!, axV)
    for ax in axV
        ax.yticklabelspace = yspace
    end

    rowgap!(F.layout,5)
    return F
end