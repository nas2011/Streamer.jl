using HypertextLiteral

abstract type StreamerTable end

struct PolledTable <: StreamerTable
    data::Vector{<:NamedTuple}
    links::Union{Nothing,Vector{Pair{String,String}}}
    route::String
    pollFreq::String
    swap::String

    function PolledTable(data::Vector{<:NamedTuple}, route::String, pollFreq::String; links::Union{Nothing,Vector{Pair{String,String}}}=nothing)
        new(data, links, route, pollFreq,"innerHTML")
    end
end


"""
    renderTable(pt::PolledTable)

Renders a PolledTable with HTMX attributes for polling updates.
"""
function renderTable(pt::PolledTable)
    links = isnothing(pt.links) ? Pair{String, String}[] : pt.links
    @htl("""
    <div hx-get="$(pt.route)" hx-trigger="every $(pt.pollFreq) hx-swap=$(pt.swap)">
        $(renderTable(pt.data, links))
    </div>
    """)
end

"""
    renderTable(data::Vector{<:NamedTuple}, links::Vector{Pair{String, String}} = Pair{String, String}[])

Generates an HTML table from a vector of named tuples.
The keys of the named tuples are used as table headers.
"""
function renderTable(data::Vector{<:NamedTuple}, links::Vector{Pair{String, String}} = Pair{String, String}[])
    if isempty(data)
        return @htl("<table></table>")
    end

    # Map display column symbols to link column symbols
    linkMapping = Dict(Symbol(p.first) => Symbol(p.second) for p in links)
    linkKeys = Set(values(linkMapping))

    # Collect all unique keys across all named tuples
    allKeys = unique(Iterators.flatten(keys(row) for row in data))

    # Filter out columns that are used as link sources
    visibleHeaders = filter(h -> h ∉ linkKeys, allKeys)

    @htl("""
    <table>
        <thead>
            <tr>
                $((@htl("<th>$h</th>") for h in visibleHeaders))
            </tr>
        </thead>
        <tbody>
            $((@htl("""
                <tr>
                    $((begin
                        val = haskey(row, h) ? row[h] : ""
                        if haskey(linkMapping, h)
                            linkKey = linkMapping[h]
                            if haskey(row, linkKey)
                                url = row[linkKey]
                                @htl("<td><a href='$url'>$val</a></td>")
                            else
                                @htl("<td>$val</td>")
                            end
                        else
                            @htl("<td>$val</td>")
                        end
                    end for h in visibleHeaders))
                </tr>
            """) for row in data))
        </tbody>
    </table>
    """)
end

"""
    renderTree(paths::Vector{String})

Generates a nested tree structure from a list of paths.
Paths are split on '/' and rendered as a hierarchical list.
"""
function renderTree(paths::Vector{String})
    tree = Dict{String, Any}()
    for path in paths
        # Normalize and split the path into segments
        segments = filter(!isempty, split(path, '/'))
        current = tree
        for segment in segments
            if !haskey(current, segment)
                current[segment] = Dict{String, Any}()
            end
            current = current[segment]
        end
    end

    @htl("""
    <ul class="tree">
        $(_renderTreeNodes(tree))
    </ul>
    """)
end

"""
    _renderTreeNodes(nodes::Dict{String, Any})

Internal recursive helper to render tree nodes. Returns a vector of HTL results.
"""
function _renderTreeNodes(nodes::Dict{String, Any})
    sortedKeys = sort(collect(keys(nodes)))
    return [
        begin
            children = nodes[key]
            hasChildren = !isempty(children)
            # Start collapsed by omitting the 'open' class
            class = hasChildren ? "tree-item has-children" : "tree-item"
            @htl("""
            <li class="$class">
                <div class="tree-header">
                    <span class="toggle">▶</span>
                    <a href="#">$key</a>
                </div>
                $(if hasChildren
                    @htl("""
                    <ul class="tree-children">
                        $(_renderTreeNodes(children))
                    </ul>
                    """)
                end)
            </li>
            """)
        end for key in sortedKeys
    ]
end