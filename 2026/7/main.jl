include("../utils.jl")

using JuMP, SCIP


function getinput()
    return readlines("7/input.in", keep=false)
    # return readlines("7/test.in", keep=false)
end

function getatinstruction(dict, loc, stack=Set(), unfeasible=Set())
    println("Searching $loc, stack: $stack")
    # println("Searching $loc")

    if loc in unfeasible
        println("Unfeasible $loc")
        return nothing
    end

    if loc in stack
        println("Already searching for $loc")
        return nothing
    end

    if !(loc in keys(dict))
        println("Not found $loc")
        return nothing
    end

    atinst = findfirst(x -> x isa AtInstruction, dict[loc])
    if !isnothing(atinst)
        println("Found $loc: $(dict[loc][atinst])")
        return dict[loc][atinst]
    end

    push!(stack, loc)

    possibilities = dict[loc]

    println("Possibilities: $possibilities")
    for p in possibilities

        # requirements = []
        # for x in requires(p)
        #     newstack = copy(stack)
        #     push!(newstack, loc)

        #     instr = getatinstruction(dict, x, newstack)
        #     # instr = getatinstruction(dict, x, stack)

        #     push!(requirements, instr)
        # end

        println("Requirements: $(requires(p))")
        requirements = [getatinstruction(dict, x, stack) for x in requires(p)]


        if any(isnothing, requirements)
            continue
        end

        inst = AtInstruction(loc, getlocation(p, requirements))

        println("Computed $loc: $inst")

        addorpush!(dict, loc, inst)
        # empty!(stack)
        return inst
    end
    push!(unfeasible, loc)
    return nothing
end

abstract type AbstractInstruction end

struct AtInstruction <: AbstractInstruction
    location::String
    position::Tuple{Int, Int}
end

struct FromInstruction <: AbstractInstruction
    location::String
    displacement::Tuple{Int, Int}
    from::String
end


""" x - location - y """
struct BetweenInstruction <: AbstractInstruction
    location::String
    x::String
    y::String
end

""" location - x - y """
struct LeftInstruction <: AbstractInstruction
    location::String
    x::String
    y::String
end

""" x - y - location """
struct RightInstruction <: AbstractInstruction
    location::String
    x::String
    y::String
end

function getlocation(instruction::AbstractInstruction, requirements=Vector{AtInstruction}())::Tuple{Int, Int}
    if instruction isa AtInstruction
        return instruction.position
    elseif instruction isa FromInstruction

        x = requirements[1].position
        return x .+ instruction.displacement

    elseif instruction isa BetweenInstruction
        x = requirements[1].position
        y = requirements[2].position

        dist = y .- x
        return x .+ (dist .÷ 2)
    elseif instruction isa LeftInstruction
        x = requirements[1].position
        y = requirements[2].position

        dist = y .- x
        return x .- dist
    elseif instruction isa RightInstruction
        x = requirements[1].position
        y = requirements[2].position

        dist = y .- x
        return y .+ dist
    end
end

function requires(instruction::AbstractInstruction)::Vector{String}
    if instruction isa AtInstruction
        return []

    elseif instruction isa FromInstruction
        return [instruction.from]

    elseif instruction isa BetweenInstruction || instruction isa LeftInstruction || instruction isa RightInstruction
        return [instruction.x, instruction.y]
    end 
end

function parseinstructions(raw)
    instructions = split.(raw, " is ")
    res = []
    for (loc, rest) in instructions
        if rest[1:2] == "at"
            push!(res, AtInstruction(loc, Tuple(parse.(Int, split(rest[3:end], ",")))))
        elseif contains(rest, "from")
            p, from = split(rest, " from ")
            push!(res, FromInstruction(loc, Tuple(parse.(Int, split(p, ","))), from))
        else
            x = split(rest, " ")
            push!(res, BetweenInstruction(loc, x[end-2], x[end]))
        end
    end
    return res
end

function part1()
    raw = parseinstructions(getinput())

    containingidx = Dict{String, Vector{AbstractInstruction}}()
    for i in raw
        addorpush!(containingidx, i.location, i)
        # if i isa FromInstruction
        #     addorpush!(containingidx, i.from, FromInstruction(i.from, .-i.displacement, i.location))
        # elseif i isa BetweenInstruction
        #     addorpush!(containingidx, i.x, LeftInstruction(i.x, i.location, i.y))
        #     addorpush!(containingidx, i.x, RightInstruction(i.y, i.x, i.location))
        # end
    end

    x,y = getatinstruction(containingidx, "SHOVEL").position


    return "$x,$y"
end

function part2()
    raw = parseinstructions(getinput())

    allvars = Set()
    for r in raw
        push!(allvars, r.location)
        if r isa FromInstruction
            push!(allvars, r.from)
        elseif r isa BetweenInstruction
            push!(allvars, r.x)
            push!(allvars, r.y)
        end
    end
    
    varidx = Dict(x[2] => x[1] for x in enumerate(allvars))
    
    model = Model(SCIP.Optimizer)
    @variable(model, variablesx[1:length(allvars)])
    @variable(model, variablesy[1:length(allvars)])


    for inst in raw
        if inst isa AtInstruction
            @constraint(model, variablesx[varidx[inst.location]] == inst.position[1])
            @constraint(model, variablesy[varidx[inst.location]] == inst.position[2])
        elseif inst isa FromInstruction
            @constraint(model, variablesx[varidx[inst.location]] == variablesx[varidx[inst.from]] + inst.displacement[1])
            @constraint(model, variablesy[varidx[inst.location]] == variablesy[varidx[inst.from]] + inst.displacement[2])
        elseif inst isa BetweenInstruction
            @constraint(model, variablesx[varidx[inst.location]] == (variablesx[varidx[inst.x]] + variablesx[varidx[inst.y]]) / 2)
            @constraint(model, variablesy[varidx[inst.location]] == (variablesy[varidx[inst.x]] + variablesy[varidx[inst.y]]) / 2)
        end
    end

    optimize!(model)

    display(model)
    
    return "$(Int(value(variablesx[varidx["X"]]))),$(Int(value(variablesy[varidx["X"]])))"
end

function part2_2()
    raw = parseinstructions(getinput())

    data = []

    for i in raw
        push!(data, i)
        if i isa BetweenInstruction
            for j in raw
                if j isa BetweenInstruction && i.x == j.x && i.y == j.y
                    push!(data, FromInstruction(i.location, (0,0), j.location))
                end
            end
        end
    end

    containingidx = Dict{String, Vector{AbstractInstruction}}()
    for i in data
        addorpush!(containingidx, i.location, i)
        if i isa FromInstruction
            addorpush!(containingidx, i.from, FromInstruction(i.from, .-i.displacement, i.location))
        elseif i isa BetweenInstruction
            addorpush!(containingidx, i.x, LeftInstruction(i.x, i.location, i.y))
            addorpush!(containingidx, i.x, RightInstruction(i.y, i.x, i.location))
        end
    end

    display(containingidx)

    solved = Dict(map(y -> y.location => y, filter(x -> x isa AtInstruction, raw)))

    for i in keys(solved)
        delete!(containingidx, i)
    end

    addedsomething = false
    while !("X" in keys(solved))
        for instructions in collect(values(containingidx))
            for inst in instructions
                requirements = requires(inst)
                # println("Checking $inst")

                if all(x -> x in keys(solved), requirements)
                    reqinst = [solved[x] for x in requirements]
                    sol = getlocation(inst, reqinst)

                    solved[inst.location] = AtInstruction(inst.location, sol)
                    addedsomething = true
                    delete!(containingidx, inst.location)
                    break
                end
            end
        end
        if !addedsomething
            break
        end
        addedsomething = false
    end

    println("Solved: $(keys(solved))")
    println("Still missing: $(keys(containingidx))")
end

function part2_old()
    raw = parseinstructions(getinput())

    containingidx = Dict{String, Vector{AbstractInstruction}}()
    for i in raw
        addorpush!(containingidx, i.location, i)
        if i isa FromInstruction
            addorpush!(containingidx, i.from, FromInstruction(i.from, .-i.displacement, i.location))
        elseif i isa BetweenInstruction
            addorpush!(containingidx, i.x, LeftInstruction(i.x, i.location, i.y))
            addorpush!(containingidx, i.x, RightInstruction(i.y, i.x, i.location))
        end
    end

    x,y = getatinstruction(containingidx, "X").position


    return "$x,$y"
end


function main()


    p1 = @time part1()
    p2 = @time part2()
    
    println("Part 1: $p1")
    println("Part 2: $p2")


end


main()