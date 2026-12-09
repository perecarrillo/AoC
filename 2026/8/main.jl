include("../utils.jl")
using Format

function getinput()
    return readlines("8/input.in", keep=false)
end

function extendpassword(initial, upto, step = 1)
    extended = initial * reverse(initial[step:step+step-1])

    if length(extended) < upto
        return extendpassword(extended, upto, step + 1)
    end
    return extended
    
end

function part1()
    input = getinput()

    password = split(input[1], " ")[end]
    start = parse(Int, split(input[2], " ")[end])
    length = parse(Int, split(input[3], " ")[end])

    println("Password: $password")
    println("Start: $start")
    println("Length: $length")

    longpasswd = extendpassword(password, start + length)

    # println(longpasswd)

    return longpasswd[start:start+length-1]
end

# returns the start of the reversed result
function reducepassword(password, start, len)
    stepstoreach::Int = 0

    while (stepstoreach * (stepstoreach - 1))/2 + length(password) < (start + len)
        stepstoreach += 1
    end

    sequencelength = ((stepstoreach * (stepstoreach - 1))/2 + length(password))

    sizefromend = sequencelength - start

    passwordorigin = Int(stepstoreach + sizefromend)

    return passwordorigin
end

function part2()
    input = getinput()

    password = split(input[1], " ")[end]
    start = parse(Int, split(input[2], " ")[end]) + 100000000000000
    len = parse(Int, split(input[3], " ")[end])

    println("Password: $password")
    println("Start: $start")
    println("Length: $len")
    println("End: $(start + len)")

    newstart = reducepassword(password, start, len)

    newnewstart = reducepassword(password, newstart, len)

    longpassword = extendpassword(password, newnewstart + len)

    code = longpassword[newnewstart:newnewstart+len-1]

    return code

    # stepstoreach::Int = 0

    # while (stepstoreach * (stepstoreach - 1))/2 + length(password) < (start + len)
    #     stepstoreach += 1
    # end

    # sequencelength = ((stepstoreach * (stepstoreach - 1))/2 + length(password))

    # println("Sequence length: $(format(sequencelength))")
    # println("Steps to reach: $stepstoreach")

    # sizefromend = sequencelength - start

    # println("Size from end: $(format(sizefromend))")

    # passwordorigin = stepstoreach + sizefromend # reversed

    # println("Password Origin: $(format(passwordorigin))")

    # findfirst("caacbede", longpasswd)

    # step = 1
    # while true
    #     password = extendpassword(password, 0, step)

    #     step += 1
        
    #     println("After step $step: $password")

    #     if step > 100
    #         break
    #     end
    # end


end

function main()

    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")

end

main()

