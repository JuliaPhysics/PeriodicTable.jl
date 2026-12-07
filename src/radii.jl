const _covalent_radii_pm = [
    32.0, 46.0, 133.0, 102.0, 85.0, 75.0, 71.0, 63.0, 64.0, 67.0,
    155.0, 139.0, 126.0, 116.0, 111.0, 103.0, 99.0, 96.0, 196.0, 171.0,
    148.0, 136.0, 134.0, 122.0, 119.0, 116.0, 111.0, 110.0, 112.0, 118.0,
    124.0, 121.0, 121.0, 116.0, 114.0, 117.0, 210.0, 185.0, 163.0, 154.0,
    147.0, 138.0, 128.0, 125.0, 125.0, 120.0, 128.0, 136.0, 142.0, 140.0,
    140.0, 136.0, 133.0, 131.0, 232.0, 196.0, 180.0, 163.0, 176.0, 174.0,
    173.0, 172.0, 168.0, 169.0, 168.0, 167.0, 166.0, 165.0, 164.0, 170.0,
    162.0, 152.0, 146.0, 137.0, 131.0, 129.0, 122.0, 123.0, 124.0, 133.0,
    144.0, 144.0, 151.0, 145.0, 147.0, 142.0, 223.0, 201.0, 186.0, 175.0,
    169.0, 170.0, 171.0, 172.0, 166.0, 166.0, 168.0, 168.0, 165.0, 167.0,
    173.0, 176.0, 161.0, 157.0, 149.0, 143.0, 141.0, 134.0, 129.0, 128.0,
    121.0, 122.0, 136.0, 143.0, 162.0, 175.0, 165.0, 157.0,
]

const _vdw_radii_pm = [
    120.0, 143.0, 212.0, 198.0, 191.0, 177.0, 166.0, 150.0, 146.0, 158.0,
    250.0, 251.0, 225.0, 219.0, 190.0, 189.0, 182.0, 183.0, 273.0, 262.0,
    258.0, 246.0, 242.0, 245.0, 245.0, 244.0, 240.0, 240.0, 238.0, 239.0,
    232.0, 229.0, 188.0, 182.0, 186.0, 225.0, 321.0, 284.0, 275.0, 252.0,
    256.0, 245.0, 244.0, 246.0, 244.0, 215.0, 253.0, 249.0, 243.0, 242.0,
    247.0, 199.0, 204.0, 206.0, 348.0, 303.0, 298.0, 288.0, 292.0, 295.0,
    NaN, 290.0, 287.0, 283.0, 279.0, 287.0, 281.0, 283.0, 279.0, 280.0,
    274.0, 263.0, 253.0, 257.0, 249.0, 248.0, 241.0, 229.0, 232.0, 245.0,
    247.0, 260.0, 254.0, NaN, NaN, NaN, NaN, NaN, 280.0, 293.0,
    288.0, 271.0, 282.0, 281.0, 283.0, 305.0, 340.0, 305.0, 270.0, NaN,
    NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
    NaN, NaN, NaN, NaN, NaN, NaN, NaN, NaN,
]

_radius(table, el::Element) = (checkbounds(Bool, table, el.number) ? table[el.number] : NaN) * pm

"""
    covalent_radius(el::Element)

Single-bond covalent radius of `el`, in picometres, from P. Pyykkö and M. Atsumi,
"Molecular Single-Bond Covalent Radii for Elements 1–118", Chem. Eur. J. 15, 186–197 (2009).
Returns `NaN` pm for elements without a published value.

```jldoctest
julia> covalent_radius(elements[:C])
75.0 pm
```
"""
covalent_radius(el::Element) = _radius(_covalent_radii_pm, el)

"""
    vdw_radius(el::Element)

Van der Waals radius of `el`, in picometres, from Table 1 of S. Alvarez,
"A cartography of the van der Waals territories", Dalton Trans. 42, 8617–8636 (2013).
Values the paper marks as estimates are included. Returns `NaN` pm for elements
without a published value, such as Pm, Po to Ra, and Fm onwards.

```jldoctest
julia> vdw_radius(elements[:C])
177.0 pm
```
"""
vdw_radius(el::Element) = _radius(_vdw_radii_pm, el)
