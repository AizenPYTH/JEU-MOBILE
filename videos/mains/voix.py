import json,urllib.request,urllib.error,base64,concurrent.futures as cf,pathlib
T="""[pointing at something, intrigued] Attends, regarde ce message. [reading aloud] « Samedi, dernier délai. Sinon je passe chez toi. » [lower] Ben… le samedi, le mec, il disparaît. [short pause] Là, j'ai son téléphone. Je peux tout fouiller : ses messages, ses photos, ses appels… [casual] C'est un jeu, hein. T'as quatre proches, et y en a un qui ment. [excited] Moi je pars sur Karim. Je lui mets son message sous le nez, et là… [surprised, small laugh] ah ! Il change de version, direct ! [relaxed] Ça s'appelle Conclude. C'est gratuit, sur iPhone. [curious] Et toi… t'accuses qui ?"""
V=dict(homme='YV28ox2c5Cuh5rim0LrW',jeune='xlVRtVJbKuO2nwbbopa2')
def go(a):
    w,s,st=a; n=f'q_{w}_{s}'
    b=dict(text=T,model_id='eleven_v3',language_code='fr',voice_settings=dict(stability=st,similarity_boost=.75),seed=s)
    r=urllib.request.Request(f'https://api.elevenlabs.io/v1/text-to-speech/{V[w]}/with-timestamps?output_format=mp3_44100_128',json.dumps(b).encode(),{'xi-api-key':'proxy-injected','content-type':'application/json'})
    try:
        with urllib.request.urlopen(r,timeout=180) as x: c=x.headers.get('character-cost'); d=json.load(x)
    except urllib.error.HTTPError as e: return n,e.code,e.read().decode()[:300]
    open(n+'.mp3','wb').write(base64.b64decode(d['audio_base64'])); json.dump(d['alignment'],open(n+'.json','w')); return n,c
if __name__=='__main__':
    with cf.ThreadPoolExecutor(2) as ex:
        for r in ex.map(go,[(w,s,st) for w in V for s,st in((11,.3),(12,.5),(13,.0))]): print(r,flush=True)
