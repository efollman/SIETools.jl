#Needs fixing with decoder change/tag changes

function CHInfo(chV::Vector{SomatSIE.AbstractChannel})

    @warn "untested"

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
        )

    for ch in chV
        id = ch.id
        name = ch.name
        description = try ch.tags["core:description"] catch e "" end
        units = try ch.dims[2].tags["core:units"] catch e "" end
        sr = ch.sr
        datatype = try ch.tags["data_type"] catch e "" end
        sampleN = length(ch.dims[1])
        filtfreq = try ch.tags["somat:digital_filter_attenuation_frequency"] catch e NaN end
        filttype = try ch.tags["somat:digital_filter_type"] catch e "" end
        label = try ch.dims[2].tags["core:label"] catch e "" end
        rangemin = try ch.tags["somat:physical_range_min"] catch e NaN end
        rangemax = try ch.tags["somat:physical_range_max"] catch e NaN end
        range = (rangemin,rangemax)
        timelabel = try ch.dims[1].tags["core:label"] catch e "" end
        timeunits = try ch.dims[1].tags["core:units"] catch e "" end
        eunits = try ch.tags["somat:output_units"] catch e "" end
        erangemin = try ch.tags["somat:electrical_range_min"] catch e "" end
        erangemax = try ch.tags["somat:electrical_range_max"] catch e "" end
        erange = (erangemin,erangemax)

        push!(df, (
            id = id,
            name = name,
            description = description,
            units = units,
            sr = sr,
            datatype = datatype,
            sampleN = sampleN,
            filtfreq = filtfreq,
            filttype = filttype,
            label = label,
            range = range,
            timelabel = timelabel,
            timeunits = timeunits,
            eunits = eunits,
            erange = erange,
            ))
    end

    return df
end