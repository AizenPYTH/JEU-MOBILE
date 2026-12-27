"""« Ce téléphone, c'est pas le mien » : the man, the real game, the man again. One take, cut on its words."""
import sys,json
from crack import *
from taxi import label
import film
D='../homme3/'; SRC=D+('hd.mp4' if os.path.exists(D+'hd.mp4') else 'p1.mp4')
R=Rush('rush4','craquerkarim'); M=Rush('rush3','maman'); K=Crack('karim',R,R,1,'','« L\'argent »','12_k_1',None)
# --- the cut: (name, source in, source out, speed) ; silence is a source-less hold ---------------------
E=[('o1',.10,.50,1.0),('o2',.50,2.36,2.75),('L1',2.36,3.56,1.0),('L2',3.74,5.72,1.03),('L3',6.50,8.70,1.04),('L4',9.42,10.66,1.0),('L4b',11.02,12.20,1.0),
   ('L5a',12.70,13.66,1.0),('L5b',13.70,14.24,1.0),('L5c',14.30,15.12,1.0),('VOC',15.12,16.98,0),('L6a',15.42,16.46,1.03),('L6b',16.50,17.36,1.03),('BR',17.36,17.36,0),('L6c',17.82,18.62,1.0),('HIT',18.62,18.62,0),
   ('L7a',19.04,19.46,1.0),('L7b',19.84,20.62,1.0),('L8a',20.74,21.30,1.0),('L8b',21.52,22.14,1.0),('L8c',22.46,23.02,1.0),('END',23.02,23.02,0)]
K2=Voice('ap_l_1',1.12,1.5)
HOLD=dict(VOC=1.86,BR=.28,HIT=1.62,END=1.25)
T={}; t=0
for n,a,b,s in E: d=HOLD.get(n) or (b-a)/s; T[n]=(t,t+d,a,s); t+=d
DUR=t
def on(n): return T[n][0]
def end(n): return T[n][1]
def src(t):
    for n,(a,b,i,s) in T.items():
        if a<=t<b or n=='END': return n,(i+(t-a)*s if s else i)
WD=[(w['text'],w['start'],w['end']) for w in json.load(open(D+'mots.json'))['words'] if w['type']=='word']
def tw(i):
    """Output time of the word i."""
    a=WD[i][1]
    for n,(o,e,s0,sp) in T.items():
        if sp and s0-.05<=a<s0+(e-o)*sp: return max(o,o+(a-s0)/sp)
def full(img,s=1): return cam(img,603,1311,s)
# --- the man --------------------------------------------------------------------------------------------
class Man:
    def __init__(s):
        r=subprocess.run(['ffmpeg','-loglevel','error','-i',SRC,'-vf',f'fps=24,scale={W}:{H}:force_original_aspect_ratio=increase:flags=lanczos,crop={W}:{H}'+(',unsharp=5:5:.7' if 'p1' in SRC else ''),'-pix_fmt','bgr24','-f','rawvideo','-'],stdout=open('src/man3.bin','wb')); s.a=None
    def at(s,t):
        if s.a is None: s.a=np.memmap('src/man3.bin',np.uint8,'r').reshape(-1,H,W,3)
        return s.a[max(0,min(len(s.a)-1,int(t*24+1e-6)))]
MAN=None
ZO={'L1':(1.0,1.05,620),'L2':(1.10,1.15,640),'L4':(1.0,1.04,640),'L4b':(1.13,1.17,640),'L7a':(1.0,1.02,560),'L7b':(1.0,1.05,560),'L8a':(1.10,1.12,600),'L8b':(1.10,1.13,600),'L8c':(1.10,1.14,600),'END':(1.14,1.17,600)}
def man(t,dy=0):
    n,s=src(t); g=MAN.at(s); z=ZO.get(n)
    if not z: return g.copy()
    a,b=T[n][:2]; k=z[0]+(z[1]-z[0])*(t-a)/(b-a)+.05*np.exp(-(t-a)*22)*(n in('L2','L4b','L8a')); return cv2.warpAffine(g,np.float32([[k,0,540*(1-k)],[0,k,z[2]*(1-k)+dy]]),(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT)
# --- the game, in a phone, in the same kitchen ----------------------------------------------------------
MASK=None
def phone(t,img,k=.74,cx=603,cy=1000,oy=1000,pop=None,r=0):
    """The recording inside a phone body; the kitchen stays behind it, dark and soft."""
    global MASK
    if MASK is None:
        h,w=2622,1206; b=30; q=190; m=np.zeros((h+2*b,w+2*b),np.uint8)
        def rr(m,x0,y0,x1,y1,q,v):
            cv2.rectangle(m,(x0+q,y0),(x1-q,y1),v,-1); cv2.rectangle(m,(x0,y0+q),(x1,y1-q),v,-1)
            for x in(x0+q,x1-q):
                for y in(y0+q,y1-q): cv2.circle(m,(x,y),q,v,-1,cv2.LINE_AA)
        rr(m,0,0,w+2*b-1,h+2*b-1,q+b,255); i=np.zeros_like(m); rr(i,b,b,w+b-1,h+b-1,q,255); e=np.zeros_like(m); rr(e,7,7,w+2*b-8,h+2*b-8,q+b-7,255); MASK=(m,i,e,b)
    m,i,e,b=MASK; o=np.zeros(m.shape+(3,),np.uint8); o[:]=(120,122,128); o[e>0]=(10,10,12); z=o[b:-b,b:-b]; j=i[b:-b,b:-b]; z[j>0]=img[j>0]
    n,s=src(t); g=MAN.at(s if T[n][3] else T[n][2]); g=cv2.resize(cv2.GaussianBlur(cv2.resize(g,(270,480)),(0,0),9),(W,H)); g=(g*.42).astype(np.uint8)
    p=0 if pop is None else 1-back((t-pop)/.26); y=oy+900*p*(p>0)+60*p*(p<0); A=np.float32([[k,0,540-k*(cx+b)],[0,k,y-k*(cy+b)]])
    if r: c,q=np.cos(np.radians(r)),np.sin(np.radians(r)); A=np.float32([[c,q,540-c*540-q*960],[-q,c,960+q*540-c*960],[0,0,1]])[:2]@np.vstack([A,[0,0,1]]); A=A.astype(np.float32)
    S=o; Mk=m; f=1
    if k<.8: S=cv2.resize(o,None,fx=.8,fy=.8,interpolation=cv2.INTER_AREA); Mk=cv2.resize(m,None,fx=.8,fy=.8,interpolation=cv2.INTER_AREA); f=.8; A=A.copy(); A[:,:2]/=f
    w=cv2.warpAffine(S,A,(W,H),flags=cv2.INTER_LINEAR); al=cv2.warpAffine(Mk,A,(W,H),flags=cv2.INTER_LINEAR).astype(np.float32)[...,None]/255; sh=cv2.GaussianBlur(cv2.resize(al[...,0],(270,480)),(0,0),11); sh=cv2.resize(sh,(W,H))[...,None]; g=g*(1-.6*sh); return np.clip(g*(1-al)+w*al,0,255).astype(np.uint8)
def move(t,a,b,k0,k1,p0,p1,o0=960,o1=None,e=smooth):
    u=e((t-a)/(b-a)); o1=o0 if o1 is None else o1; return dict(k=k0+(k1-k0)*u,cx=p0[0]+(p1[0]-p0[0])*u,cy=p0[1]+(p1[1]-p0[1])*u,oy=o0+(o1-o0)*u)
ROW=[(900,995),(1165,1260),(1430,1525),(1700,1790)]   # Lucas, Karim, Emma, Sarah in the list
def rows(img,u):
    """A light goes down the four contacts, one after the other, the same time on each."""
    y=[1000,1465,1698,1932]; i=int(u*4*1.0); o=(img*.45).astype(np.uint8)
    if i>=4: 
        for c in y: o[c-112:c+112]=img[c-112:c+112]
        return o
    c=y[max(0,i)]; o[c-112:c+112]=img[c-112:c+112]; return o
CF=None
def confess():
    global CF
    if CF is None: CF=R.at(257.2).copy(); CF[1638:2580]=CF[1638:2580,4:12].mean(1,keepdims=True).astype(np.uint8)
    return CF
# --- captions -------------------------------------------------------------------------------------------
AMB,WHI=(255,206,84),(255,255,255)
FIX={0:'Ce',1:'téléphone,',14:'y',24:'jeu,',52:'Conclude.'}
GR_=[(0,2),(2,6),(6,9),(9,13),(13,16),(16,19),(19,22),(22,25),(25,27),(27,29),(29,31),(31,35),(35,37),(37,40),(40,44),(44,47),(47,49),(49,51),(51,52),(52,54),(54,55),(55,57),(57,59)]
CAP={}
def words():
    o=[]; 
    for w,a,b in WD:
        if w=='?' : o[-1][0]+='\u00a0?'; continue
        if w=='il' and o and o[-1][0]=='contacts,': continue
        o.append([w,a,b])
    return o
WW=words()
def tword(a):
    for n,(o,e,s0,sp) in T.items():
        if sp and s0-.06<=a<s0+(e-o)*sp+.02: return max(o,o+(a-s0)/sp)
    return None
SPLIT={"mien,","d'Alex.","samedi.","contacts,","ment.","iPhone.","toi.","messages,","photos,","vocaux.","suspect,","preuve","craque.","Alors,","Conclue.","gratuit","qui\u00a0?","jeu","l'enquêteur,","téléphone,"}
def groups():
    o=[]; g=[]
    for w,a,b in WW:
        g.append((w,tword(a)))
        if w in SPLIT or len(g)>=4: o.append(g); g=[]
    if g: o.append(g)
    return o
G=groups(); REN={'mien,':'mien.','Conclue.':'CONCLUDE','jeu':'jeu','messages,':'messages.','photos,':'photos.','Alors,':'Alors…','preuve':'preuve…',"c'est":"c'est"}
def capt(gi,hot):
    if (gi,hot) in CAP: return CAP[gi,hot]
    f=font(SANSB,88); ws=[REN.get(w,w) for w,_ in G[gi]]; sp=f.getlength(' '); L=[[]]; w=0
    for i,x in enumerate(ws):
        l=f.getlength(x)
        if w and w+l>830: L.append([]); w=0
        L[-1].append((i,x,l)); w+=l+sp
    im=Image.new('RGBA',(1000,112*len(L)+50)); d=ImageDraw.Draw(im)
    for lay in(0,1):
        for r,l in enumerate(L):
            x=500-(sum(q for _,_,q in l)+sp*(len(l)-1))/2
            for i,s,q in l:
                if lay==0: d.text((x,22+112*r),s,font=f,fill=(12,10,10,255),stroke_width=11,stroke_fill=(12,10,10,255))
                else: d.text((x,22+112*r),s,font=f,fill=(AMB if i==hot else WHI)+(255,))
                x+=q+sp
    CAP[gi,hot]=bgra(im); return CAP[gi,hot]
def subs(g,t,y):
    k=[i for i,q in enumerate(G) if q[0][1] is not None and t>=q[0][1]-.05]
    if not k: return g
    q=G[k[-1]]; n,_=src(t)
    if n in('VOC','END') or (n=='HIT' and t>=on('HIT')): return g
    h=[i for i,(w,a) in enumerate(q) if a is not None and t>=a-.03]; h=h[-1] if h else 0; u=(t-q[0][1]+.05)/.12; return put(g,capt(k[-1],h),540,y,1,.86+.14*back(u))
# --- brand ----------------------------------------------------------------------------------------------
def pill():
    if 'pill' not in CAP:
        f=font(SANSB,40); s="Jeu d'enquête · iPhone"; w=int(f.getlength(s))+126; im=Image.new('RGBA',(w,84)); d=ImageDraw.Draw(im); d.rounded_rectangle((0,0,w-1,83),42,fill=(14,12,11,245)); d.text((98,17),s,font=f,fill=(255,255,255)); p=bgra(im); put_=icon(64); a=np.zeros((84,w,4),np.float32); a[:]=p; q=a[10:74,18:82]; q[:]=q*(1-put_[...,3:]/255)+put_[:64,:64]; CAP['pill']=a
    return CAP['pill']
def card(d,y,a,press=0,q=.88,X=492):
    if a<=0: return d
    x=lambda v:X+(v-540)*q; z=lambda v:y+v*q; f=lambda v:int(v*q)
    put(d,rounded(f(990),f(236),f(48),(255,255,255)),X,y,min(1,a*2),.9+.1*back(a))
    if a<.98: return d
    put(d,icon(f(172)),x(204),y); put(d,text('CONCLUDE',"Inter-SemiBold.otf",f(54),(16,16,20),900),x(316),z(-50),1,1,0,(0,.5)); put(d,text(nb("Jeu d'enquête"),"Inter-SemiBold.otf",f(45),(16,16,20),900),x(316),z(8),1,1,0,(0,.5)); put(d,text(nb('Gratuit · uniquement sur iPhone'),'Inter-Regular.otf',f(31),(110,110,118),900),x(316),z(66),1,1,0,(0,.5))
    c=(0,122,255) if not press else (0,88,200); put(d,rounded(f(204),f(84),f(42),c,1),x(876),z(-20),1,1-.07*press); put(d,text('Obtenir','Inter-SemiBold.otf',f(41),(255,255,255),400),x(876),z(-17),1,1-.07*press); return d
FACES=None
def four(g,t,t0):
    """The four of them, the same size, together."""
    global FACES
    if FACES is None:
        b=R.at(221); FACES=[]
        for (x,y,w,h),n in zip([(62,672,455,420),(610,672,455,420),(62,1520,455,420),(632,1500,455,420)],['Sarah','Karim','Lucas','Emma']):
            q=cv2.resize(b[y:y+h,x:x+w],(222,205),interpolation=cv2.INTER_AREA); im=Image.new('RGBA',(246,286)); d=ImageDraw.Draw(im); d.rounded_rectangle((0,0,245,285),14,fill=(248,244,236)); im.paste(Image.fromarray(q[...,::-1]),(12,12)); f=font(SANSB,40); d.text((123-f.getlength(n)/2,224),n,font=f,fill=(28,26,23)); FACES.append(bgra(im))
    for i,f in enumerate(FACES):
        u=(t-t0-.05*i)/.22
        if u>0: put(g,f,146+232*i,1330,1,.86*(.6+.4*back(u)),(-3,2,-2,3)[i])
    return g
# --- the film -------------------------------------------------------------------------------------------
TAPV=on('VOC')-.10; tS=on('L6a'); tP=on('L6b'); PREV=[tword(a) for w,a,b in WW if w=='preuve'][0]; LAND=PREV+.10; CR=[tword(a) for w,a,b in WW if w=='craque.'][0]
def frame(t):
    global MAN
    if MAN is None: MAN=Man()
    n,s=src(t); y=1400; top=True
    if t<on('L1'):
        g=man(t); u=t/.28; j=6*np.sin(t*2*np.pi*24)*(t<.42); g=np.roll(g,int(j),1) if j else g; put(g,label("SA MÈRE APPELLE.",78),540,1130,1,1+.06*np.exp(-t*12)); put(g,label("LUI, IL A DISPARU.",78,REDD),540,1245,out((t-.38)/.12),1+.10*np.exp(-max(0,t-.38)*14)); y=None
    elif t<on('L3'):
        i0,i1=[tword(x) for w,x,_ in WW if w in('Il','disparu')][:2]; y=1300
        if t<i0-.05: g=man(t)
        else:
            im=R.at(131); u=t-i1; j=8*np.exp(-u*12)*np.sin(u*75) if u>0 else 0; g=cam(im,995,600,2.75+.35*(t-i0)/(end('L2')-i0)+.25*np.exp(-(t-i0+.05)*18),540+j,700,(150,170,185),cv2.INTER_CUBIC); y=1400
            if u>-.02: put(g,stamp('DISPARU',150),540,900,out((u+.02)/.05),1+.5*max(0,1-(u+.02)/.09),-8)
    elif t<on('L4'):
        a,b=on('L3'),end('L3'); c=[tword(x) for w,x,_ in WW if w=='contacts,'][0]; q=[tword(x) for w,x,_ in WW if w=="quelqu'un"][0]
        if t<c-.05: g=phone(t,M.at(90.6),pop=a,**move(t,a,c,.74,.78,(603,1000),(603,900),1010))
        else:
            im=R.at(146) if t<q else rows(R.at(146),(t-q)/(b-q)*1.15); g=phone(t,im,**move(t,c-.05,b,.80,.86,(603,1100),(603,1420),960,900))
        y=1400
    elif t<on('L5a'): g=man(t); y=1300
    elif t<on('L6a'):
        if n=='L5a': a,b=T[n][:2]; g=phone(t,R.at(174+(t-a)*6.5),pop=a,**move(t,a,b,.80,.84,(603,1000),(603,1050),1000))
        elif n=='L5b': a,b=T[n][:2]; g=phone(t,R.at(170),**move(t,a,b,1.06,1.18,(560,1000),(480,1010),800))
        else:
            a=on('L5c'); rec=116 if t<TAPV else 120.35+(t-TAPV); m=move(t,a,on('VOC')+.3,.86,1.02,(603,1700),(560,1760),900,860); g=phone(t,M.at(rec) if t>=TAPV else M.at(116),**m)
            if t<TAPV+.25: touch(g,t,540+m['k']*(108-m['cx']),m['oy']+m['k']*(1800-m['cy']),TAPV,.05)
        y=1400
        if n=='VOC': put(g,capv(),540,1400,out((t-on('VOC')-.05)/.12),1); y=None
    elif t<on('L7a'):
        if n=='L6a':
            m=move(t,tS,tP,.80,.86,(603,1150),(603,1100),930); g=phone(t,R.at(221),pop=tS,**m); touch(g,t,540+m['k']*(870-603),m['oy']+m['k']*(860-m['cy']),tP-.12,.05); y=1400
        elif t<on('L6c')-.02: u=t-LAND; j=10*np.exp(-u*11)*np.sin(u*70) if u>0 else 0; g=phone(t,dark(K.drop(t-LAND+.27)),r=.5*np.sign(j)*min(1,abs(j)/4),**move(t,tP,on('L6c'),.86,.92,(603,1180),(603,1200),930+j)); y=1490
        else:
            a=on('L6c'); im=confess(); im=im if t>=on('HIT') else np.vstack([im[:1130],np.repeat(im[1130:,4:12].mean(1,keepdims=True).astype(np.uint8),1206,1)]) ; g=phone(t,im,**(move(t,a,on('HIT')+.05,1.0,1.10,(603,760),(603,740),760) if t<on('HIT') else move(t,on('HIT'),on('L7a'),.90,.93,(603,1100),(603,1130),800))); u=t-CR; y=1400
            if u>0: g=np.roll(g,int(9*np.exp(-u*10)*np.sin(u*75)),1)
            if n=='HIT' and t>=on('HIT'): put(g,capk(),540,1400,out((t-on('HIT')+.03)/.1))
    elif t<on('L8a'): g=man(t,-120); four(g,t,on('L7a')+.04); y=1120
    else:
        g=man(t,-120); pr=on('END')+.45; card(g,1345,(t-on('L8a'))/.26,1 if pr<t<pr+.16 else 0); y=1130
        if n=='END': put(g,label("SUR L'APP STORE",74),492,1135,out((t-on('END'))/.12)); touch(g,t,788,1330,pr,.08)
    if y: subs(g,t,y)
    if t>=on('L1') and t<on('L8a'): put(g,pill(),540,168,out((t-on('L1'))/.2))
    if t<[tword(x) for w,x,_ in WW if w=='Il'][0]-.05 or n in('L4','L4b') or t>=on('L7a'): put(g,rounded(590,46,14,(14,12,11),1),540,252,.5); 
    if t<[tword(x) for w,x,_ in WW if w=='Il'][0]-.05 or n in('L4','L4b') or t>=on('L7a'): put(g,text(nb('Présentateur créé par IA · histoire fictive'),SANSM,27,(235,235,235),900,shadow=5),540,252,.85)
    return g
def dark(im):
    im=im.copy(); 
    return im
def plate(k,s,c,z=84):
    if k not in CAP:
        im=text(nb(s),SANSB,z,c,1000,1.1,'center'); h,w=im.shape[:2]; o=np.zeros((h+40,w+70,4),np.float32); p=rounded(w+70,h+40,30,(12,11,11),1); o[:]=cv2.resize(p,(w+70,h+40)); q=o[20:20+h,35:35+w]; q[:]=q*(1-im[...,3:]/255)+im; CAP[k]=o
    return CAP[k]
def capk(): return plate('k',"« OK… c'était pas réglé. »",AMB,72)
def capv():
    return plate('v',"« Alex, c'est maman. »",(255,214,206),78)
def _old():
    if 'v' not in CAP: CAP['v']=text(nb("« Alex, c'est maman. »"),SANSB,84,(255,214,206),1000,1.1,'center',stroke=0); im=CAP['v']; h,w=im.shape[:2]; o=np.zeros((h+40,w+60,4),np.float32); o[:]=cv2.resize(rounded(w+60,h+40,30,(12,11,11),1),(w+60,h+40)); s=o[20:20+h,30:30+w]; s[:]=s*(1-im[...,3:]/255)+im; CAP['v']=o
    return CAP['v']
# --- sound ----------------------------------------------------------------------------------------------
def voice():
    subprocess.run(['ffmpeg','-y','-loglevel','error','-i',SRC,'-ac','1','-ar',str(SR),'-af','highpass=f=75','son/man3.wav'],check=True); x=load('son/man3.wav'); o=np.zeros(int(DUR*SR)+SR,np.float32)
    for n,(a,b,i,s) in T.items():
        if not s or n=='o2': continue
        if s!=1: 
            subprocess.run(['ffmpeg','-y','-loglevel','error','-ss',str(i),'-t',str((b-a)*s),'-i','son/man3.wav','-af',f'atempo={s}','son/_p.wav'],check=True); y=load('son/_p.wav').copy()
        else: y=x[int(i*SR):int((i+b-a)*SR)].copy()
        m=int(.012*SR); y[:m]*=np.linspace(0,1,m); y[-m:]*=np.linspace(1,0,m)
        if n!='o1': r=np.sqrt((y[np.abs(y)>.015]**2).mean()); y*=min(3,.15/r)
        k=int(a*SR); y=y[:len(o)-k]; o[k:k+len(y)]+=y
    save('son/man3_cut.wav',o[:int(DUR*SR)])
def save(f,o):
    with wave.open(f,'wb') as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((np.clip(o,-.98,.98)*32767).astype('<i2').tobytes())
def score():
    """Low tension, a breath on « C'est un jeu », then a beat that carries the game to the answer. Written here, nothing borrowed."""
    n=int(DUR*SR); x=np.arange(n)/SR; o=np.zeros(n); rng=np.random.default_rng(5); g=lambda a,b,i=.05,f=.1: np.clip((x-a)/i,0,1)*np.clip((b-x)/f,0,1)
    J=on('L4'); Z=on('L6c'); pad=lambda F: sum(a*np.sin(2*np.pi*f*x+.8*np.sin(2*np.pi*.11*x+p)) for f,a,p in F)
    o+=pad(((73.4,.5,0),(110,.3,1),(146.8,.2,2),(174.6,.16,.7)))*.10*g(0,J,.02,.12); o+=pad(((65.4,.45,0),(98,.3,1),(155.6,.2,2),(196,.12,.4)))*.09*g(J+.02,Z,.3,.06); o+=pad(((58.3,.5,0),(87.3,.3,1),(146.8,.2,2),(174.6,.12,.4)))*.10*g(on('L7a'),DUR,.1,.35)
    def hit(t,f,d,a):
        i=int(t*SR); m=min(n-i,int(d*4*SR))
        if m>0: u=np.arange(m)/SR; o[i:i+m]+=a*(np.sin(2*np.pi*(f*u+f*.9*(1-np.exp(-u*30))/30))+.35*np.sin(2*np.pi*3*f*u)*np.exp(-u*25))*np.exp(-u/d)
    def tk(t,a,d=220):
        i=int(t*SR); m=min(n-i,3600)
        if m>0: u=np.arange(m)/SR; w=rng.normal(size=m); w=np.diff(w,prepend=0); o[i:i+m]+=a*w*np.exp(-u*d)
    b=60/112
    for a,e,v,h in((.0,J-.1,.20,0),(on('L4b'),Z-.25,.30,1),(on('L7a'),DUR-.2,.26,1)):
        t=a;k=0
        while t<e:
            hit(t,55 if k%4 else 49,.12,v*(1 if k%2==0 else .55)); 
            if h: tk(t+b/2,.05); tk(t+b/4,.02,400); tk(t+3*b/4,.02,400)
            if h and k%2: tk(t,.10,60)
            t+=b;k+=1
    save('son/score3.wav',o/np.abs(o).max()*.36)
def cues():
    voice(); score(); q=[tword(x) for w,x,_ in WW if w=="quelqu'un"][0]; e=end('L3')
    return [('son/score3.wav',0,1.0),('son/vibration1.wav',0,.8),('son/impact.wav',0,.45),('son/impact.wav',.38,.55),('son/souffle.wav',on('o2')-.02,.5),('son/man3_cut.wav',0,1.15),
      ('son/impact.wav',[tword(x) for w,x,_ in WW if w=='disparu'][0],.8),('son/stamp.wav',[tword(x) for w,x,_ in WW if w=='disparu'][0],.9),('son/souffle.wav',on('L3')-.1,.45),('son/pop.wav',on('L3')+.05,.3)]+[('son/tick.wav',q+(e-q)/1.15/4*i,.5) for i in range(4)]+[('son/souffle.wav',on('L5a')-.1,.45),('son/notification.wav',on('L5a')+.1,.25),('son/souffle.wav',on('L5b')-.08,.35),('son/souffle.wav',on('L5c')-.08,.35),('son/tick.wav',TAPV,.8),('voix/maman_ap.wav',on('VOC')+.02,1.7,1,end('VOC')+.02,.15),
      ('son/souffle.wav',tS-.1,.45),('son/tick.wav',tP-.12,.8),('son/paper_slide.wav',tP+.05,.6),('son/impact.wav',LAND,1.1),('son/stamp.wav',LAND,.9),('son/coeur.wav',on('BR'),.8),('son/impact.wav',CR,1.0),('voix/ap_l_a2.wav',on('HIT')+.04,2.6),('voix/ap_l_b.wav',on('HIT')+.52,2.6),('son/coeur.wav',on('HIT')-.05,.6)]+[('son/pop.wav',on('L7a')+.04+.05*i,.4) for i in range(4)]+[('son/souffle.wav',on('L8a')-.1,.4),('son/pop.wav',on('L8a')+.05,.4),('son/tick.wav',on('END')+.45,.9),('son/vibration1.wav',DUR-.14,.6)]
if __name__=='__main__':
    MAN=Man(); film.AMT=.4; film.FPS=30; print(SRC,'dur %.2f'%DUR,{k:round(v[0],2) for k,v in T.items()}); print([[(w,None if a is None else round(a,2)) for w,a in q] for q in G])
    if 'still' in sys.argv: 
        ts=[0,.3,.6,.95,on('L1')+.2,on('L2')+1.05,on('L2')+1.5,on('L3')+.05,on('L3')+.4,on('L3')+1.2,on('L3')+1.7,end('L3')-.08,on('L4')+.4,on('L4b')+.9,on('L5a')+.5,on('L5b')+.3,on('L5c')+.4,on('VOC')+.7,tS+.4,tP-.05,LAND-.12,LAND+.12,on('L6c')+.3,CR+.2,on('HIT')+.6,on('L7a')+.3,on('L7b')+.4,on('L8a')+.4,on('L8c')+.3,on('END')+.5]; still(frame,ts,'s_h3.jpg',10)
    else: render(frame,DUR,cues(),'out_h3')
