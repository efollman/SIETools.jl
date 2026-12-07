using SIETools
using SomatSIE
using Test

function test_channel(name, time, data, sr, units)
    channel_tags = SomatSIE.Tags()
    channel_tags["core:sample_rate"] = string(sr)
    channel_tags["core:schema"] = "timhis"
    time_tags = SomatSIE.Tags()
    time_tags["core:units"] = "s"
    data_tags = SomatSIE.Tags()
    data_tags["core:units"] = units

    return SomatSIE.Channel(name, [
        SomatSIE.Dimension(time; id=1, tags=time_tags),
        SomatSIE.Dimension(data; id=2, tags=data_tags),
    ]; tags=channel_tags)
end

@testset "SIETools.jl" begin
    @testset "channel windows" begin
        ch = test_channel("data", collect(0.0:0.25:2.75), collect(1.0:12.0), 4, "V")

        window = ch_window(ch, 1, 2)
        @test window !== ch
        @test window.time.vec == collect(1.0:0.25:1.75)
        @test window.data.vec == collect(5.0:8.0)
        @test length(ch.data.vec) == 12

        groups = ch_window([[ch]], 0, 0.5)
        @test groups[1][1].data.vec == [1.0, 2.0]
        @test length(ch.data.vec) == 12

        ch_window(ch, 0, 0.5; copy=false)
        @test ch.data.vec == [1.0, 2.0]
    end

    @testset "SI unit conversion" begin
        ch = test_channel("pressure", [0.0, 1.0], [1.0, 2.0], 1, "psi")
        ch.tags["somat:physical_range_max"] = "100"
        ch.tags["somat:physical_range_min"] = "-100"
        ch.tags["somat:zero_offset_value"] = "10"

        @test si_convert!(ch) === nothing
        @test ch.data.vec ≈ [0.0689475729, 0.1378951458]
        @test ch.data.units == "bar"
        @test parse(Float64, ch.tags["somat:physical_range_max"]) ≈ 6.89475729
        @test parse(Float64, ch.tags["somat:physical_range_min"]) ≈ -6.89475729
        @test parse(Float64, ch.tags["somat:zero_offset_value"]) ≈ 0.689475729
        @test si_convert!(ch) === nothing
        @test ch.data.vec ≈ [0.0689475729, 0.1378951458]

        flow_ch = test_channel("flow", [0.0, 1.0], [1.0, 2.0], 1, "gpm")
        si_convert!(flow_ch)
        @test flow_ch.data.vec ≈ [3.785411784, 7.570823568]
        @test flow_ch.data.units == "lpm"
    end

    @testset "marker extraction" begin
        marker_data = [0, 5, 5, 0, 5, 5, 5, 0]
        @test markerIndex(marker_data, 2, 5) == (5, 7)

        data_ch = test_channel("data", collect(0.0:0.25:4.75), collect(1.0:20.0), 4, "V")
        marker_ch = test_channel("marker", collect(0.0:0.5:3.5), marker_data, 2, "marker")
        @test markExtract(data_ch, marker_ch, 5) == [9.0, 10.0, 11.0, 12.0, 13.0]
        @test_throws ErrorException markExtract(data_ch, marker_ch, 7)
        @test_throws ArgumentError markExtract(data_ch, marker_ch, 5; onlyLargest=false)
    end
end
