function CHInfo(chV::Vector{SomatSIE.Channel})
    df = DataFrame(
        id = Real[],
        name = String[],
        description = String[],
        units = String[],
        sr = Real[],
        datatype = String[],
        sampleN = Real[],
        filtfreq = Real[],
        filttype = String[],
        label = String[],
        range = Tuple{<:Real,<:Real}[],
        timelabel = String[],
        timeunits = String[],
        eunits = String[],
        erange = Tuple{<:Real,<:Real}[],
        connector = String[],
        )

    for ch in chV
        sampleN = length(ch.dims[1])
        range = (ch.rangemin,ch.rangemax)
        erange = (ch.erangemin,ch.erangemax)

        push!(df, (
            id = ch.id,
            name = ch.name,
            description = ch.description,
            units = ch.dims[2].units,
            sr = ch.sr,
            datatype = ch.datatype,
            sampleN = sampleN,
            filtfreq = ch.filtfreq,
            filttype = ch.filttype,
            label = ch.dims[2].label,
            range = range,
            timelabel = ch.dims[1].label,
            timeunits = ch.dims[1].units,
            eunits = ch.eunits,
            erange = erange,
            connector = try ch.tags["somat:connector"] catch e "" end
            ))
    end

    return df
end