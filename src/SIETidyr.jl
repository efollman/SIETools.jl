function tidySIE(chV::Vector{SomatSIE.Channel})
    #UNTESTED
    @warn "not tested with parser changes"

    sieFrame = DataFrame("Channel" => [], "Data" => [], "Time" => [], "Units" => [], "SR" => [])
    for ch in chV
        Data = ch.data.vec
        Time = ch.time.vec
        dataL = length(Data)

        Channel = fill(ch.name,dataL)
        SR = fill(ch.sr,dataL)
        Units = fill(ch.units,dataL)

        frameAppend = DataFrame("Channel" => Channel, "Data" => Data, "Time" => Time, "Units" => Units, "SR" => SR)

        append!(sieFrame,frameAppend)
    end


    return sieFrame
end