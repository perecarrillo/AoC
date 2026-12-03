include("../utils.jl")

function getinput()
    return readlines("3/input.in", keep=false)
end

function checkiftree(map, i, j)
    if isin(map, i, j)
        return map[i][j] == '#'
    end
    return false
end

function part1()
    input = getinput()
    total = 0
    
    for (i, line) in enumerate(input)
        trees = findall('#', line)
        # println(trees)

        for (n, j) in enumerate(trees)
            for j2 in trees[n+1:end]
                size = j2 - j
                # println("Checking tree in ($i,$j), ($(i+size),$j), ($(i),$(j+size)), ($(i+size),$(j+size)): true, $(checkiftree(input, i+size, j)), $(checkiftree(input, i, j+size)), $(checkiftree(input, i+size, j+size))")
                if checkiftree(input, i+size, j) && checkiftree(input, i, j+size) && checkiftree(input, i+size, j+size)
                    total += 1
                end
            end
        end
    end

    return total
end

function part2()
    input = getinput()
    total = 0

    trees = findindices2d(input, '#')

    total = 0

    for (n, tree1) in enumerate(trees)
        for tree2 in trees[n+1:end]
            i1,j1 = tree1
            i2,j2 = tree2
            sizei = i2 - i1
            sizej = j2 - j1
            if checkiftree(input, i1+sizej, j1-sizei) && checkiftree(input, i2+sizej, j2-sizei)
                    total += 1
                end
        end
    end

    return div(total, 2)
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()