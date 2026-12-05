using Combinatorics

include("../utils.jl")

function getinput()
    return readlines("5/input.in", keep=false)
end

function evaluate(combination)
    num = "0"

    for button in combination
        possnum = tryparse(Int, button)
        if possnum !== nothing
            if num == "0"
                num = button
            else
                num *= button
            end
        elseif button[1] == '*'
            num = "$(parse(Int, num) * parse(Int, button[2]))"
        elseif button[1] == '/'
            num = "$(parse(Int, num) ÷ parse(Int, button[2]))"
        elseif button[2:3] == "->"
            num = replace(num, button[1] => button[4])
        elseif button == "oct"
            num = string(parse(Int, num), base=8)
        elseif button == "bksp"
            num = num[1:end-1]
            if num == ""
                num = "0"
            end
        end
    end

    # println("Combination: [$combination] --> $num")

    return parse(Int, num)
end

function part1()
    input = map(x-> x[2:end-1], split(getinput()[1], " "))

    combs = []

    append!(combs, collect(Iterators.product(input)))
    append!(combs, collect(Iterators.product(input, input)))
    append!(combs, collect(Iterators.product(input, input, input)))

    # println(combs)
    
    d = Set()
    
    for comb in combs
        t = evaluate(comb)

        push!(d, t)
    end

    return sum(d)
end

function pressbutton(num, button, buttons, alreadycomputed)
    
    # println("Display: $num, pressing $button, already computed: $alreadycomputed")
    
    possnum = tryparse(Int, button)
    if possnum !== nothing
        if num == "0"
            num = button
        else
            num *= button
        end
    elseif button[1] == '*'
        num = "$(parse(Int, num) * parse(Int, button[2]))"
    elseif button[1] == '/'
        num = "$(parse(Int, num) ÷ parse(Int, button[2]))"
    elseif button[2:3] == "->"
        num = replace(num, button[1] => button[4])
    elseif button == "oct"
        num = string(parse(Int, num), base=8)
    elseif button == "bksp"
        num = num[1:end-1]
        if num == ""
            num = "0"
        end
    end

    if !(num in alreadycomputed) && length(num) <= 4
        push!(alreadycomputed, num)
    
        for b in buttons
            pressbutton(num, b, buttons, alreadycomputed)
        end
    end
end

function part2()
    buttons = map(x-> x[2:end-1], split(getinput()[1], " "))
    
    alreadycomputed = Set()

    for b in buttons
        pressbutton("0", b, buttons, alreadycomputed)
    end

    return sum(map(x -> parse(Int, x), collect(alreadycomputed)))
end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

