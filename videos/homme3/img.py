import fal,json,urllib.request,pathlib,sys
def img(prompt,name,n=1,refs=None,ar="9:16",usd=.15,res="2K"):
    m="fal-ai/nano-banana-pro"+("/edit" if refs else ""); p=dict(prompt=prompt,num_images=n,aspect_ratio=ar,resolution=res,output_format="png")
    if refs: p["image_urls"]=[fal.uri(r,"image/jpeg" if r.endswith("jpg") else "image/png") for r in refs]
    import time
    s=fal._r("https://queue.fal.run/"+m,p)
    while True:
        x=fal._r(s["status_url"])
        if x["status"]=="COMPLETED": break
        time.sleep(3)
    r=fal._r(s["response_url"]); L=fal.D/"cost.json"; l=json.loads(L.read_text()) if L.exists() else []; l.append([name,m,usd*n]); L.write_text(json.dumps(l))
    for i,u in enumerate(r["images"]): (fal.D/f"{name}{i}.png").write_bytes(urllib.request.urlopen(u["url"]).read())
    print(name,"ok",round(sum(c[2] for c in l),2))
