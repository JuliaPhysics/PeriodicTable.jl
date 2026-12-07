const _explore_html = joinpath(@__DIR__, "explore.html")
include_dependency(_explore_html)
const _explore_page = read(_explore_html, String)

_jsstr(s) = "\"" * replace(string(s), "\\" => "\\\\", "\"" => "\\\"", "\n" => " ", "\r" => " ", "\t" => " ", "<" => "\\u003c") * "\""
_jsnum(x::Real) = isfinite(x) ? string(x) : "null"

function _explore_json(el::Element)
    subshells = _subshells(el.el_config)
    shells = [join(string(l)^count for (n, l, count) in subshells if n == k) for k in eachindex(el.shells)]
    bg, fg = _clrs[el.category]
    fields = (
        "z" => string(el.number), "sym" => _jsstr(el.symbol), "name" => _jsstr(el.name),
        "x" => string(el.xpos), "y" => string(el.ypos),
        "cat" => _jsstr(el.category), "bg" => _jsstr(bg), "fg" => _jsstr(fg),
        "mass" => _jsnum(el.atomic_mass.val), "n" => string(_neutrons(el)),
        "phase" => _jsstr(el.phase), "melt" => _jsnum(el.melt.val), "boil" => _jsnum(el.boil.val),
        "density" => _jsnum(el.density.val), "config" => _jsstr(el.el_config),
        "disc" => _jsstr(el.discovered_by), "summary" => _jsstr(el.summary), "src" => _jsstr(el.source),
        "shells" => "[" * join(_jsstr.(shells), ",") * "]",
    )
    return "{" * join(("\"$k\":$v" for (k, v) in fields), ",") * "}"
end

"""
    explore(el::Element=elements[:O]; path=tempname() * ".html", launch=true)

Open the periodic table explorer in the default web browser: the whole periodic table,
a rotating 3D Bohr model of the selected element, and its facts and orbital diagram.
Click any element to switch to it, or use the search box and the ← → keys. The page
starts on `el`.

The page is a single HTML file with the element data inside it. The 3D view uses
three.js, which the browser loads from the jsDelivr CDN, so it needs an internet
connection. Returns `path`. Pass `launch=false` to only write the file.

```julia
julia> explore(elements[:Fe])
```
"""
function explore(el::Element=elements[:O]; path::AbstractString=tempname() * ".html", launch::Bool=true)
    data = "[" * join((_explore_json(e) for e in elements), ",") * "]"
    write(path, replace(_explore_page, "__DATA__" => data, "__START__" => lowercase(el.symbol)))
    launch && _launch(path)
    return path
end
