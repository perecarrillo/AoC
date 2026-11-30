include("../utils.jl")

function getinput()
    return readlines("12/input.in", keep=false)
end

function fullness(shape)
    return count.(==('#'), shape) |> sum
end

function easyfits(region, shapes)
    x,y = parse.(Int, split(split(region, ": ")[1], "x"))
    quantities = parse.(Int, split(split(region, ": ")[2], " "))

    # Check trivial solution. Consider each shape as completely full
    totalpresents = sum(quantities)
    onerow = x ÷ 3
    onecol = y ÷ 3

    if onerow * onecol >= totalpresents
        return true
    end

    return false
end

function easynotfits(region, shapes)
    x,y = parse.(Int, split(split(region, ": ")[1], "x"))
    quantities = parse.(Int, split(split(region, ": ")[2], " "))

    # Check definitely false solution
    totalpositions = sum(i -> quantities[i]*fullness(shapes[i-1]), eachindex(quantities))
    
    if totalpositions > x*y
        return true
    end

    return false
end

function fits(region, shapes)
    # x,y = parse.(Int, split(split(region, ": ")[1], "x"))
    # quantities = parse.(Int, split(split(region, ": ")[2], " "))

    if easyfits(region, shapes)
        return true
    elseif easynotfits(region, shapes)
        return false
    end
    
    return false
end

function part1()
    shapes..., regions = splitby(==(""), getinput(), keep=false)

    shapes = Dict(parse(Int, s[1][1:end-1]) => s[2:end] for s in shapes)

    ef = sum(r->easyfits(r, shapes), regions)
    enf = sum(r->easynotfits(r, shapes), regions)

    println("Check ranges from $ef to $(length(regions) - enf)")
    
    return sum(r->fits(r, shapes), regions)
end

function part2()
    input = getinput()
    
    for line in input
        # println(line)
    end

    return 0
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

