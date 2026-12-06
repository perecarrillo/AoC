include("../utils.jl")

function getinput()
    return readlines("6/input.in", keep=false)
end

function addorappend(dict, key, value)
    if key in keys(dict)
        push!(dict[key], value)
    else
        dict[key] = [value]
    end
end

function getcorners(connections)
    corners = Set()
    for (k, v) in pairs(connections)
        if length(v) == 2
            push!(corners, k)
        end
    end
    return corners
end

function getedges(connections)
    edges = Set()
    for (k, v) in pairs(connections)
        if length(v) == 3
            push!(edges, k)
        end
    end
    return edges
end

function getconnected(connections, light, possiblekeys)
    return Set([k for k in possiblekeys if light in connections[k]])
end

function buildmap(connections)
    size = Int(sqrt(length(keys(connections))))
    corners = getcorners(connections)
    edges = getedges(connections)

    push!(edges, corners...)

    lights = Set(filter(x->!(x in edges), keys(connections)))

    m = zeros(Int, size, size)

    m[1,1] = first(corners)
    pop!(edges, m[1,1])

    # Set contour
    for i in 2:size
        connected = getconnected(connections, m[1,i-1], edges)
        next = first(connected)
        m[1,i] = next
        pop!(edges, next)
    end
    for j in 2:size
        connected = getconnected(connections, m[j-1, size], edges)
        next = first(connected)
        m[j, size] = next
        pop!(edges, next)
    end
    for j in 2:size
        connected = getconnected(connections, m[j-1, 1], edges)
        next = first(connected)
        m[j, 1] = next
        pop!(edges, next)
    end
    for i in 2:size-1
        connected = getconnected(connections, m[size,i-1], edges)
        next = first(connected)
        m[size,i] = next
        pop!(edges, next)
    end

    for i in 2:size-1
        for j in 2:size-1
            connectedtop = getconnected(connections, m[i-1,j], lights)
            connectedleft = getconnected(connections, m[i,j-1], lights)
            next = first(intersect(connectedtop, connectedleft))
            m[i,j] = next
            pop!(lights, next)
        end
    end

    return m
end

function part1()
    input = split.(getinput(), "-")

    connections = Dict()

    for (l, con) in input
        for c in split(con, ",")
            addorappend(connections, parse(Int, l), parse(Int, c))
            addorappend(connections, parse(Int, c), parse(Int, l))
        end
    end

    m = buildmap(connections)

    # display(m)

    s = size(m)
    return m[div(s[1], 2)+1, div(s[2], 2)+1]
end

function part2()
    input = split.(getinput(), "-")

    connections = Dict()

    for (l, con) in input
        for c in split(con, ",")
            addorappend(connections, parse(Int, l), parse(Int, c))
            addorappend(connections, parse(Int, c), parse(Int, l))
        end
    end

    m = buildmap(connections)
    m2 = m
    
    for r in 0:3
        for fh in [true, false]
            for fv in [true, false]
                m2 = rotl90(m, r)
                if fh
                    reverse!(m2, dims=1)
                end
                if fv
                    reverse!(m2, dims=2)
                end
                # display(m2)
                m2 = [m2[:,i] for i in 1:size(m,2)]

                idx1 = findindices2d(m2, 1)[1]
                idx2 = findindices2d(m2, 2)[1]
                idx3 = findindices2d(m2, 3)[1]
                idx2026 = findindices2d(m2, 2026)[1]

                if ((idx1[1])-47 == (idx2[1])-29) && ((idx2[1])-29 == (idx3[1])-56) && ((idx1[2])-30 == (idx2[2])-59) && ((idx2[2])-59 == (idx3[2])-35)
                    propi = 56 - (idx3[1])
                    propj = 35 - (idx3[2])
                    
                    # println("1: $idx1 --> 11, 20 ### $((idx1[1]+1)-11), $((idx1[2]+1)-20)")
                    # println("2: $idx2 --> 10, 22 ### $((idx2[1]+1)-10), $((idx2[2]+1)-22)")
                    # println("3: $idx3 --> 12, 20 ### $((idx3[1]+1)-12), $((idx3[2]+1)-20)")
                    # println("7: $idx2026 --> 12, 22 ### $((idx2026[1]+1)-12), $((idx2026[2]+1)-22)")
                    println("$idx1 --> 47, 30 ### $((idx1[1])-47), $((idx1[2])-30)")
                    println("$idx2 --> 29, 59 ### $((idx2[1])-29), $((idx2[2])-59)")
                    println("$idx3 --> 56, 35 ### $((idx3[1])-56), $((idx3[2])-35)")
                    println("$idx2026 --> $(idx2026[1]+propi), $(idx2026[2]+propj)")

                    return "$(idx2026[1]+propi),$(idx2026[2]+propj)"
                end


            end
        end
    end
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

