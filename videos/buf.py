"""Buffer: uploads and posts. The key never passes here: the session's proxy adds it."""
import json,urllib.request,urllib.error,base64,os,time
def gql(q,v=None):
    r=urllib.request.Request('https://api.buffer.com',data=json.dumps({'query':q,'variables':v or {}}).encode(),headers={'content-type':'application/json'})
    try: d=json.load(urllib.request.urlopen(r,timeout=60))
    except urllib.error.HTTPError as e: raise SystemExit(f'{e.code} {e.read()[:600]}')
    if d.get('errors'): raise SystemExit(json.dumps(d['errors'],ensure_ascii=False)[:900])
    return d['data']
def upload(path,name=None):
    b=lambda s:base64.b64encode(s.encode()).decode(); data=open(path,'rb').read(); assert len(data)<100*2**20
    r=urllib.request.Request('https://uploads.buffer.com/uploads',data=data,method='POST',headers={'Tus-Resumable':'1.0.0','Content-Type':'application/offset+octet-stream','Upload-Length':str(len(data)),'Upload-Metadata':f'filename {b(name or os.path.basename(path))},organizationId {b(ORG)}'})
    for k in range(3):
        try: return json.load(urllib.request.urlopen(r,timeout=180))
        except urllib.error.HTTPError as e:
            if e.code<500 and e.code!=429: raise SystemExit(f'{e.code} {e.read()[:600]}')
            time.sleep(10*(k+1))
    raise SystemExit('upload failed')
ORG=gql('{account{organizations{id}}}')['account']['organizations'][0]['id']
