"""gpt-image: oai.gen(prompt,name,refs=[],n=1,q='high',size='1152x2048'). Key added by the proxy. Cost in cost_oai.json"""
import json,base64,urllib.request,urllib.error,uuid,pathlib,mimetypes,threading
L=threading.Lock(); D=pathlib.Path(__file__).parent
def gen(prompt,name,refs=(),n=1,q='high',size='1152x2048',model='gpt-image-2.6-sunburst'):
    f=dict(model=model,prompt=prompt,n=str(n),quality=q,size=size)
    H={'Authorization':'Bearer sk-dummy'}
    if refs:
        e=uuid.uuid4().hex; b=b''.join(f'--{e}\r\nContent-Disposition: form-data; name="{k}"\r\n\r\n{v}\r\n'.encode() for k,v in f.items())
        for r in refs: b+=f'--{e}\r\nContent-Disposition: form-data; name="image[]"; filename="{pathlib.Path(r).name}"\r\nContent-Type: {mimetypes.guess_type(r)[0]}\r\n\r\n'.encode()+open(r,'rb').read()+b'\r\n'
        b+=f'--{e}--\r\n'.encode(); H['Content-Type']='multipart/form-data; boundary='+e; u='https://api.openai.com/v1/images/edits'
    else: f['n']=n; b=json.dumps(f).encode(); H['Content-Type']='application/json'; u='https://api.openai.com/v1/images/generations'
    try: d=json.load(urllib.request.urlopen(urllib.request.Request(u,b,H),timeout=400))
    except urllib.error.HTTPError as x: print(name,x.code,x.read().decode()[:500]); return
    us=d.get('usage',{}); c=us.get('output_tokens',0)*30/1e6+us.get('input_tokens',0)*8/1e6
    with L:
        p=D/'cost_oai.json'; l=json.loads(p.read_text()) if p.exists() else []; l.append([name,round(c,4)]); p.write_text(json.dumps(l)); print(name,'%.3f $'%c,'total %.3f'%sum(x[1] for x in l),flush=True)
    for i,x in enumerate(d['data']): (D/f'{name}_{i}.png').write_bytes(base64.b64decode(x['b64_json']))
