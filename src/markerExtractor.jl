function markExtract(dataChV::Union{Vector{SomatSIE.Channel},SomatSIE.Channel}, markCh::SomatSIE.Channel; onlyLargest::Bool = true)
    #UNTESTED
    @warn "mark extract untested with parser changes"
    if onlyLargest == false
        @error "onlyLargest = false is not yet supported"
    end

    if typeof(dataCH) == SomatSIE.Channel
        dataCH = [dataCH]
    end

    mData::Vector{<:Real} = markCh.data.vec
    mSR::Float64 = markCh.sr
    mInd::Dict{UInt,Tuple{Float64,Float64}} = markerIndex(mData,mSR)

    extractedDataChV::Vector{SomatSIE.Channel} = Vector{SomatSIE.Channel}([])
    chST::Float64 = 0
    
    for ch in dataChV
        chData = ch.data.vec
        chSR = ch.sr
        
        extractData = []
        extractTime = []
        for dim in ch.dims
            chData = sieData[key]["v1"]
            chTime = 
            chSR = sieData[key]["tags"]["core:sample_rate"]
            extractedData[key][indKey] = 

            extractData = copy(chData[Int(floor(mInd[indKey][1]*chSR)+1):Int(floor(mInd[indKey][2]*chSR)+1)])
            extractTime = copy(chTime[Int(floor(mInd[indKey][1]*chSR)+1):Int(floor(mInd[indKey][2]*chSR)+1)])
        end

        newCH = SomatSIE.Channel(
            copy(ch.name),
            [
                SomatSIE.Dimension(extractTime),ch.time.id,copy(ch.time.tags),
                SomatSIE.Dimension(extractData),ch.time.id,copy(ch.time.tags),
                ],
            ch.id,
            copy(ch.tags)
        )

        push!(extractedDataChV,newCH)

    end

    return extractedDataChV

end


function markerIndex(mData,mSR)
    indexDict::Dict{Int, Vector{Tuple{Int,Int}}} = Dict()
    N::UInt = length(mData)
    let
        prevValue::Int = 0
        indexStart::UInt = 1
        indexEnd::UInt = 0
        for i = 1:N
            currValue = Int(mData[i])
            if ((currValue != prevValue) || (i == N)) && i != 1
                indexEnd = i - 1
                if !haskey(indexDict,prevValue)
                    indexDict[prevValue] = []
                end
                indexDict[prevValue] = push!(indexDict[prevValue],(indexStart,indexEnd))
                indexStart = i
            end
            prevValue = currValue
        end
    end
    for j in keys(indexDict)
        let
            maxRange::Int = 0
            maxInd::Int = 1
            for l in eachindex(indexDict[j])
                range = indexDict[j][l][2] - indexDict[j][l][1]
                if range > maxRange
                    maxRange = range
                    maxInd = l
                end
            end
            indexDict[j] = [indexDict[j][maxInd]]
        end
    end
    indexDictReducedTime::Dict{Int, Tuple{Float64,Float64}} = Dict()
    for key in keys(indexDict)
        indexDictReducedTime[key] = (Float64((indexDict[key][1][1]-1)/mSR),Float64((indexDict[key][1][2]-1)/mSR))
    end

    return indexDictReducedTime
end