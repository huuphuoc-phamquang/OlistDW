let
    Query2 = AnalysisServices.Database("DESKTOP-AJ19VOT\SSAS_ENT", "EcommerceDW_2026_ssas", [Query="SELECT { [Measures].[Net Sales USD], [Measures].[Fact Sales Count] } ON COLUMNS,#(lf)       DRILLDOWNLEVELTOP(#(lf)           { [Dim Geography].[Geography].[Customer Continent].&[Europe],#(lf)             [Dim Geography].[Geography].[Customer Continent].&[Asia] },#(lf)           3,#(lf)           ,#(lf)           [Measures].[Net Sales USD]#(lf)       ) ON ROWS#(lf)FROM [Ecommerce DW 2026]", Implementation="2.0"]),
    #"Renamed Columns" = Table.RenameColumns(Query2,{{"[Dim Geography].[Geography].[Customer Continent].[MEMBER_CAPTION]", "Continent"}, {"[Dim Geography].[Geography].[Customer Country].[MEMBER_CAPTION]", "Country"}, {"[Measures].[Net Sales USD]", "Net Sales USD"}, {"[Measures].[Fact Sales Count]", "Fact Sales Count"}}),
    #"Replaced Value" = Table.ReplaceValue(#"Renamed Columns",null,"Khac",Replacer.ReplaceValue,{"Country"}),
    #"Changed Type" = Table.TransformColumnTypes(#"Replaced Value",{{"Net Sales USD", type number}, {"Fact Sales Count", Int64.Type}}),
    #"Replaced Value1" = Table.ReplaceValue(#"Changed Type","Khac","(Tong chau luc)",Replacer.ReplaceText,{"Country"}),
    #"Replaced Value2" = Table.ReplaceValue(#"Replaced Value1","(Tong chau luc)","Các quốc gia khác",Replacer.ReplaceText,{"Country"}),
    Prev = #"Replaced Value",
    IsOther = (c) => c = null or c = "Khac" or c = "Các quốc gia khác",
    Top3 = Table.Group(Table.SelectRows(Prev, each not IsOther([Country])), {"Continent"},
        {{"S", each List.Sum([Net Sales USD]), type number}, {"C", each List.Sum([Fact Sales Count]), Int64.Type}}),
    Joined = Table.ExpandTableColumn(Table.NestedJoin(Prev, {"Continent"}, Top3, {"Continent"}, "T", JoinKind.LeftOuter), "T", {"S", "C"}),
    NS = Table.AddColumn(Joined, "NS2", each if IsOther([Country]) then [Net Sales USD] - [S] else [Net Sales USD], type number),
    Cnt = Table.AddColumn(NS, "C2", each if IsOther([Country]) then [Fact Sales Count] - [C] else [Fact Sales Count], Int64.Type),
    Lbl = Table.AddColumn(Cnt, "Country2", each if IsOther([Country]) then "Các quốc gia khác" else [Country], type text),
    Kept = Table.SelectColumns(Lbl, {"Continent", "Country2", "NS2", "C2"}),
    Result = Table.RenameColumns(Kept, {{"Country2", "Country"}, {"NS2", "Net Sales USD"}, {"C2", "Fact Sales Count"}})
in
    Result
