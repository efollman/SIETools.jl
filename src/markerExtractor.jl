# function markExtract(dataCh::SomatSIE.Channel, markCh::SomatSIE.Channel, num::Integer; onlyLargest::Bool = true)
#     # this implementation redoes a lot of work, (specifically the index finding with the marker channel) too lazy to fix ngl.
#     if onlyLargest == false
#         @error "onlyLargest = false is not yet supported"
#     end
#
#     index = markerIndex(markCh.data.vec,markCh.sr,num)
#     first::Int = Int(round(index[1]*(markCh.sr/dataCh.sr))+1)
#     last::Int = Int(round(index[2]*(markCh.sr/dataCh.sr)-1))
#     return view(dataCh.data.vec[],first,last) #at least we can avoid a copy
#
# end
#
#
# function markerIndex(mData::Vector{<:Real},mSR::Real,num::Integer)
#     index::Tuple{Int,Int} = (0,0)
#     prevValue::Real = 0 #probably breaks on num = 0 oh well
#     indexStart::Int = 1
#     indexEnd::Int = 0
#
#     for i in eachindex(mData)
#         if (mData[i] == num)
#             if(prevValue != num) indexStart = i end
#         elseif (prevValue == num)
#             indexEnd = i
#             if(indexEnd-indexStart >= index[1] - index[2])
#                 index = (indexStart, indexEnd - 1)
#             end
#         end
#
#         prevValue = mData[i]
#     end
#
#     return index
# end
