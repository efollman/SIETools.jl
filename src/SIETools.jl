module SIETools

using CairoMakie
using Statistics
using DataFrames
using Colors
using SomatSIE
using Reexport

#probably figure out a more elegant way of handling this
mytheme = Theme(
    Axis = (
        yminorgridvisible = true,
        yminorticks = IntervalsBetween(5)
    ),
    Figure = (
        figure_padding = 5,
    ),
#fontsize = 14,
linewidth = 0.7,
#backgroundcolor= :gray,
    
)
mythemeLatex = merge(mytheme, theme_latexfonts())
mythemeDarkLatex = merge(mythemeLatex, theme_dark())
set_theme!(mythemeLatex)

CairoMakie.activate!(type = "svg");

include("markerExtractor.jl")
include("printCH.jl")
include("SIETidyr.jl")
include("plotTools.jl")
include("makeVertChartGen.jl")
include("canErr.jl")
include("filters.jl")
include("fileTree.jl")


export makeChart
export markExtract
export CHInfo
export moving_mean
export modZ_max

export tidySIE

export canErrFindr

export gaussian_filter

export doTree
export isSIE

end
