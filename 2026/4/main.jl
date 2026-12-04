include("../utils.jl")

function getinput()
    return readlines("4/input.in", keep=false)
end

function testprint(barcode, size)
    pattern = ['?' for _ in 1:size]
    for (i, inst) in enumerate(barcode)
        patternidx = (i-1)%size + 1
        # println(i, inst, (i-1)%size + 1, pattern)
        if inst == '?'
            continue
        elseif pattern[patternidx] == '?'
            pattern[patternidx] = inst
        elseif pattern[patternidx] != inst
            return nothing 
        end
    end
    return pattern
end

function solvebarcode(barcode)

    for i in 1:length(barcode)
        t = testprint(barcode, i)
        if !isnothing(t)
            return t
        end
    end
end

function part1()
    input = getinput()
    
    total = 0
    for line in input
        total += length(solvebarcode(line))
    end

    return total
end

function part2()
    input = prod(getinput())
    
    return length(solvebarcode(input))
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

