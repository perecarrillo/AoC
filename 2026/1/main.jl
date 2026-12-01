include("../utils.jl")

function getinput()
    return readlines("1/input.in", keep=false)
end

function part1()
    input = getinput()
    
    d = Dict()

    for line in input
        if line in keys(d)
            d[line] += 1
        else
            d[line] = 1
        end
    end

    max1 = reduce((x, y) -> d[x] > d[y] ? x : y, keys(d))
    d[max1] = 0
    max2 = reduce((x, y) -> d[x] > d[y] ? x : y, keys(d))
    d[max2] = 0
    max3 = reduce((x, y) -> d[x] > d[y] ? x : y, keys(d))

    return parse(Int, max1) * parse(Int, max2) * parse(Int, max3)
end

function part2()
    input = getinput()
    
    d = Dict()

    for line in input
        if line in keys(d)
            d[line] += 1
        else
            d[line] = 1
        end
    end

    max1 = reduce((x, y) -> d[x] < d[y] ? x : y, keys(d))
    d[max1] = 999999999999
    max2 = reduce((x, y) -> d[x] < d[y] ? x : y, keys(d))
    d[max2] = 999999999999
    max3 = reduce((x, y) -> d[x] < d[y] ? x : y, keys(d))

    return parse(Int, max1) * parse(Int, max2) * parse(Int, max3)
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

