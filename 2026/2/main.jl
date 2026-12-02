include("../utils.jl")

function getinput()
    return readlines("2/input.in", keep=false)
end

function traversewaypoints(input)::Int
    current = 0
    totalsteps = 0

    for next in input
        totalsteps += 1
        current = (current + 1) % 6
        while current != next
            totalsteps += 1
            current = (current + 1) % 6
        end
    end

    return totalsteps
end

function part1()

    "roygb"

    nums = Dict("r"=>0, "o"=>1, "y"=>2, "g"=>3, "b"=>4, "v"=>5)

    input = map(x -> nums[x], split(getinput()[1], ""))
    
    return traversewaypoints(input)
end

function part2()
    nums = Dict("r"=>5, "o"=>1, "y"=>2, "g"=>3, "b"=>4, "v"=>5)

    input = map(x -> nums[x], split(getinput()[1], ""))
    
    sort!(input, rev=true)
    
    return traversewaypoints(input)
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

