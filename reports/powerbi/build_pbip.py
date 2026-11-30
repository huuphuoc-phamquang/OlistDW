"""Generate the Power BI project reports/powerbi/Olist_DW.pbip from ssas/mdx/powerbi/Q01..Q10.mdx.

Run from the repo root:  python reports/powerbi/build_pbip.py
Open Olist_DW.pbip in Power BI Desktop, set the ServerName / DatabaseName parameters if needed, then Refresh.
"""
import hashlib
import json
import re
import shutil
from pathlib import Path

ROOT = Path(__file__).resolve().parents[2]
MDX = ROOT / "ssas/mdx/powerbi"
OUT = ROOT / "reports/powerbi"
NAME = "Olist_DW"
SERVER, DATABASE = r"DESKTOP-AJ19VOT\SSAS_ENT", "SSAS"
SCHEMA = "https://developer.microsoft.com/json-schemas/fabric/"
RPT = SCHEMA + "item/report/definition/"

# column kinds: t = text, n = decimal, i = whole number, p = percentage
Q = [
    dict(t="Q01", page="Q1 Doanh thu theo nam (Roll-up, Table)", cols=[("Nam", "t"), ("Price", "n"), ("Freight", "n"), ("Items", "i")],
         visual=("table", ["Nam", "Price", "Freight", "Items"])),
    dict(t="Q02", page="Q2 Top 10 nganh hang (Roll-up, Chart)", cols=[("Nganh", "t"), ("Price", "n"), ("Items", "i")],
         visual=("column", "Nganh", ["Price"])),
    dict(t="Q03", page="Q3 Bang va thanh pho (Drill-down, Table)", cols=[("Bang", "t"), ("Thanh_pho", "t"), ("Price", "n"), ("Items", "i")],
         visual=("table", ["Bang", "Thanh_pho", "Price", "Items"])),
    dict(t="Q04", page="Q4 Doanh thu theo thang (Drill-down, Chart)", cols=[("Nam", "t"), ("Thang", "t"), ("Price", "n"), ("Items", "i")],
         keep="Thang", visual=("line", "Thang", ["Price"])),
    dict(t="Q05", page="Q5 Nganh beleza_saude top 5 bang (Slice, Table)", cols=[("Bang", "t"), ("Price", "n"), ("Freight", "n"), ("Items", "i")],
         visual=("table", ["Bang", "Price", "Freight", "Items"])),
    dict(t="Q06", page="Q6 Thanh toan x bang (Dice, Matrix)", cols=[("Bang", "t"), ("credit_card", "n"), ("boleto", "n")],
         unpivot=("Bang", "Hinh_thuc", "Gia_tri"), visual=("matrix", "Bang", "Hinh_thuc", "Gia_tri")),
    dict(t="Q07", page="Q7 Kenh x nam (Pivot, Matrix)",
         cols=[("Nam", "t")] + [(c, "i") for c in ["organic_search", "paid_search", "social", "unknown", "direct_traffic", "email", "referral", "other", "display", "other_publicities"]],
         unpivot=("Nam", "Kenh", "Lead"), visual=("matrix", "Nam", "Kenh", "Lead")),
    dict(t="Q08", page="Q8 Kenh marketing (Roll-up, Chart)", cols=[("Kenh", "t"), ("Lead_Count", "i"), ("Won_Leads", "i"), ("Ty_le_chuyen_doi", "p")],
         visual=("combo", "Kenh", ["Lead_Count", "Won_Leads"], ["Ty_le_chuyen_doi"])),
    dict(t="Q09", page="Q9 Time intelligence (Nang cao, Table)",
         cols=[("Nam", "t"), ("Thang", "t"), ("Price", "n"), ("MoM", "p"), ("YoY", "p"), ("TB_truot_3_thang", "n"), ("YTD", "n")],
         visual=("table", ["Nam", "Thang", "Price", "MoM", "YoY", "TB_truot_3_thang", "YTD"])),
    dict(t="Q10", page="Q10 Pareto ABC (Nang cao, Table)",
         cols=[("Bang", "t"), ("Price", "n"), ("Ty_trong", "p"), ("Luy_ke", "p"), ("Hang_ABC", "t"), ("Ty_le_phi_ship", "p"), ("Payment_Value", "n"), ("Chenh_lech", "n")],
         visual=("table", ["Bang", "Price", "Ty_trong", "Luy_ke", "Hang_ABC", "Ty_le_phi_ship", "Payment_Value", "Chenh_lech"])),
]

M_TYPE = {"t": "type text", "n": "type number", "i": "Int64.Type", "p": "type number"}
TMDL_TYPE = {"t": ("string", "none", None), "n": ("double", "sum", "#,##0.00"), "i": ("int64", "sum", "0"), "p": ("double", "none", "0.00%")}


def uid(key, n=32):
    return hashlib.sha1(key.encode()).hexdigest()[:n]


def guid(key):
    h = hashlib.sha1(key.encode()).hexdigest()
    return f"{h[:8]}-{h[8:12]}-{h[12:16]}-{h[16:20]}-{h[20:32]}"


def write(path, text):
    path.parent.mkdir(parents=True, exist_ok=True)
    path.write_text(text, encoding="utf-8", newline="\n")


def wjson(path, obj):
    write(path, json.dumps(obj, indent=2, ensure_ascii=False) + "\n")


def mdx_one_line(i):
    text = (MDX / f"Q{i:02d}.mdx").read_text(encoding="utf-8-sig")
    return " ".join(line.strip() for line in text.splitlines() if line.strip()).replace('"', '""')


def table_columns(q):
    if "unpivot" not in q:
        return q["cols"]
    keep, a, b = q["unpivot"]
    return [c for c in q["cols"] if c[0] == keep] + [(a, "t"), (b, "n" if q["t"] == "Q06" else "i")]


def m_query(i, q):
    names = ", ".join(f'"{c}"' for c, _ in q["cols"])
    types = ", ".join(f'{{"{c}", {M_TYPE[k]}}}' for c, k in q["cols"])
    steps = [
        f'Source = AnalysisServices.Database(ServerName, DatabaseName, [Query = "{mdx_one_line(i)}", Implementation = "2.0"])',
        f"Renamed = Table.RenameColumns(Source, List.Zip({{Table.ColumnNames(Source), {{{names}}}}}))",
        f"Typed = Table.TransformColumnTypes(Renamed, {{{types}}})",
    ]
    last = "Typed"
    if "keep" in q:  # drop the year-total rows so the chart only has months
        steps.append(f'Filtered = Table.SelectRows({last}, each [{q["keep"]}] <> null)')
        last = "Filtered"
    if "unpivot" in q:
        keep, a, b = q["unpivot"]
        steps.append(f'Unpivoted = Table.UnpivotOtherColumns({last}, {{"{keep}"}}, "{a}", "{b}")')
        value_type = M_TYPE["n"] if q["t"] == "Q06" else M_TYPE["i"]  # unpivot returns "any", so retype
        steps.append(f'Retyped = Table.TransformColumnTypes(Unpivoted, {{{{"{a}", type text}}, {{"{b}", {value_type}}}}})')
        last = "Retyped"
    body = ",\n".join("\t\t\t\t\t" + s for s in steps)
    return f"\t\t\t\tlet\n{body}\n\t\t\t\tin\n\t\t\t\t\t{last}"


def table_tmdl(i, q):
    t = q["t"]
    lines = [f"table {t}", f"\tlineageTag: {guid('table' + t)}", ""]
    for c, k in table_columns(q):
        dt, summ, fmt = TMDL_TYPE[k]
        lines += [f"\tcolumn {c}", f"\t\tdataType: {dt}"]
        if fmt:
            lines.append(f"\t\tformatString: {fmt}")
        lines += [f"\t\tlineageTag: {guid(t + c)}", f"\t\tsummarizeBy: {summ}", f"\t\tsourceColumn: {c}", ""]
    lines += [f"\tpartition {t} = m", "\t\tmode: import", "\t\tsource =", m_query(i, q), ""]
    return "\n".join(lines)


def model_files():
    d = OUT / f"{NAME}.SemanticModel"
    wjson(d / "definition.pbism", {"$schema": SCHEMA + "item/semanticModel/definitionProperties/1.0.0/schema.json", "version": "4.0", "settings": {}})
    write(d / "definition/database.tmdl", "database\n\tcompatibilityLevel: 1600\n")
    refs = "\n".join(["ref expression DatabaseName", "ref expression ServerName"] + [f"ref table {q['t']}" for q in Q])
    write(d / "definition/model.tmdl",
          "model Model\n\tculture: en-US\n\tdefaultPowerBIDataSourceVersion: powerBI_V3\n\tdiscourageImplicitMeasures\n\tsourceQueryCulture: en-US\n\n" + refs + "\n")
    meta = "meta [IsParameterQuery=true, Type=\"Text\", IsParameterQueryRequired=true]"
    write(d / "definition/expressions.tmdl",
          f'expression ServerName = "{SERVER}" {meta}\n\tlineageTag: {guid("ServerName")}\n\n'
          f'expression DatabaseName = "{DATABASE}" {meta}\n\tlineageTag: {guid("DatabaseName")}\n')
    for i, q in enumerate(Q, 1):
        write(d / f"definition/tables/{q['t']}.tmdl", table_tmdl(i, q))


# ---- report -------------------------------------------------------------
def col(entity, prop):
    return {"Column": {"Expression": {"SourceRef": {"Entity": entity}}, "Property": prop}}


def proj(entity, prop):
    return {"field": col(entity, prop), "queryRef": f"{entity}.{prop}", "nativeQueryRef": prop}


def agg(entity, prop):
    return {"field": {"Aggregation": {"Expression": col(entity, prop), "Function": 0}},
            "queryRef": f"Sum({entity}.{prop})", "nativeQueryRef": f"Sum of {prop}"}


def visual(q, idx):
    t, spec = q["t"], q["visual"]
    kind = spec[0]
    state = {}
    if kind == "table":
        vt, state = "tableEx", {"Values": {"projections": [proj(t, c) for c in spec[1]]}}
    elif kind == "column":
        vt, state = "clusteredColumnChart", {"Category": {"projections": [proj(t, spec[1])]}, "Y": {"projections": [agg(t, c) for c in spec[2]]}}
    elif kind == "line":
        vt, state = "lineChart", {"Category": {"projections": [proj(t, spec[1])]}, "Y": {"projections": [agg(t, c) for c in spec[2]]}}
    elif kind == "matrix":
        vt = "pivotTable"
        state = {"Rows": {"projections": [proj(t, spec[1])]}, "Columns": {"projections": [proj(t, spec[2])]}, "Values": {"projections": [agg(t, spec[3])]}}
    elif kind == "combo":
        vt = "lineClusteredColumnComboChart"
        state = {"Category": {"projections": [proj(t, spec[1])]}, "Y": {"projections": [agg(t, c) for c in spec[2]]},
                 "Y2": {"projections": [agg(t, c) for c in spec[3]]}}
    query = {"queryState": state}
    if kind == "line":  # months are text, keep them in calendar order
        query["sortDefinition"] = {"sort": [{"field": col(t, spec[1]), "direction": "Ascending"}], "isDefaultSort": False}
    return {"$schema": RPT + "visualContainer/2.0.0/schema.json", "name": uid(f"visual{t}", 20),
            "position": {"x": 40, "y": 30, "z": 0, "height": 640, "width": 1200},
            "visual": {"visualType": vt, "query": query, "drillFilterOtherVisuals": True}}


def report_files():
    d = OUT / f"{NAME}.Report"
    wjson(d / "definition.pbir", {"$schema": SCHEMA + "item/report/definitionProperties/2.0.0/schema.json", "version": "4.0",
                                  "datasetReference": {"byPath": {"path": f"../{NAME}.SemanticModel"}}})
    wjson(d / "definition/version.json", {"$schema": RPT + "versionMetadata/1.0.0/schema.json", "version": "2.0.0"})
    wjson(d / "definition/report.json", {"$schema": RPT + "report/3.0.0/schema.json", "themeCollection": {"baseTheme": {
        "name": "CY24SU10", "reportVersionAtImport": {"visual": "2.0.0", "page": "2.0.0", "report": "3.0.0"}, "type": "SharedResources"}}})
    pages = [uid(f"page{q['t']}", 20) for q in Q]
    wjson(d / "definition/pages/pages.json", {"$schema": RPT + "pagesMetadata/1.0.0/schema.json", "pageOrder": pages, "activePageName": pages[0]})
    for q, name in zip(Q, pages):
        wjson(d / f"definition/pages/{name}/page.json", {"$schema": RPT + "page/2.0.0/schema.json", "name": name, "displayName": q["page"],
                                                          "displayOption": "FitToPage", "height": 720, "width": 1280})
        v = visual(q, 0)
        wjson(d / f"definition/pages/{name}/visuals/{v['name']}/visual.json", v)


def main():
    if OUT.exists():  # regenerate cleanly, keep this script
        for p in OUT.iterdir():
            if p.name != Path(__file__).name:
                shutil.rmtree(p) if p.is_dir() else p.unlink()
    model_files()
    report_files()
    wjson(OUT / f"{NAME}.pbip", {"$schema": SCHEMA + "pbip/pbipProperties/1.0.0/schema.json", "version": "1.0",
                                 "artifacts": [{"report": {"path": f"{NAME}.Report"}}], "settings": {"enableAutoRecovery": True}})
    print("written", sum(1 for _ in OUT.rglob("*") if _.is_file()), "files to", OUT)


if __name__ == "__main__":
    main()
