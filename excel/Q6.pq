let
    Source = AnalysisServices.Database("DESKTOP-AJ19VOT\SSAS_ENT", "EcommerceDW_2026_ssas", [Query="SELECT { [Measures].[Fact Sales Count], [Measures].[Net Sales USD], [Measures].[Late Rate] } ON COLUMNS,#(lf)       NON EMPTY#(lf)       { [Dim Geography].[Geography].[Customer Continent].&[Asia],#(lf)         [Dim Geography].[Geography].[Customer Continent].&[Europe] }#(lf)     * { [Dim Product].[Category].[Product Category].&[Electronics],#(lf)         [Dim Product].[Category].[Product Category].&[Mobile Phones] }#(lf)     * { [Dim Time].[Calendar].[Order Quarter].&[1]&[2026],#(lf)         [Dim Time].[Calendar].[Order Quarter].&[2]&[2026] } ON ROWS#(lf)FROM [Ecommerce DW 2026]", Implementation="2.0"]),
    Renamed = Table.RenameColumns(Source, List.Zip({Table.ColumnNames(Source), {"Continent", "Product Category", "Order Year", "Order Quarter", "Fact Sales Count", "Net Sales USD", "Late Rate"}})),
    Typed = Table.TransformColumnTypes(Renamed, {{"Fact Sales Count", Int64.Type}, {"Net Sales USD", type number}, {"Late Rate", type number}}),
    Quarter = Table.AddColumn(Typed, "Quarter", each "Q" & [Order Quarter], type text)
in
    Quarter
