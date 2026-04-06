#!/usr/bin/env julia
##
## Run individual Circuitscape.jl tests from the BigTests suite.
##
## Usage:
##   julia --project=. run.jl 1m/1m.ini
##   julia --project=. run.jl 6m/6m-all.ini
##   julia --project=. run.jl verify/config_files/250k.ini
##   julia --project=. run.jl CarlosAllToOne/test1000.ini
##   julia --project=. run.jl Ill-Conditioned   # runs all ill-conditioned tests

using Circuitscape

function run_ini(inifile)
    println("=" ^ 60)
    println("Running: $inifile")
    println("=" ^ 60)
    t = @elapsed result = compute(inifile)
    println("Completed in $(round(t, digits=2)) seconds")
    println()
    return result
end

function run_ill_conditioned()
    root = joinpath(@__DIR__, "Ill-Conditioned")

    # 1m_succeeds: 1000x1000 with 10^8 magnitude variation
    println("Ill-Conditioned: 1m_succeeds (1000x1000, mag=10^8)")
    inifile = joinpath(root, "1m_succeeds", "1m_succeeds.ini")
    if isfile(inifile)
        run_ini(inifile)
    else
        println("  INI file not found — create one or run via create_and_run below")
    end

    # 6m: 2000x3000 with 10^8 magnitude variation
    println("Ill-Conditioned: 6m (2000x3000, mag=10^8)")
    inifile = joinpath(root, "6m", "6m.ini")
    if isfile(inifile)
        run_ini(inifile)
    else
        println("  INI file not found — create one or run via create_and_run below")
    end
end

if length(ARGS) == 0
    println("""
    Usage:
      julia --project=. run.jl <ini-file>
      julia --project=. run.jl Ill-Conditioned

    Examples:
      julia --project=. run.jl 1m/1m.ini
      julia --project=. run.jl 6m/6m-all.ini
      julia --project=. run.jl 1m/1m-20points.ini
      julia --project=. run.jl verify/config_files/250k.ini
      julia --project=. run.jl CarlosAllToOne/test1000.ini

    Available .ini files:""")
    for f in sort(filter(f -> endswith(f, ".ini"), readdir(@__DIR__, join=false)))
        # skip top-level, look in subdirs
    end
    for d in sort(readdir(@__DIR__))
        dp = joinpath(@__DIR__, d)
        isdir(dp) || continue
        for f in sort(filter(x -> endswith(x, ".ini"), readdir(dp)))
            println("      $d/$f")
        end
        # Check one level deeper
        for sd in sort(readdir(dp))
            sdp = joinpath(dp, sd)
            isdir(sdp) || continue
            for f in sort(filter(x -> endswith(x, ".ini"), readdir(sdp)))
                println("      $d/$sd/$f")
            end
        end
    end
elseif ARGS[1] == "Ill-Conditioned"
    run_ill_conditioned()
else
    for inifile in ARGS
        path = isabspath(inifile) ? inifile : joinpath(@__DIR__, inifile)
        if !isfile(path)
            println("ERROR: File not found: $path")
            continue
        end
        run_ini(path)
    end
end
