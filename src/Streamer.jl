module Streamer

using HypertextLiteral
using HTTP

include("elements.jl")


export TEMPLATE_CACHE

export PolledTable, renderTable, renderTree

end # module Streamer
