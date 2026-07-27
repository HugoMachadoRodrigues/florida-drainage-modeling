import json, subprocess, math
def q(params):
    cmd = ["curl","-s","--max-time","240","-G",
           "https://hydro.nationalmap.gov/arcgis/rest/services/nhd/MapServer/6/query"]
    for k,v in params.items(): cmd += ["--data-urlencode", f"{k}={v}"]
    return json.loads(subprocess.run(cmd, capture_output=True, text=True).stdout)

boxes = {
 "Myakka City (flatwoods, pasto)": (-82.20, 27.30, -82.05, 27.45),
 "Ona / Hardee (flatwoods)":       (-82.00, 27.40, -81.85, 27.55),
 "Okeechobee N (pecuaria)":        (-81.10, 27.35, -80.95, 27.50),
 "Lake Wales Ridge (arenoso)":     (-81.60, 27.85, -81.45, 28.00),
}
stats = json.dumps([{"statisticType":"sum","onStatisticField":"lengthkm","outStatisticFieldName":"L"}])
print(f"{'area':<32} {'n valas':>8} {'km vala':>9} {'km2':>7} {'espac. m':>9}")
for nm,(x1,y1,x2,y2) in boxes.items():
    p = {"where":"FCODE IN (33600,33601,33603)",
         "geometry":f"{x1},{y1},{x2},{y2}","geometryType":"esriGeometryEnvelope",
         "inSR":"4326","spatialRel":"esriSpatialRelIntersects","f":"json"}
    n = q({**p,"returnCountOnly":"true"}).get("count",0)
    r = q({**p,"outStatistics":stats})
    L = r.get("features",[{}])[0].get("attributes",{}).get("L")
    latm = (y1+y2)/2
    A = (x2-x1)*111.32*math.cos(math.radians(latm)) * (y2-y1)*110.57
    sp = (A/L*1000) if L else float('nan')
    print(f"{nm:<32} {n:>8} {L:>9.1f} {A:>7.0f} {sp:>9.0f}")
print("\n  espacamento = area / comprimento total de vala, que e o L de um sistema paralelo")
