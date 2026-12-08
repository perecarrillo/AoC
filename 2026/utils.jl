"""
    splitby(condition, array) -> arrays

Splits the passed array into subarrays starting from each element that meets the condition.

**Note**: It is a bit slow

# Examples
```jldoctest
julia> splitby(x->x>3, [1, 3, 4, 3, 5, 1], keep=true)
3-element Vector{Vector}:
 [1, 3]
 [4, 3]
 [5, 1]

julia> splitby(==(""), ["first", "second", "", "forth", "fifth"])
2-element Vector{Vector}:
 ["first", "second"]
 ["forth", "fifth"]
```
"""
function splitby(condition::Function, array::Vector; keep=false)::Vector{Vector}
    indices = [[1]; findall(condition, array)]

    ret = [[array[(indices[i]+((keep || i == 1) ? 0 : 1)):indices[i+1]-1] for i in 1:(length(indices)-1)]; [array[indices[end]+(keep ? 0 : 1):end]]]

    if isempty(ret[end])
        pop!(ret)
    end
    return ret
end

"""
    isin(map::Vector, indices...) -> Bool

Returns true if the indices are inside the map.

# Examples
```jldoctest
julia> isin(zeros(2, 2, 2, 2), 1, 1, 1, 1)
true

julia> isin(zeros(2, 2, 2, 2), [1, 1, 1, 1])
true

julia> isin(zeros(2, 2), 1)
true

julia> isin(zeros(2, 2), 0, 1)
false

julia> isin(zeros(2, 2), 3, 1)
false
```
"""
isin(map::Union{Vector,String}, indices...) = indices[1] > 0 && indices[1] <= length(map) && isin(map[indices[1]], indices[2:end]...)
isin(map::Union{Vector,String}, idx::Int) = idx > 0 && idx <= length(map)
isin(map::Array, indices...) = all([indices[i] > 0 && indices[i] <= maxsize for (i, maxsize) in enumerate(size(map))])
isin(map::Union{Vector,String,Array}, idx::Union{Vector{Int},Tuple}) = isin(map, idx...)

"""
    findindices2d(map::Vector{Vector}, item)

Returns the indices of the positions equal to item.

# Examples

```jldoctest
julia> findidx2d([[1,1,0,1], [1,1,1,1]], 0)
1-element Vector{Any}:
 (1, 3)

julia> findidx2d([[1,1,0,1], [1,1,1,0]], 0)
2-element Vector{Any}:
 (1, 3)
 (2, 4)

julia> findidx2d([[1,1,1,1], [1,1,1,1]], 0)
Any[]
```
"""
function findindices2d(map, item)
    positions = []

    for (x, line) in enumerate(map)
        if item in line
            i = x
            js = findall(==(item), line)

            for j in js
                push!(positions, (i, j))
            end
        end
    end

    return positions
end

"""
    swapnpop!(a::AbstractArray, n::Int)

Removes the element at the nth position and moves the last one there.

Similar to `deleteat!` but faster (but changes ordering)

# Examples

```jldoctest
julia> a = [1,2,3,4,5]; swapnpop!(a, 2); a
4-element Vector{Int64}:
 1
 5
 3
 4

```
"""
function swapnpop!(a::AbstractArray, n::Int)
    # Found in https://discourse.julialang.org/t/linked-list/6633/9
    n > length(a) && throw(BoundsError())
    a[n] = a[end]
    pop!(a)
 end


"""
    addorpush!(dict::Dict{Any, Vector}, key::Any, value::Any)

In a dictionary of vectors, pushes value to dict[key] if it existed, otherwise creates a new entry dict[key] = [value]
"""
function addorpush!(dict, key, value)
    if key in keys(dict)
        push!(dict[key], value)
    else
        dict[key] = [value]
    end
end