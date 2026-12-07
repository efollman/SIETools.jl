"""
    ch_window(ch, t1, t2; copy=true)

Return the samples from `t1` to `t2` seconds after the channel's first
sample. By default, the channel is copied before its dimensions are shortened.
"""
function ch_window(ch_in::SomatSIE.Channel, t1::Real, t2::Real; copy::Bool=true)::SomatSIE.Channel
    isfinite(t1) && isfinite(t2) || throw(ArgumentError("Window bounds must be finite"))
    0 <= t1 <= t2 || throw(ArgumentError("Expected 0 <= t1 <= t2"))

    all(dim -> dim isa SomatSIE.Dimension, ch_in.dims) ||
        throw(ArgumentError("ch_window requires a mutable, in-memory SomatSIE.Channel"))
    isempty(ch_in.dims) && throw(ArgumentError("Cannot window a channel without dimensions"))
    isempty(first(ch_in.dims).vec) && throw(ArgumentError("Cannot window an empty channel"))

    sr = ch_in.sr
    isfinite(sr) && sr > 0 || throw(ArgumentError("Channel sample rate must be finite and positive"))
    start = first(ch_in.dims).vec[1]
    isfinite(start) || throw(ArgumentError("First channel time sample must be finite"))

    firstidx = floor(Int, start + t1 * sr) + 1
    lastidx = ceil(Int, start + t2 * sr)
    sample_count = length(first(ch_in.dims).vec)
    1 <= firstidx <= sample_count + 1 ||
        throw(BoundsError(first(ch_in.dims).vec, firstidx))
    0 <= lastidx <= sample_count ||
        throw(BoundsError(first(ch_in.dims).vec, lastidx))
    all(dim -> length(dim.vec) == sample_count, ch_in.dims) ||
        throw(DimensionMismatch("All channel dimensions must have equal lengths"))

    ch = copy ? deepcopy(ch_in) : ch_in
    for dim in ch.dims
        dim.vec = dim.vec[firstidx:lastidx]
    end
    return ch
end

"""
    ch_window(channels, t1, t2; copy=true)

Apply [`ch_window`](@ref) to each channel in a vector.
"""
function ch_window(chV_in::Vector{SomatSIE.Channel}, t1::Real, t2::Real; copy::Bool=true)::Vector{SomatSIE.Channel}
    chV = copy ? deepcopy(chV_in) : chV_in
    for ch in chV
        ch_window(ch, t1, t2; copy=false)
    end
    return chV
end

"""
    ch_window(channel_groups, t1, t2; copy=true)

Apply [`ch_window`](@ref) to each channel in a vector of channel vectors.
"""
function ch_window(chVoV_in::Vector{Vector{SomatSIE.Channel}}, t1::Real, t2::Real; copy::Bool=true)::Vector{Vector{SomatSIE.Channel}}
    chVoV = copy ? deepcopy(chVoV_in) : chVoV_in
    for chV in chVoV
        ch_window(chV, t1, t2; copy=false)
    end
    return chVoV
end

"""
    si_convert!(ch)

Convert pressure in psi to bar or flow in gpm to lpm, updating the data units
and known physical-range tags in place. Other units are left unchanged.
"""
function si_convert!(ch::SomatSIE.Channel)
    scale, new_unit = if lowercase(ch.data.units) == "psi"
        (0.0689475729, "bar")
    elseif lowercase(ch.data.units) == "gpm"
        (3.785411784, "lpm")
    else
        return nothing
    end

    eltype(ch.data.vec) <: AbstractFloat ||
        throw(ArgumentError("Unit conversion requires floating-point channel data"))

    scaled_tags = Pair{String,String}[]
    for key in ("somat:physical_range_max", "somat:physical_range_min", "somat:zero_offset_value")
        if haskey(ch.tags, key)
            value = ch.tags[key]
            value isa AbstractString || continue
            push!(scaled_tags, key => string(parse(Float64, value) * scale))
        end
    end

    ch.data.vec .*= scale
    ch.data.tags["core:units"] = new_unit
    for (key, value) in scaled_tags
        ch.tags[key] = value
    end

    return nothing
end

"""
    markerIndex(marker_data, marker_sr, marker)

Return the start and end indices of the longest contiguous run equal to
`marker`. `marker_sr` is retained for compatibility; indices are sample-based.
"""
function markerIndex(mData::AbstractVector{<:Real}, _mSR::Real, num::Integer)
    best = (0, 0)
    best_length = 0
    index_start = 0

    for i in eachindex(mData)
        if mData[i] == num
            index_start == 0 && (index_start = i)
        elseif index_start != 0
            index_end = i - 1
            segment_length = index_end - index_start + 1
            if segment_length > best_length
                best = (index_start, index_end)
                best_length = segment_length
            end
            index_start = 0
        end
    end

    if index_start != 0
        index_end = lastindex(mData)
        segment_length = index_end - index_start + 1
        if segment_length > best_length
            best = (index_start, index_end)
        end
    end

    return best
end

"""
    markExtract(data_channel, marker_channel, marker; onlyLargest=true)

Return a view of `data_channel` covering the longest contiguous occurrence
of `marker` in `marker_channel`.
"""
function markExtract(dataCh::SomatSIE.Channel, markCh::SomatSIE.Channel, num::Integer; onlyLargest::Bool=true)
    onlyLargest || throw(ArgumentError("onlyLargest=false is not supported"))
    isempty(dataCh.data.vec) && throw(ArgumentError("Cannot extract from an empty data channel"))

    mark_sr = markCh.sr
    data_sr = dataCh.sr
    isfinite(mark_sr) && mark_sr > 0 ||
        throw(ArgumentError("Marker channel sample rate must be finite and positive"))
    isfinite(data_sr) && data_sr > 0 ||
        throw(ArgumentError("Data channel sample rate must be finite and positive"))

    index = markerIndex(markCh.data.vec, mark_sr, num)
    index == (0, 0) && error("Marker value $num is missing from channel $(markCh.name)")

    start_time = (index[1] - 1) / mark_sr
    end_time = (index[2] - 1) / mark_sr
    firstidx = clamp(ceil(Int, start_time * data_sr) + 1, 1, length(dataCh.data.vec))
    lastidx = clamp(floor(Int, end_time * data_sr) + 1, 1, length(dataCh.data.vec))

    if firstidx > lastidx
        nearest = clamp(round(Int, ((start_time + end_time) / 2) * data_sr) + 1,
                        1, length(dataCh.data.vec))
        firstidx = nearest
        lastidx = nearest
    end

    return view(dataCh.data.vec, firstidx:lastidx)
end
