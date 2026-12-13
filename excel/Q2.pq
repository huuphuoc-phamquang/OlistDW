let
    Query1 = AnalysisServices.Database("DESKTOP-AJ19VOT\SSAS_ENT", "EcommerceDW_2026_ssas", [Query="SELECT { [Measures].[Net Sales USD], [Measures].[Profit Margin], [Measures].[Fact Sales Count] } ON COLUMNS,#(lf)       TOPCOUNT(#(lf)           NONEMPTY([Dim Product].[Category].[Product Category].MEMBERS, [Measures].[Net Sales USD]),#(lf)           10,#(lf)           [Measures].[Net Sales USD]#(lf)       ) ON ROWS#(lf)FROM [Ecommerce DW 2026]", Implementation="2.0"]),
    #"Renamed Columns" = Table.RenameColumns(Query1,{{"[Dim Product].[Category].[Product Category].[MEMBER_CAPTION]", "Product Category"}, {"[Measures].[Net Sales USD]", "Net Sales USD"}, {"[Measures].[Profit Margin]", "Profit Margin"}, {"[Measures].[Fact Sales Count]", "Fact Sales Count"}}),
    #"Changed Type" = Table.TransformColumnTypes(#"Renamed Columns",{{"Net Sales USD", type number}, {"Profit Margin", type number}, {"Fact Sales Count", Int64.Type}})
in
    #"Changed Type"
