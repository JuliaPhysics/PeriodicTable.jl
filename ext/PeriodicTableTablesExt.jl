module PeriodicTableTablesExt

using PeriodicTable: Element, Elements
import Tables

Tables.istable(::Type{Elements}) = true
Tables.rowaccess(::Type{Elements}) = true
Tables.rows(e::Elements) = e.data
Tables.schema(::Elements) = Tables.Schema(fieldnames(Element), fieldtypes(Element))

end
