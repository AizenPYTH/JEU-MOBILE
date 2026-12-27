"""The presenter (AI man): his face, the real game behind his words, his face again."""
import json
from crack import *
D='../homme2/'; MOTS=json.load(open(D+'mots.json'))
O=['F1','G1','F2','G2','F3']; GAP=.12; T0={}; t=0
for n in O: T0[n]=t; t+=MOTS[n]['d']+GAP
FACE_IN={}; u=0
for n in('F1','F2','F3'): FACE_IN[n]=u; u+=MOTS[n]['d0']+.3
END=t+.1; DUR=END+1.9
class Clip:
    def __init__(s,f):
        import subprocess as sp
        w,h=1080,1920; r=sp.run(['ffmpeg','-loglevel','error','-i',f,'-vf',f'scale={w}:{h}:force_original_aspect_ratio=increase:flags=lanczos,crop={w}:{h},fps=30','-pix_fmt','bgr24','-f','rawvideo','-'],capture_output=True).stdout
        s.a=np.frombuffer(r,np.uint8).reshape(-1,h,w,3)
    def at(s,t): return s.a[min(len(s.a)-1,max(0,int(t*30+1e-6)))]
CL=None
R=Rush('rush4','craquerkarim'); M=Rush('rush3','maman'); K=Crack('karim',R,R,1,'','« L\'argent »','12_k_1',None)
def at_(n,w): return T0[n]+next(a for x,a,b in MOTS[n]['w'] if x.startswith(w))-.05
P_,PH,VO=at_('G1','tous'),at_('G1','Ses'),at_('G1','Le'); LAY=at_('G2','fais')if any(x.startswith("fais") for x,_,_ in MOTS['G2']['w']) else T0['G2']+1.6
APP=at_('F3','Conclude')-.1
def groups(n):
    """Captions: two to four words, never across a pause."""
    o=[]; g=[]
    for w,a,b in MOTS[n]['w']:
        if not re.search(r'\w',w):
            if g: g[-1]=(g[-1][0]+'\u00a0'+w,g[-1][1],g[-1][2])
            continue
        g.append((w,a,b))
        if len(g)>=4 or w[-1] in '.?!…,' or sum(len(x[0]) for x in g)>15: o.append(g); g=[]
    if g: o.append(g)
    return [(' '.join(w for w,_,_ in g),T0[n]+g[0][1]) for g in o]
G=[x for n in O for x in groups(n)]
def subs(g,t,y=1330):
    game=T0['G1']-GAP<=t<T0['F2']-GAP or T0['G2']-GAP<=t<T0['F3']-GAP; y=1230 if t>=T0['F3']-GAP else 1560 if game else y
    k=[i for i,(x,a) in enumerate(G) if t>=a-.04]
    if not k or t>END: return g
    x,a=G[k[-1]]; u=min(1,(t-a+.04)/.1); im=text(nb(x),SANSB,82,(255,255,255),900,1.1,'center'); al=im[...,3].astype(np.uint8); q=np.zeros((al.shape[0]+40,al.shape[1]+40),np.uint8); q[20:-20,20:-20]=al
    ol=cv2.GaussianBlur(cv2.dilate(q,cv2.getStructuringElement(cv2.MORPH_ELLIPSE,(17,17))),(0,0),1.2); b=np.zeros(ol.shape+(4,),np.float32); b[...,3]=ol; put(g,rounded(im.shape[1]+50,im.shape[0]+10,34,(14,12,11),1),540,y,u*.92) if game else put(g,b,540,y,u,.92+.08*out(u)); return put(g,im,540,y,u,.92+.08*out(u))
def full(img,cx,cy,k,ox,oy): return cam(img,cx,cy,k,ox,oy)
def face(n,t,z=0):
    img=CL.at(FACE_IN[n]+t-T0[n]); k=1+z
    if k==1: return img.copy()
    m=np.float32([[k,0,540*(1-k)],[0,k,800*(1-k)]]); return cv2.warpAffine(img,m,(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
def frame(t):
    global CL
    if CL is None: CL=Clip(D+'parle.mp4')
    if t<T0['G1']-GAP: g=face('F1',t,.0+.012*t)
    elif t<T0['F2']-GAP:
        u=t-T0['G1']
        if t<P_+.25: g=full(M.at(90.6),603,0,.896+.03*u,540,0)
        elif t<PH: g=full(R.at(146),603,110,.896+.03*(t-P_),540,0)
        elif t<VO: g=full(R.at(170),560,590,1.0+.08*(t-PH),540,120)
        else: g=full(M.at(125),603,900,.896+.03*(t-VO),540,0)
    elif t<T0['G2']-GAP: g=face('F2',t,.10)
    elif t<T0['F3']-GAP:
        if t<LAY: g=full(R.at(221),603,1000,.9+.06*(t-T0['G2']),540,760)
        else:
            u=t-LAY; land=u-.32; j=9*np.exp(-land*11)*np.sin(land*70) if land>0 else 0; g=full(K.drop(u-.05),603,760,.9+.05*smooth((u-.5)/1.6),540,480+j)
            g=g.copy(); g[1540:]=(g[1540:]*np.linspace(1,.0,H-1540)[:,None,None]).astype(np.uint8)
    elif t<END:
        g=face('F3',t,.0); card(g,1500,1)
    else: g=desk().copy(); u=t-END; card(g,880,out(u/.25)); put(g,text(nb("Disponible sur l'App Store"),SERIF,92,IVORY,900,1.1,'center'),540,1130,out((u-.15)/.25)); put(g,text(nb('Gratuit · uniquement sur iPhone'),SANSM,50,IVORY2,900),540,1290,out((u-.3)/.25)); return g
    put(g,rounded(620,54,16,(14,12,11),1),540,1800,.55); put(g,text(nb('Présentateur créé par IA · histoire fictive'),SANSM,28,(235,235,235),900,shadow=6),540,1800,.75)
    return subs(g,t)
def card(d,y,a):
    """The game's line in the App Store, as it looks there."""
    if a<=0: return d
    put(d,rounded(990,230,46,(255,255,255)),540,y,a); put(d,icon(168),200,y,a); put(d,text('CONCLUDE :\nENQUÊTES','Inter-SemiBold.otf',50,(16,16,20),900,1.12),310,y-18,a,1,0,(0,.5)); put(d,text('Gratuit · uniquement sur iPhone','Inter-Regular.otf',29,(110,110,118),900),310,y+68,a,1,0,(0,.5)); put(d,rounded(188,76,38,(0,122,255),1),878,y-26,a); put(d,text('Obtenir','Inter-SemiBold.otf',38,(255,255,255),400),878,y-23,a); return d
Q=[(D+n+'c.wav',T0[n],1.0) for n in O]+[('son/drone.wav',0,.05,1,END,.3,.4),('son/pop.wav',T0['G1'],.25),('son/pop.wav',P_+.25,.25),('son/pop.wav',PH,.25),('son/pop.wav',VO,.25),('son/paper_slide.wav',LAY,.35),('son/impact.wav',LAY+.3,.6),('son/pop.wav',APP,.3),('son/impact.wav',END,.5)]
if __name__=='__main__':
    CL=Clip(D+'parle.mp4'); film.AMT=.5; print('dur %.1f'%DUR,{k:round(v,2) for k,v in T0.items()},[round(float(x),2) for x in(P_,PH,VO,LAY,APP,END)])
    if 'still' in sys.argv: still(frame,[0.02,.6,1.5,2.4,3.2,T0['G1']+.4,P_+.6,PH+.4,VO+.8,T0['F2']+.4,T0['F2']+1.6,T0['F2']+2.6,T0['G2']+.5,LAY+.1,LAY+.3,LAY+.7,T0['F3']+.4,APP+.6,T0['F3']+3,END-.8,DUR-.6],'s_homme2.jpg',7)
    else: render(frame,DUR,Q,'out_homme2')
