module SIETools

using CairoMakie
using Statistics
using DataFrames
using Colors
using SomatSIE
using Reexport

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

global const SIETest = SomatSIE.Test
global const SIECh = SomatSIE.Channel
global const SIEDim = SomatSIE.Dimension

@reexport using SomatSIE


include("markerExtractor.jl")
include("printCH.jl")
include("analysisTools.jl")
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
export sustained_max

export tidySIE

export canErrFindr

export gaussian_filter

export doTree
export isSIE
export isHDF5
export isJLD2
export basicChartTree
export SIETreeToHDF5
export SIETreeToJLD2

end
