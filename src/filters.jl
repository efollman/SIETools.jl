function gaussian_filter(data::Vector, k::Real)::Vector{Float64}
    k = Int(round(k))
    if length(data) < k
        @warn "window larger than dataset"
        return 0
    end
    sig = k/(3*2) #3 standard deviations from center value to edge
    k2::Int = ceil(k/2)
    x = LinRange(-k2,k2,2*k2)
    gx::Vector{Float64} = (1/sqrt(2*pi*sig)).*ℯ.^((-x.^2)./(2*sig^2))
    gx = gx .* 1/sum(gx) #normalize

    steprange = (k2):round(k/10):(length(data)-k2)
    outdata::Vector{Float64} = fill(Float64(0),length(steprange))

    for i = 1:length(steprange)
        j = steprange[i]
        datak = @view data[Int(j-k2+1):Int(j+k2)]
        outdata[i] = sum(datak.*gx)
    end
    
    return outdata
end

function moving_mean(x::Vector, k::Int)
    n = length(x)
    if n < k
        return Float64[]
    end
    m = similar(x, n - k + 1)
    s = sum(@views x[1:k])
    m[1] = s / k
    for i in 2:(n - k + 1)
        s = s - x[i - 1] + x[i + k - 1]
        m[i] = s / k
    end
    return m
end

function median_filter(data::Vector, k::Real) #just a worse version of moving_mean?
    k = Int(round(k))
    if length(data) < k
        @warn "window larger than dataset"
        return 0
    end
    k2::Int = ceil(k/2)
    outdata::Vector{Float64} = []

    for i = (k2):(length(data)-k2)
        push!(outdata,median(data[Int(i-k2+1):Int(i+k2)]))
    end
    outdata = [fill(outdata[1],k2);outdata;fill(outdata[1],k2-1)]
    return outdata
end

function modZ_max(data::Vector{<:Real}, window::Int)
    m::Float64 = typemin(Float64)
    currSum::Float64 = 0
    currDiv::Float64 = 0
    for i = 1:Int(round(window/10)):(length(data)-window)
        datawindow = @view data[i:i+window]

        currSum = 0
        currDiv = 0

        #Mod-z outlier:
        xm = median(datawindow)
        MAD = median(abs.(datawindow .- xm))

        for e in datawindow
            if (0.6745*(e-xm))/MAD <= 3.5
                currSum += e
                currDiv += 1
            else
                continue
            end
        end

        if currDiv == 0
            currMean = 0
        else
            currMean = currSum/currDiv
        end
        if currMean >= m
            m = currMean
        end
    end

    return m
end

function modZ_filter(data::Vector,window::Real)
    window = round(window)
    m::Float64 = typemin(Float64)
    currSum::Float64 = 0
    currDiv::Float64 = 0
    outdata::Vector{Float64} = []
    for i = 1:Int(round(window/10)):(length(data)-window)
        datawindow = @view data[i:i+window]

        currSum = 0
        currDiv = 0
        
        xm = median(datawindow)
        MAD = median(abs.(datawindow .- xm))

        for e in datawindow
            if (0.6745*(e-xm))/MAD <= 3.5
                currSum += e
                currDiv += 1
            else
                continue
            end
        end

        if currDiv == 0
            currMean = NaN
        else
            currMean = currSum/currDiv
        end
        if currMean >= m
            m = currMean
        end
        push!(outdata,currMean)
    end

    return outdata
end

function savitzkyGolay() #smoothing algorithm unimplemented
end