"""One-take scene: real photo layers (room, phone in the left hand, right hand) moved like a filmed shot, with the real game on the screen."""
import cv2,json,numpy as np,sys,subprocess
cv2.setNumThreads(1)
W,H,FPS=1080,1920,30
T=json.load(open('T.json'))
def w(n,k=0): return [x for x in T if x[0].strip('.,…').lower()==n][k][1]
def we(n,k=0): return [x for x in T if x[0].strip('.,…').lower()==n][k][2]
END=we('qui',1)+1.75
# ---------- layers
def key(p,ch,lo=40,hi=130):
    a=cv2.imread(p).astype(np.float32); o=[i for i in range(3) if i!=ch]; d=a[...,ch]-np.maximum(a[...,o[0]],a[...,o[1]]); al=np.clip(1-(d-lo)/(hi-lo),0,1); al=cv2.GaussianBlur(cv2.erode(al,np.ones((3,3))),(0,0),.8)
    m=np.maximum(a[...,o[0]],a[...,o[1]]); a[...,ch]=np.minimum(a[...,ch],m*(1.0 if ch==1 else .97)); return a,al
Pi,Pa=key('ph2_0.png',0); raw=cv2.imread('ph2_0.png').astype(int); g=((raw[...,1]>150)&(raw[...,2]<140)&(raw[...,0]<140)).astype(np.uint8)
n,l,s,_=cv2.connectedComponentsWithStats(g); k=1+np.argmax(s[1:,4]); g=(l==k).astype(np.uint8); g=cv2.morphologyEx(np.pad(g,150),cv2.MORPH_CLOSE,np.ones((121,121)))[150:-150,150:-150]
SM=cv2.GaussianBlur(cv2.dilate(g,np.ones((5,5))).astype(np.float32),(0,0),1.1)
Pi[cv2.dilate(g,np.ones((9,9)))>0]=(9,9,10); PH=np.dstack([Pi*Pa[...,None],Pa*255]).astype(np.uint8); SM=(SM*255).astype(np.uint8)
Q=np.float32([(358,350),(1251,356),(1217.5,2226),(429,2243)]); HS=cv2.getPerspectiveTransform(np.float32([(0,0),(1206,0),(1206,2622),(0,2622)]),Q)
Mi,Ma=key('main_0.png',1,30,120); lab=cv2.cvtColor((Mi/255).astype(np.float32),cv2.COLOR_BGR2LAB); lp=cv2.cvtColor((Pi/255).astype(np.float32),cv2.COLOR_BGR2LAB)
def skin(L,A): return (A>.98)&(L[...,1]>8)&(L[...,2]>12)&(L[...,0]>30)
a1,a2=lab[skin(lab,Ma)],lp[skin(lp,Pa)]; mu1,mu2=a1.mean(0),a2.mean(0); sk=cv2.GaussianBlur(skin(lab,Ma).astype(np.float32),(0,0),6)[...,None]; lab2=lab.copy(); lab2[...,0]=(lab[...,0]-mu1[0])*.90+mu1[0]*.55+mu2[0]*.45; lab2[...,1:]=(lab[...,1:]-mu1[1:])*.9+mu1[1:]*.35+mu2[1:]*.65; lab=lab*(1-sk)+lab2*sk
Mi=np.clip(cv2.cvtColor(lab,cv2.COLOR_LAB2BGR),0,1)*255; HA=np.dstack([Mi*Ma[...,None],Ma*255]).astype(np.uint8)
BG=cv2.GaussianBlur(cv2.imread('l_bg_0.png'),(0,0),2.6)
LAMP=cv2.GaussianBlur(cv2.resize(cv2.imread('l_bg_0.png'),(540,960)),(0,0),16)[:, ::-1]
# ---------- the game
E={}
def ec(n):
    if n not in E: E[n]=cv2.imread(f'ec/{n}.png') if n!='bureau' else cv2.resize(cv2.imread('../cap13/normal--1-bureau.png'),(1206,2622),interpolation=cv2.INTER_AREA)
    return E[n]
sm=lambda x:(lambda u:u*u*(3-2*u))(np.clip(x,0,1)); eo=lambda x:1-(1-np.clip(x,0,1))**3
def chat(off):
    """The conversation, scrolled by off pixels (0 = the threat in the middle)."""
    if 'tall' not in E:
        a,b=ec('c190'),ec('c174'); t=np.full((2622+1031,1206,3),253,np.uint8); t[360:1900]=a[360:1900]; t[1900:2240+1031]=b[1900-1031:2240]; t[:,1180:]=253; E['tall']=t
    off=int(round(off)); o=ec('c190').copy(); o[368:2318]=E['tall'][368+off:2318+off]
    bar=ec('c190')[2240:2280].max(2)<40; o[2240:2280][bar]=0; return o
def mix(a,b,u): return cv2.addWeighted(a,1-u,b,u,0)
K=w('karim'); TK=K-.08; HOLD=(K+.36,K+.86); DEC=K+.90; POS=w('message',1)+.10; PIE=w('nez')+.22; REA=w('ah')-.62
C1=w('ça')-.10; C2=w('et',3)-.18 if len([x for x in T if x[0].lower()=='et'])>3 else w('et',2)-.18
HOME=w("j'ai")+.10; CAR=w('jeu')+.02; CON=w("t'as")-.02
def screen(t):
    if t<HOME+.35:
        d=560*(1-sm((t+.12)/.50))-26*np.sin(np.clip((t-.38)/.5,0,1)*np.pi)*0; a=chat(max(0,d))
        if t<HOME: return a
        u=eo((t-HOME)/.30); h=ec('home1'); s=1-.55*u; ww,hh=int(1206*s),int(2622*s); o=h.copy(); y=int((2622-hh)*.45*(1)-160*u); x=(1206-ww)//2
        r=cv2.resize(a,(ww,hh),interpolation=cv2.INTER_AREA); y0=max(0,y); o[y0:y+hh,x:x+ww]=mix(h[y0:y+hh,x:x+ww],r[y0-y:],float(1-u)); o[2322:]=h[2322:]; return o
    if t<CAR+.06: return ec('home') if w('messages')-.02<t<w('messages')+.28 else ec('home1')
    if t<CAR+.36: u=eo((t-CAR-.06)/.28); y=int(2622*(1-u)); a=(ec('home1')*(1-.4*u)).astype(np.uint8); a[y:]=ec('carnet')[:2622-y]; return a
    if t<CON+.05: return ec('carnet')
    if t<CON+.30: return mix(ec('carnet'),ec('qui1'),float(sm((t-CON-.05)/.25)))
    if t<TK+.04: return ec('qui1')
    if t<HOLD[0]: return mix(ec('qui1'),ec('tap3'),float(sm((t-TK-.04)/.12)))
    if t<DEC: return ec('h%02d'%min(14,8+int((t-HOLD[0])/(HOLD[1]-HOLD[0])*7)))
    if t<POS+.05: return mix(ec('h14'),ec('poser'),float(sm((t-DEC)/.16)))
    if t<PIE+.12:
        u=eo((t-POS-.05)/.28); f=ec('feuille'); a=ec('poser'); top=1240; y=int(top+(2622-top)*(1-u)); o=mix(a,f,float(u)) if u<1 else f.copy()
        if u<1: o[top:]=mix(a,(a*.35).astype(np.uint8),float(u))[top:]; o[y:]=f[top:top+2622-y]
        if t>PIE: o[1290+0:1720,30:1176]=(o[1290:1720,30:1176]*.93).astype(np.uint8)
        return o
    if t<C1:
        k=int((t-PIE-.12)*10*1.05)+2; return ec('r%02d'%min(k,RF))
    if t<C2:
        v=t-C1; return mix(ec('logo'),ec('bureau'),float(sm((v-.62)/.32)))
    return ec('qui1')
RF=13
# ---------- the finger: time, u, v on the screen (px of the game), lift 0 (touches) .. 1
s1=w('samedi',0); s2=w('samedi',1); J=[(-.2,760,1300,0),(.40,770,1830,0),(.52,790,1880,.5),(.98,990,1290,.6),(1.18,965,1262,.05),(1.34,965,1262,.45),(1.55,962,1262,.05),(2.6,972,1268,.12),(3.5,966,1258,.08),(3.95,985,1330,.6),
 (s2-.15,900,1690,.5),(s2+.12,858,1662,.03),(s2+.32,858,1662,.4),(s2+.52,862,1664,.05),(we('disparaît')-.1,872,1676,.2),(HOME-.22,690,2290,.4),(HOME-.10,680,2290,0),(HOME+.08,690,1960,.05),(HOME+.30,760,1800,.9),
 (w('fouiller'),700,1100,1.0),(w('messages')-.05,262,545,.35),(w('messages')+.08,258,528,.06),(w('messages')+.25,275,560,.4),(w('photos')-.02,846,545,.4),(w('photos')+.1,840,530,.06),(w('photos')+.24,820,570,.45),(w('appels')-.02,552,545,.4),(w('appels')+.10,546,528,.06),(w('appels')+.30,580,620,.6),
 (CAR-.14,1050,2440,.5),(CAR,1046,2425,0),(CAR+.10,1046,2425,0),(CAR+.22,980,2450,.5),(CON-.10,740,2430,.4),(CON,735,2418,0),(CON+.09,735,2418,0),(CON+.40,1120,2600,1.0),(w('ment')-.2,1150,2590,1.1),
 (w('moi')-.05,1170,2560,1.0),(w('moi')+.20,1235,1750,1.0),(TK-.10,960,1180,.4),(TK,950,1160,0),(TK+.09,950,1160,0),(TK+.24,860,1800,.5),(HOLD[0]-.02,800,2438,0),(HOLD[1]+.02,803,2436,0),(HOLD[1]+.25,960,2420,.8),(POS-.14,790,2300,.5),(POS,775,2268,0),(POS+.08,775,2268,0),(POS+.32,900,1900,.7),
 (PIE-.12,840,1610,.4),(PIE,828,1592,0),(PIE+.10,828,1592,0),(PIE+.45,1000,2050,.9),(w('ah'),1010,2020,1.0),(w('change')-.05,700,1850,.4),(w('change')+.12,690,1832,.04),(w('version')+.2,742,1836,.1),(w('direct')+.3,960,1980,.8),(C1-.001,1000,2050,.9)]
J2=[(C1,1250,2300,1.3),(C1+.35,1000,900,1.0),(w('conclude')+.25,800,345,.35),(w('conclude')+.42,785,338,.05),(w('conclude')+.75,790,342,.1),(w('gratuit')+.2,1030,900,.9),(w('iphone')+.2,1120,1500,1.1),(C2-.001,1150,1700,1.1)]
J3=[(C2,610,2560,.8),(w("t'accuses")-.1,560,2520,.6),(w("t'accuses")+.2,650,2530,.55),(we('qui',1)-.05,600,2500,.35),(we('qui',1)+.55,900,2700,1.0),(END+1,1200,2950,1.5)]
from bisect import bisect
def pch(P):
    """Monotone, so a finger never overshoots."""
    x=np.array([p[0] for p in P]); Y=np.array([p[1:] for p in P],float); h=np.diff(x); assert (h>0).all(),[P[i] for i in np.where(h<=0)[0]]; d=np.diff(Y,axis=0)/h[:,None]; m=np.zeros_like(Y)
    for i in range(1,len(x)-1): a,b=d[i-1],d[i]; m[i]=np.where(a*b>0,2*a*b/np.where(a+b==0,1,a+b),0)
    def f(t):
        t=min(max(t,x[0]),x[-1]); i=min(max(bisect(x,t)-1,0),len(h)-1); u=(t-x[i])/h[i]; return (2*u**3-3*u**2+1)*Y[i]+(u**3-2*u**2+u)*h[i]*m[i]+(-2*u**3+3*u**2)*Y[i+1]+(u**3-u**2)*h[i]*m[i+1]
    return f
F1,F2,F3=pch(J),pch(J2),pch(J3)
def tip(t): return (F1 if t<C1 else F2 if t<C2 else F3)(t)
TAPS=[1.18,1.55,s2+.12,s2+.52,CAR,CON,TK,HOLD[0]-.02,POS,PIE]
R=np.random.default_rng(8)
def wob(fs,amps):
    p=[(f*R.uniform(.85,1.15),a,R.uniform(0,6.3)) for f,a in zip(fs,amps)]; return lambda t:sum(a*np.sin(2*np.pi*f*t+q) for f,a,q in p)
SL=(.13,.31,.62,1.15,2.3,4.6)
cx,cy,cr,cz=wob(SL,(9,7,4.5,2.4,1.0,.5)),wob(SL,(8,7,5,2.6,1.2,.6)),wob(SL,(.35,.25,.14,.07,.03,.015)),wob(SL[:3],(.006,.005,.003))
px,py,pr,tx,ty=wob(SL,(5,4,3,1.6,.7,.3)),wob(SL,(5,5,3,1.6,.7,.3)),wob(SL,(.35,.3,.18,.08,.03,.01)),wob(SL[:4],(.9,.7,.4,.15)),wob(SL[:4],(1.0,.8,.4,.15))
hx,hy=wob(SL,(4,4,3,2,1.2,.6)),wob(SL,(4,4,3,2,1.2,.6))
def cam(t):
    """zoom, point of the phone picture in the centre, roll"""
    if t<C1:
        u=sm((t-3.7)/2.6); z=1.46-.17*u; c=(872+4*u,1290-10*u)
        a=sm((t-K+.3)/1.0)*(1-0); z+=.07*a; c=(c[0],c[1]+15*a); return z,c,-.6
    if t<C2: v=t-C1; return 1.19+.03*v,(878,1235),1.5
    v=t-C2; return 1.33+.02*v,(866,1290),-1.6
def A(z,c,r,dx,dy):
    r=np.radians(r); C,S=np.cos(r)*z,np.sin(r)*z; return np.array([[C,-S,540+dx-C*c[0]+S*c[1]],[S,C,960+dy-S*c[0]-C*c[1]],[0,0,1]])
def tilt(ax,ay,c,f=3400):
    ax,ay=np.radians(ax),np.radians(ay); Rm=np.array([[1,0,0],[0,np.cos(ax),-np.sin(ax)],[0,np.sin(ax),np.cos(ax)]])@np.array([[np.cos(ay),0,np.sin(ay)],[0,1,0],[-np.sin(ay),0,np.cos(ay)]])
    M=np.array([[f*Rm[0,0],f*Rm[0,1],0],[f*Rm[1,0],f*Rm[1,1],0],[Rm[2,0],Rm[2,1],f]])/f; q=np.array([[1,0,c[0]],[0,1,c[1]],[0,0,1]]); return q@M@np.linalg.inv(q)
HT=np.array([352.,326.]); KN=np.array([800.,900.]); AX=(HT-KN)/np.linalg.norm(HT-KN); LN=np.linalg.norm(HT-KN)
gy,gx=np.mgrid[0:H//8+2,0:W//8+2].astype(np.float32); GX=np.stack([gx*8,gy*8,np.ones_like(gx)],-1)
def hand(t,Mp):
    u,v,l=tip(t); l=max(0,l); p=Mp@HS@np.array([u,v,1]); p=p[:2]/p[2]; z,_,r=cam(t); z*=.625
    s=z*1.02*(1+.045*l); p=p+np.array([26,34])*l*z/.85+np.array([hx(t),hy(t)])*(.25+.75*min(1,l)); an=np.radians((u-640)/600*4.5+(v-1400)/1300*3+r*.6); C,S=np.cos(an)*s,np.sin(an)*s
    fl=3.2*(l-.25)+.8*np.sin(t*5.1)*min(1,l)*.5; M=np.array([[C,-S,0],[S,C,0],[0,0,1.]]); M[:2,2]=p-M[:2,:2]@HT; return M,fl,l
def hmap(M,fl,dx=0,dy=0):
    I=np.linalg.inv(M).astype(np.float32); q=GX-np.float32([dx,dy,0]); X=q@I[:2].T; d=X-KN.astype(np.float32); a=(d@AX.astype(np.float32))/LN; k=np.clip((a+.15)/.75,0,1); k=k*k*(3-2*k)
    side=np.abs(d@np.float32([-AX[1],AX[0]])); k*=1  # the whole finger turns about its knuckle, the skin follows
    an=np.radians(-fl)*k; c,s=np.cos(an),np.sin(an); X=np.stack([c*d[...,0]-s*d[...,1],s*d[...,0]+c*d[...,1]],-1)+KN.astype(np.float32); m=cv2.resize(X,(gx.shape[1]*8,gx.shape[0]*8),interpolation=cv2.INTER_LINEAR); return m.astype(np.float32)
def bigmap(m):  # exact half-pixel alignment of the coarse grid
    return cv2.warpAffine(m,np.float32([[1,0,-3.5],[0,1,-3.5]]),(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REPLICATE)
def jolt(t): return sum(2.6*np.exp(-(t-a)*16)*np.sin((t-a)*55) for a in TAPS if 0<=t-a<.4)
def cut_t(t): return C1 if t<C2 else C2
SCR={}
def render(t,ts):
    z,c,r=cam(t); k=z*.625; X,Y,Ro,Z=cx(t),cy(t),cr(t),cz(t); k*=1+Z
    # room: far, moves less, same roll
    zb=1.10*(1+.35*(z-1.4)*.5)*(1+Z*.4); o=cv2.warpAffine(BG,A(zb,(576+(-18 if t>=C2 else 14 if t>=C1 else 0),1024-10),r+Ro,X*.55,Y*.55)[:2],(W,H),flags=cv2.INTER_LINEAR,borderMode=cv2.BORDER_REFLECT).astype(np.float32)
    jl=jolt(t); Mp=A(k,c,r+Ro+pr(t),X+px(t),Y+py(t)+jl)@tilt(tx(t)+jl*.05,ty(t),(840,1296))
    p=cv2.warpPerspective(PH,Mp,(W,H),flags=cv2.INTER_LINEAR).astype(np.float32); a=p[...,3:]/255; sh=cv2.GaussianBlur(cv2.warpPerspective(PH[...,3],np.array([[.25,0,6],[0,.25,10],[0,0,1]])@Mp,(270,480)),(0,0),14); o*=1-.30*cv2.resize(sh,(W,H)).astype(np.float32)[...,None]/255
    o=o*(1-a)+p[...,:3]
    s=screen(ts); Mh=Mp@HS; q=cv2.warpPerspective(cv2.GaussianBlur(s,(0,0),.75),Mh,(W,H),flags=cv2.INTER_LINEAR); m=cv2.warpPerspective(SM,Mp,(W,H),flags=cv2.INTER_LINEAR).astype(np.float32)[...,None]/255
    q=(q.astype(np.float32)/255)**1.04*np.float32([.985,.97,.955])*236+7
    rf=cv2.warpAffine(LAMP,np.float32([[2.3,0,-120-X*1.6-tx(t)*22],[0,2.3,-420-Y*1.6-ty(t)*26]]),(W,H),flags=cv2.INTER_LINEAR).astype(np.float32); q+=rf*.050
    o=o*(1-m)+q*m
    glow=cv2.resize(cv2.GaussianBlur(cv2.resize(q*m,(135,240),interpolation=cv2.INTER_AREA),(0,0),9),(W,H)); o+=glow*.045*(1-m)+glow*.018*m
    M,fl,l=hand(t,Mp); mp=bigmap(hmap(M,fl))
    # soft shadow on the glass and the phone
    sc=cv2.remap(HA[...,3],cv2.resize(bigmap(hmap(M,fl,14+40*l,20+52*l)),(270,480)),None,cv2.INTER_AREA if 0 else cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT); sc=cv2.resize(cv2.GaussianBlur(sc,(0,0),2.2+6*l),(W,H)).astype(np.float32)[...,None]/255; o*=1-(.34-.14*min(1,l))*sc*np.maximum(a,m)
    h=cv2.remap(HA,mp,None,cv2.INTER_LINEAR,borderMode=cv2.BORDER_CONSTANT).astype(np.float32); ha=h[...,3:]/255; hc=h[...,:3]*(1+.02*0)+glow*.10*ha; o=o*(1-ha)+hc
    return o
YY,XX=np.mgrid[0:H,0:W].astype(np.float32); VG=(1-.13*(((XX-540)/760)**2+((YY-960)/1250)**2))[...,None]
def expo(t):  # the phone camera adapts, a little late
    v=np.mean([ec_mean(max(0,t-d)) for d in(.1,.25,.4,.55)]); return 1.07-.13*v
MEAN={}
def ec_mean(t):
    k=round(t*8)
    if k not in MEAN: MEAN[k]=float(cv2.resize(screen(k/8),(20,40),interpolation=cv2.INTER_AREA).mean()/255)
    return MEAN[k]
def speed(t):
    e=1/60; a=tip(max(0,t)); lo=C2 if t>=C2 else C1 if t>=C1 else 0; b=tip(max(lo,t-e)); return np.hypot(a[0]-b[0],a[1]-b[1])*.68
def frame(i):
    t=i/FPS; lo=C2 if t>=C2 else C1 if t>=C1 else 0; n=int(np.clip(np.ceil(speed(t)/5),2,7)); o=0
    for j in range(n): o=o+render(max(lo,t-j/n/60),t)
    o=o/n*expo(t)*VG
    rg=np.random.default_rng(i); nz=rg.normal(0,1,(H//2+2,W//2+2,3)).astype(np.float32); nz=cv2.resize(nz,(W+4,H+4),interpolation=cv2.INTER_LINEAR)[:H,:W]; fn=rg.normal(0,1,(H,W,1)).astype(np.float32); o=o+(nz*1.9+fn*1.5)*(1.25-o.mean(2,keepdims=True)/255*.8)
    o=cv2.GaussianBlur(o,(0,0),.55); return np.clip(o,0,255).astype(np.uint8)
