include("../utils.jl")

function getinput()
    return readlines("9/input.in", keep=false)
end

@enum From Top Right Bottom Left

@enum Possibilities begin
    False = 0
    True = 1
    Maybe = 10
end

Base.:+(a::Possibilities, b::Possibilities) = Int(a) + Int(b)
Base.:+(a::Int, b::Possibilities) = a + Int(b)

function isconnectable(mainboard, i, j, from::From)
    if isin(mainboard, i, j)
        if from == Top && mainboard[i][j] in ("L", "J", "|") ||
        from == Right && mainboard[i][j] in ("L", "F", "-") ||
        from == Bottom && mainboard[i][j] in ("7", "F", "|") ||
        from == Left && mainboard[i][j] in ("7", "J", "-")

            return True
        elseif mainboard[i][j] == "."
            return Maybe
        end
    end

    return False
end

function fillmainboard1step(mainboard)
    changedsomething = false
    for i in 1:length(mainboard)
        for j in 1:length(mainboard[i])
            if mainboard[i][j] != "."
                continue
            end

            iscontop = isconnectable(mainboard, i-1, j, Bottom)
            isconbot = isconnectable(mainboard, i+1, j, Top)
            isconlef = isconnectable(mainboard, i, j-1, Right)
            isconrig = isconnectable(mainboard, i, j+1, Left)

            consum = iscontop + isconbot + isconlef + isconrig

            if consum % 10 == 2 || consum == 20 || consum == 11
                # 20 = maybe + maybe + false + false
                # 2 = true + true + false + false
                # 12 = true + true + maybe + false
                # 22 = true + true + maybe + maybe
                # 11 = maybe + true + false + false

                changedsomething = true
    
                if isconbot == True && isconrig == True
                    mainboard[i][j] = "F"
                elseif isconbot == True && isconlef == True
                    mainboard[i][j] = "7"
                elseif iscontop == True && isconrig == True
                    mainboard[i][j] = "L"
                elseif iscontop == True && isconlef == True
                    mainboard[i][j] = "J"
                elseif iscontop == True && isconbot == True
                    mainboard[i][j] = "|"
                elseif isconlef == True && isconrig == True
                    mainboard[i][j] = "-"
                elseif isconbot != False && isconrig != False
                    mainboard[i][j] = "F"
                elseif isconbot != False && isconlef != False
                    mainboard[i][j] = "7"
                elseif iscontop != False && isconrig != False
                    mainboard[i][j] = "L"
                elseif iscontop != False && isconlef != False
                    mainboard[i][j] = "J"
                elseif iscontop != False && isconbot != False
                    mainboard[i][j] = "|"
                elseif isconrig != False && isconlef != False
                    mainboard[i][j] = "-"
                else
                    throw("WTF")
                end
            end

        end
    end

    return changedsomething
end

function fillmainboard(mainboard)
    changedsomething = true

    while changedsomething
        # display(mainboard)
        changedsomething = fillmainboard1step(mainboard)
    end
end

function getcost(mainboard)
    costs = Dict("|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13)

    total = 0

    for i in 1:length(mainboard)
        for j in 1:length(mainboard[i])
            if mainboard[i][j] != "." && mainboard[i][j] != "#"
                cost = costs[mainboard[i][j]] * (1 + (i-1) + (j-1)*1000)
                total += cost
            end
        end
    end

    return total

end

function part1()
    input = split.(getinput(), "")
    
    fillmainboard(input)

    cost = getcost(input)

    return cost
end

function repairmainboard(mainboard)
    
    fillmainboard(mainboard)

end

function part2()
    input = split.(getinput(), "")

    # TODO: Set each tile as {value, possiblevalues}
    # Fill
    # 1. Apply next possiblevalue and remove from possiblevalues
    # 2. Fill
    # 3. Somehow, check that it does not close any loops and that it is possible
    # 4. Repeat
    
    # Check for loops: keep a loopid for each cell. During fill, maintain a dict of loops that are the same, and check that you do not close any loop with each added piece (also during applynextpossiblevalue)
    
    repairmainboard(input)

    cost = getcost(input)

    return cost
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

