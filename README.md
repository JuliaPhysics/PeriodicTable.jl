[![Build Status](https://github.com/JuliaPhysics/PeriodicTable.jl/workflows/CI/badge.svg)](https://github.com/JuliaPhysics/PeriodicTable.jl/actions)
[![codecov.io](http://codecov.io/github/JuliaPhysics/PeriodicTable.jl/coverage.svg?branch=master)](http://codecov.io/github/JuliaPhysics/PeriodicTable.jl?branch=master)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)
[![GitHub version](https://badge.fury.io/gh/JuliaPhysics%2FPeriodicTable.jl.svg)](https://github.com/JuliaPhysics/PeriodicTable.jl)
[![GitHub contributors](https://img.shields.io/github/contributors/rahulkp220/PeriodicTable.jl.svg)](https://github.com/rahulkp220/PeriodicTable.jl/graphs/contributors)

[![ForTheBadge built-with-science](http://ForTheBadge.com/images/badges/built-with-science.svg)](https://github.com/rahulkp220/)


# PeriodicTable.jl
A very simple package for accessing elements in the Periodic Table! :fire:

### Installation
Since PeriodicTable is registered in Julia's [General Registry](https://github.com/JuliaRegistries/General), you can readily install it with
```julia
] add PeriodicTable
```


### Usage
PeriodicTable.jl provides a Julia interface to a small database of element
properties for all of the elements in the periodic table. In particular `PeriodicTable` exports a global variable called `elements`, which is a collection of
`Element` data structures.

```julia
julia> using PeriodicTable

julia> elements
Elements(…119 elements…):
H                                                  He
Li Be                               B  C  N  O  F  Ne
Na Mg                               Al Si P  S  Cl Ar
K  Ca Sc Ti V  Cr Mn Fe Co Ni Cu Zn Ga Ge As Se Br Kr
Rb Sr Y  Zr Nb Mo Tc Ru Rh Pd Ag Cd In Sn Sb Te I  Xe
Cs Ba    Hf Ta W  Re Os Ir Pt Au Hg Tl Pb Bi Po At Rn
Fr Ra    Rf Db Sg Bh Hs Mt Ds Rg Cn Nh Fl Mc Lv Ts Og
Uue                                                   
      La Ce Pr Nd Pm Sm Eu Gd Tb Dy Ho Er Tm Yb Lu    
      Ac Th Pa U  Np Pu Am Cm Bk Cf Es Fm Md No Lr
```

You can look up elements by name (case-insensitive)
via `elements["oxygen"]`, by symbol via `elements[:O]`, or by number via
`elements[8]`, for example.

Each element has fields `name`, `appearance`, `atomic_mass`, `boil`, `category`, `color`, `density`, `discovered_by`, `melt`, `molar_heat`, `named_by`, `number`, `period`, `phase`, `source`, `spectral_img`, `summary`, `symbol`, `xpos`, `ypos`, `shells`.

All physical quantities are [unitful](https://github.com/ajkeller34/Unitful.jl).

The data is pretty-printed when you look up an element in the Julia REPL.
For example:
```julia
julia> elements["oxygen"]
Oxygen (O), number 8:
        category: diatomic nonmetal
     atomic mass: 15.999 u
         density: 1.429 g/cm³
   melting point: 54.36 K
   boiling point: 90.188 K
           phase: Gas
          shells: [2, 6]
e⁻-configuration: 1s² 2s² 2p⁴
         summary: Oxygen is a chemical element with symbol O and atomic number 8. It is a member of the chalcogen group on the periodic table and is a highly reactive nonmetal and oxidizing agent that readily forms compounds (notably oxides) with most elements. By mass, oxygen is the third-most abundant element in the universe, after hydrogen and helium.
   discovered by: Carl Wilhelm Scheele
        named by: Antoine Lavoisier
          source: https://en.wikipedia.org/wiki/Oxygen
  spectral image: https://en.wikipedia.org/wiki/File:Oxygen_spectre.jpg
 
```
Alternatively, you may want to get a list of elements,
```julia
julia> elements[1:4]
4-element Array{PeriodicTable.Element,1}:
 Element(Hydrogen) 
 Element(Helium)   
 Element(Lithium)  
 Element(Beryllium)
 ```
 
 A nice interactive visualization of the periodic table, based on PeriodicTable.jl, can be found [here](https://github.com/lancebeet/julia-scripts#periodictabletoyjl).

### Periodic table chart for publications
`periodictable_svg` writes the whole table as a standalone SVG, colored by category, with group and period numbers and a legend:
```julia
julia> periodictable_svg("periodic_table.svg")

julia> periodictable_svg("periodic_table.svg"; font_family="CMU Serif")
```
SVG scales without loss and converts to PDF or EPS (for example with Inkscape or `rsvg-convert`) for LaTeX and other publishing tools.

![Periodic table chart](docs/periodic_table.svg)

### Atomic radii
`covalent_radius` and `vdw_radius` return radii in picometres, as Unitful quantities:
```julia
julia> covalent_radius(elements[:C])
75.0 pm

julia> vdw_radius(elements[:C])
177.0 pm
```
Covalent radii are the single-bond values of [Pyykkö & Atsumi, Chem. Eur. J. 15, 186 (2009)](https://doi.org/10.1002/chem.200800987) for elements 1 to 118. Van der Waals radii are from Table 1 of [Alvarez, Dalton Trans. 42, 8617 (2013)](https://doi.org/10.1039/C3DT50599E). Elements without a published value return `NaN` pm. For more radius definitions, see [Mendeleev.jl](https://github.com/Eben60/Mendeleev.jl).

### Inside an atom
`atom_diagram` shows protons and neutrons, electrons per shell colored by orbital type (s, p, d, f), and the orbital box diagram. In the REPL it prints a compact text view:
```julia
julia> atom_diagram(elements[:O])
Oxygen (O), Z = 8
  nucleus    8 p⁺  8 n⁰
  shell 1 K   2  ●●
  shell 2 L   6  ●●●●●●
  orbitals
    1s  [↑↓]
    2s  [↑↓]
    2p  [↑↓][↑ ][↑ ]
```
In Jupyter, Pluto and VS Code it renders as an animated Bohr-model picture. From the REPL, `open_in_browser` opens that picture in your web browser; it works for `elements` and single elements too:
```julia
julia> open_in_browser(atom_diagram(elements[:U]))
```
The Bohr model is a teaching picture, not how electrons really move, and the neutron count approximates the most common isotope.

### Explore in 3D
`explore` opens the whole periodic table in your web browser, next to a rotating 3D model of the selected atom and its facts and orbital diagram. Click any element to switch to it, search by name, symbol or number, and step through elements with the ← → keys. Drag to turn the atom and scroll to zoom.
```julia
julia> explore()               # starts on oxygen

julia> explore(elements[:Fe])  # starts on iron
```
![Periodic table explorer](docs/explorer.png)

The page is one HTML file with all element data inside it, so it needs no Julia server and can be saved or shared. The 3D view uses [three.js](https://threejs.org), which the browser loads from the jsDelivr CDN, so it needs an internet connection.

### Use as a table
`elements` is a [Tables.jl](https://github.com/JuliaData/Tables.jl) table, so it works with DataFrames, CSV and any other Tables.jl-aware package:
```julia
julia> using PeriodicTable, DataFrames

julia> df = DataFrame(elements);

julia> filter(:phase => ==("Liquid"), df).name
2-element Vector{String}:
 "Bromine"
 "Mercury"
```
```julia
julia> using CSV

julia> CSV.write("elements.csv", elements)
```

### Data by
The data used for this package has been pulled up in parts from [here](https://github.com/Bowserinator/Periodic-Table-JSON). Atomic weights are from the [IUPAC 2021 tabulation](https://iupac.qmul.ac.uk/AtWt/)

### Related packages
[Mendeleev](https://github.com/Eben60/Mendeleev.jl) is [API compatible](https://eben60.github.io/Mendeleev.jl/#Compatibility-Issues) with the `PeriodicTable` and contains much broader range of data on chemical elements. [IsotopeTable](https://github.com/Gregstrq/IsotopeTable.jl), also inspired by `PeriodicTable`, provides data on various isotopes.

### Contributors ✨
<!-- markdownlint-disable -->
<a href="https://github.com/JuliaPhysics/PeriodicTable.jl/graphs/contributors">
  <img src="https://contrib.rocks/image?repo=JuliaPhysics/PeriodicTable.jl" />
</a>
