"""
    AtomDiagram

The structure of one atom, as returned by [`atom_diagram`](@ref).
"""
struct AtomDiagram
    element::Element
    subshells::Vector{Tuple{Int,Char,Int}}
end

const _superscripts = Dict(zip("⁰¹²³⁴⁵⁶⁷⁸⁹", 0:9))
const _orbital_boxes = Dict('s' => 1, 'p' => 3, 'd' => 5, 'f' => 7)
const _orbital_term_colors = Dict('s' => :yellow, 'p' => :blue, 'd' => :green, 'f' => :magenta)
const _orbital_hex_colors = Dict('s' => "#e8a200", 'p' => "#1c7ed6", 'd' => "#2f9e44", 'f' => "#ae3ec9")
const _shell_letters = "KLMNOPQ"

function _subshells(el_config::AbstractString)
    out = Tuple{Int,Char,Int}[]
    for term in split(el_config)
        m = match(r"^(\d)([spdf])(\S+)$", term)
        m === nothing && continue
        count = foldl((a, c) -> 10a + _superscripts[c], m.captures[3]; init=0)
        push!(out, (parse(Int, m.captures[1]), m.captures[2][1], count))
    end
    return out
end

"""
    atom_diagram(el::Element)

Show the structure of an atom: protons and neutrons in the nucleus, electrons in each
shell colored by orbital type (s, p, d, f), and the orbital box diagram.

In the REPL it prints a compact text view. In Jupyter, Pluto or VS Code it renders as
an animated Bohr-model picture. Use [`open_in_browser`](@ref) to see the picture from the REPL.

The Bohr model is a teaching picture, not how electrons really move. The neutron count
is the rounded standard atomic mass minus the atomic number, which approximates the most
common isotope.

```julia
julia> atom_diagram(elements[:O])
```
"""
atom_diagram(el::Element) = AtomDiagram(el, _subshells(el.el_config))

_neutrons(el::Element) = max(round(Int, el.atomic_mass.val) - el.number, 0)

function _orbital_cells(l::Char, count::Int)
    boxes = _orbital_boxes[l]
    cells = fill("  ", boxes)
    for i in 1:count
        cells[(i - 1) % boxes + 1] = i <= boxes ? "↑ " : "↑↓"
    end
    return cells
end

function Base.show(io::IO, a::AtomDiagram)
    print(io, "AtomDiagram(", a.element.name, ')')
end

function Base.show(io::IO, ::MIME"text/plain", a::AtomDiagram)
    el = a.element
    println(io, el.name, " (", el.symbol, "), Z = ", el.number)
    println(io, "  nucleus    ", el.number, " p⁺  ", _neutrons(el), " n⁰")
    for (k, total) in enumerate(el.shells)
        print(io, "  shell ", k, " ", _shell_letters[k], lpad(total, 4), "  ")
        for (n, l, count) in a.subshells
            n == k && printstyled(io, "●"^count; color=_orbital_term_colors[l])
        end
        println(io)
    end
    println(io, "  orbitals")
    for (n, l, count) in a.subshells
        printstyled(io, "    ", rpad(string(n, l), 4); color=_orbital_term_colors[l])
        println(io, join("[" .* _orbital_cells(l, count) .* "]"))
    end
    print(io, "  ")
    for l in "spdf"
        printstyled(io, "● "; color=_orbital_term_colors[l])
        print(io, l, "  ")
    end
end

function Base.show(io::IO, ::MIME"image/svg+xml", a::AtomDiagram)
    el = a.element
    nshell = length(el.shells)
    p, n = el.number, _neutrons(el)
    total = p + n
    nucleus = 8 + 10 * sqrt(total / 300)
    ring(k) = nucleus + 12 + 20 * (k - 1)
    c = ceil(Int, ring(nshell) + 10)
    size = 2c
    step = nucleus / sqrt(total)
    dot = round(clamp(step * 0.62, 1.0, 2.6); digits=2)
    print(io, """<svg xmlns="http://www.w3.org/2000/svg" width="$size" height="$size" viewBox="0 0 $size $size">""")
    for i in 1:total
        r = step * sqrt(i - 0.5)
        t = 2.39996 * i
        fill = fld(i * p, total) > fld((i - 1) * p, total) ? "#e03131" : "#868e96"
        print(io, """<circle cx="$(round(c + r * cos(t); digits=2))" cy="$(round(c + r * sin(t); digits=2))" r="$dot" fill="$fill"/>""")
    end
    for k in 1:nshell
        r = round(ring(k); digits=2)
        ls = [l for (sn, l, count) in a.subshells if sn == k for _ in 1:count]
        print(io, """<circle cx="$c" cy="$c" r="$r" fill="none" stroke="#ced4da"/>""")
        print(io, """<g><animateTransform attributeName="transform" type="rotate" from="0 $c $c" to="360 $c $c" dur="$(6 + 4k)s" repeatCount="indefinite"/>""")
        for (i, l) in enumerate(ls)
            t = 2π * (i - 1) / length(ls) - π / 2
            print(io, """<circle cx="$(round(c + r * cos(t); digits=2))" cy="$(round(c + r * sin(t); digits=2))" r="3.2" fill="$(_orbital_hex_colors[l])" stroke="#ffffff" stroke-width="0.8"><title>shell $k, $l electron</title></circle>""")
        end
        print(io, "</g>")
    end
    print(io, "</svg>")
end

function Base.show(io::IO, ::MIME"text/html", a::AtomDiagram)
    el = a.element
    print(io, """<div style="font-family:Helvetica,Arial,sans-serif;max-width:380px">""")
    print(io, """<div style="font-size:18px;font-weight:bold">$(el.name) <span style="color:#868e96;font-weight:normal">$(el.symbol) · Z = $(el.number)</span></div>""")
    show(io, MIME"image/svg+xml"(), a)
    print(io, """<div style="font-size:13px;line-height:1.6"><b style="color:#e03131">$(el.number) protons</b> · <b style="color:#868e96">$(_neutrons(el)) neutrons</b> · <b>$(el.number) electrons</b><br>shells $(join(el.shells, " · ")) · $(el.el_config)</div>""")
    print(io, """<table style="font-size:13px;border-collapse:collapse;margin-top:6px">""")
    for (n, l, count) in a.subshells
        print(io, """<tr><th style="text-align:right;padding-right:8px;color:$(_orbital_hex_colors[l])">$n$l</th><td>""")
        for cell in _orbital_cells(l, count)
            print(io, """<span style="display:inline-block;width:24px;border:1px solid #adb5bd;border-radius:3px;text-align:center;margin-right:2px">$(strip(cell))&nbsp;</span>""")
        end
        print(io, "</td></tr>")
    end
    print(io, "</table><div style=\"font-size:12px;margin-top:6px\">")
    for l in "spdf"
        print(io, """<span style="margin-right:12px"><b style="color:$(_orbital_hex_colors[l])">●</b> $l</span>""")
    end
    print(io, """<span style="margin-right:12px"><b style="color:#e03131">●</b> proton</span><span><b style="color:#868e96">●</b> neutron</span></div></div>""")
end

"""
    open_in_browser(x; path=tempname() * ".html", launch=true)

Write the HTML view of `x` to `path` and open it in the default web browser. Works for
anything with a `text/html` view, such as `atom_diagram(elements[:U])`, an `Element`, or
`elements` itself. Returns `path`. Pass `launch=false` to only write the file.
"""
function open_in_browser(x; path::AbstractString=tempname() * ".html", launch::Bool=true)
    open(path, "w") do io
        print(io, """<!DOCTYPE html><html><head><meta charset="utf-8"><title>PeriodicTable.jl</title></head><body style="margin:24px">""")
        show(io, MIME"text/html"(), x)
        print(io, "</body></html>")
    end
    launch && _launch(path)
    return path
end

function _launch(path::AbstractString)
    cmd = Sys.isapple() ? `open $path` : Sys.iswindows() ? `cmd /c start "" $path` : `xdg-open $path`
    run(cmd; wait=false)
end
