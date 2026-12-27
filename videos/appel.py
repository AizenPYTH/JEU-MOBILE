"""« Ne décroche pas »: the missing man's mother calls, and she calls again at the end (the film loops)."""
import sys
from crack import *
from homme2 import card
from taxi import label
import film
R=Rush('rush4','craquerkarim'); M=Rush('rush3','maman'); K=Crack('karim',R,R,1,'','« L\'argent »','12_k_1',None)
A,B,C_,D_,E_=[Voice(f'ap_{k}',s,1.4) for k,s in(('a_1',1.05),('b_2',1.14),('c_2',1.05),('d_2',1.05),('e_1',1.08))]; K1=Voice('ap_k_2',1.05,1.35); K2=Voice('ap_l_1',1.08,1.4); GAP2=0; K2.gain=2.6
ML=6.1
tA=.04; T1=A.dur+.16; tB=T1; TAP=tB+B.dur+.02; T2=TAP+.72            # home, his portrait, the messages, the voice message
PLAY=T2+.28; tM=PLAY+.1; T3=tM+ML-.1; tK=T3+.12; T4=tK+K1.dur+.2; tC=T4   # his mother, then the friend
PR=T4+max(1.55,C_.dur-.3); T5=PR+1.75; T6=T5+2.95; tL=T6+.12; T7=tL+K2.dur+.3; tD=T7; Q=tD+D_.w[2]; T8=tD+D_.dur+.55; RING=T8+2.0; tE=RING+.12; DUR=tE+E_.dur+.12
BAN=None
def banner():
    global BAN
    if BAN is None:
        im=R.at(206)[199:437,31:1177]; h,w=im.shape[:2]; a=np.zeros((h*4,w*4),np.uint8); q=84*4; W4,H4=w*4-14,h*4-14
        cv2.rectangle(a,(q,12),(W4-q,H4),255,-1); cv2.rectangle(a,(12,q),(W4,H4-q),255,-1)
        for x in(12+q,W4-q):
            for y in(12+q,H4-q): cv2.circle(a,(x,y),q,255,-1)
        a=cv2.resize(a,(w,h),interpolation=cv2.INTER_AREA).astype(np.float32); BAN=np.dstack([im*(a/255)[...,None],a]).astype(np.float32)
    return BAN
def shake(t,t0):
    u=t-t0
    if u<0: return 0,0
    on=1 if (u%.62)<.4 else 0; return 10*on*np.sin(u*2*np.pi*23),4*on*np.cos(u*2*np.pi*19)
DARK=None
def calling(t,t0,a=1,big=1):
    """The mother's messages in the dark, her call over them."""
    global DARK
    if DARK is None: DARK=cam(cv2.GaussianBlur(M.at(116),(0,0),3),603,1311,.92).astype(np.float32)*.26
    x,y=shake(t,t0); g=np.clip(DARK,0,255).astype(np.uint8); return put(g,banner(),540+x,640+y,a,.90*big,.35*np.sign(x) if x else 0)
def zoom(img,t,a,b,c0,c1,k0,k1,ox=540,oy=960,bg=(0,0,0),punch=.10):
    """A slow move with a push at its start."""
    u=smooth((t-a)/(b-a)); p=punch*np.exp(-(t-a)*16); k=(k0+(k1-k0)*u)*(1+p); return cam(img,c0[0]+(c1[0]-c0[0])*u,c0[1]+(c1[1]-c0[1])*u,k,ox,oy,bg)
def word(v,t0,n): return t0+v.w[n]
W_=(255,255,255); AMB=(255,205,110); ROSE=(255,214,206)
S=[(word(B,tB,0),"C'est pas\nton téléphone.",W_),(word(B,tB,4),"C'est celui d'Alex.",W_),(word(B,tB,7),'Et depuis samedi soir…',W_),(word(B,tB,11),"personne l'a revu.",W_),(TAP+.05,None,W_),
 (tM+.04,"« Alex, c'est maman. »",ROSE),(tM+1.84,'« Bon… »',ROSE),(tM+2.9,'« Tu réponds\ntoujours pas. »',ROSE),(tM+4.5,'« Je veux juste\nentendre ta voix. »',ROSE),(T3,None,W_),
 (tK,"« L'argent ?\nC'était réglé. »",AMB),(tC,'Ah ouais ?',W_),(word(C_,tC,2),"Et ça, c'est quoi ?",W_),(PR,None,W_),
 (tL,"« OK…",AMB),(tL+K2.w[1]-GAP2,"« OK… c'était\npas réglé. »",AMB),(T7,None,W_)]
def subs(g,t,y):
    k=[i for i,x in enumerate(S) if t>=x[0]-.03]
    if not k or S[k[-1]][1] is None: return g
    a,x,c=S[k[-1]]; u=min(1,(t-a+.03)/.1); im=text(nb(x),SANSB,80,c,960,1.12,'center'); put(g,rounded(im.shape[1]+56,im.shape[0]+18,34,(12,11,11),1),540,y,u*.94,.93+.07*out(u)); return put(g,im,540,y,u,.93+.07*out(u))
BL=None
def confess():
    """His answer: its first sentence only, the rest stays for the player."""
    global BL
    if BL is None:
        im=R.at(262).copy(); a=im[1700:2010].copy(); b=cv2.GaussianBlur(a,(0,0),17); im[1700:1785,548:]=b[:85,548:]; im[1785:2010]=b[85:]; BL=im
    return BL
def frame(t):
    y=1330
    if t<T1:
        g=calling(t,0); put(g,label('NE DÉCROCHE\nPAS',122,REDD),540,1040,1,1+.05*np.exp(-t*9)); g=cam(g,540,800,1+.02*t,540,800,(6,6,7)); y=None
    elif t<TAP+.2:
        a1=word(B,tB,4)-.06; a2=word(B,tB,7)-.06; a3=word(B,tB,11)-.06
        if t<a1: g=zoom(M.at(90.2),t,T1,a1,(603,900),(603,860),.93,1.0,oy=800)
        elif t<a2: g=zoom(R.at(131),t,a1,a2,(995,600),(995,600),2.9,3.2,oy=740,bg=(150,170,185))
        elif t<a3: g=zoom(M.at(100.5),t,a2,a3,(603,1040),(603,1120),.93,.96,oy=860,bg=(253,253,253))
        else:
            g=zoom(M.at(100.5),t,a3,TAP+.2,(470,800),(470,800),1.18,1.3,oy=700,bg=(253,253,253)); touch(g,t,540+(420-470)*1.29,700,TAP,.05)
    elif t<T3:
        rec=119.0 if t<PLAY else min(139,120.35+(t-PLAY)); u=t-T2; k=1.08+.018*max(0,u)
        if t<T2: g=zoom(M.at(104),t,TAP+.2,T2,(603,1500),(603,1600),.95,1.0,oy=900,bg=(253,253,253))
        else:
            g=cam(M.at(rec),520+25*smooth(u/5),1640+60*smooth(u/5),k,540,760,(253,253,253)); touch(g,t,540+(130-520)*1.08,760+(1802-1640)*1.08,PLAY,.05)
        if t>=tM+4.44: g=zoom(R.at(131),t,tM+4.44,T3,(995,590),(995,570),3.2,3.75,oy=760,bg=(150,170,185),punch=.05)
        elif t>=tM+2.86: g=zoom(M.at(rec),t,tM+2.86,tM+4.44,(480,1290),(480,1310),1.36,1.46,oy=700,bg=(253,253,253),punch=.05)
        y=1390
    elif t<T4: g=zoom(R.at(242),t,T3,T4,(603,640),(603,650),1.22,1.32,oy=760); g=(g*(1-np.clip((np.arange(H)-1380)/70,0,1))[:,None,None]).astype(np.uint8); y=1400
    elif t<T6:
        if t<PR: kt=K.MSG+.35+(t-T4)*.95 if t<PR-.3 else K.PRESS-(PR-t)
        elif t<T5: kt=K.PRESS+(t-PR)*1.15
        else:
            u=t-T5; kt=K.ROOM+.15+u*1.25 if u<.9 else K.TAP2-.55+(u-.9)
        g=K.frame(kt); y=1390
    elif t<T7:
        u=t-T6; j=7*np.exp(-u*9)*np.sin(u*60); g=zoom(confess(),t,T6,T7,(603,1180),(603,1230),.90,.93,540+j,700); y=1560
    elif t<T8:
        f=[(300,960),(890,960),(310,1850),(890,1850)]; st=(Q-T7)/4
        if t<Q: i=min(3,int((t-T7)/st)); a=T7+i*st; g=zoom(R.at(221),t,a,a+st,f[i],f[i],1.72,1.82,oy=860,punch=.2)
        else: g=zoom(R.at(221),t,Q,T8,(603,647),(603,647),.90,.92,oy=430,bg=(12,17,22),punch=.12); put(g,label('TU ACCUSES QUI ?',104,REDD),540,300,1,1+.12*np.exp(-(t-Q)*10))
        y=None
    else:
        u=t-T8; g=desk().copy(); put(g,text('Fouille son téléphone.\nTrouve qui ment.',SERIF,92,IVORY,980,1.1,'center',shadow=12),540,1010,out((u-.1)/.25)); card(g,1300,out(u/.2)); put(g,text(nb("Disponible sur l'App Store"),SANSM,46,IVORY2,900),540,1480,out((u-.3)/.25)); y=None
        put(g,text('Histoire fictive',SANSM,32,IVORY2,900),540,1550,.8*out((u-.3)/.25))
        if t>RING:
            q=smooth((t-RING)/.16); d=calling(t,RING,0); g=cv2.addWeighted(g,1-q,d,q,0); card(g,1300,1-smooth((t-DUR+.2)/.18)); x,yy=shake(t,RING); b=out((t-RING)/.22); put(g,banner(),540+x,-150+790*b+yy,1,.90); put(g,label('ELLE RAPPELLE…',96),540,980,out((t-tE-.02)/.1))
    return subs(g,t,y) if y else g
def score():
    """The tension under the pictures: written for this cut, nothing borrowed."""
    n=int(DUR*SR); x=np.arange(n)/SR; o=np.zeros(n); rng=np.random.default_rng(3); g=lambda a,b,i=.05,f=.1: np.clip((x-a)/i,0,1)*np.clip((b-x)/f,0,1)
    pad=sum(a*np.sin(2*np.pi*f*x+.8*np.sin(2*np.pi*.09*x+p)) for f,a,p in((73.4,.5,0),(110,.3,1),(146.8,.22,2),(174.6,.16,.7),(220,.07,1.9))); o+=pad*.10*(g(T1,T3,.3,.3)*.8+g(T3,T5+2.1,.2,.08)+g(T7,T8+.4,.05,.4)*1.1+g(T8,RING,.3,.2)*.6)
    def hit(t,f,d,a):
        i=int(t*SR); m=min(n-i,int(d*4*SR)); 
        if m>0: u=np.arange(m)/SR; o[i:i+m]+=a*(np.sin(2*np.pi*(f*u+f*.9*(1-np.exp(-u*30))/30))+.35*np.sin(2*np.pi*3*f*u)*np.exp(-u*25))*np.exp(-u/d)
    def tk(t,a):
        i=int(t*SR); m=min(n-i,2400)
        if m>0: u=np.arange(m)/SR; o[i:i+m]+=a*rng.normal(size=m)*np.exp(-u*220)
    st=.5
    for a,b,v,q in((T1,TAP,.20,1),(T3,T5+2.0,.26,.5),(T7,T8+.1,.32,.5)):
        t=a; k=0
        while t<b-.05: hit(t,55,.11,v*(1 if k%2==0 else .6)); tk(t+st*q/2,.05); t+=st*q; k+=1
    m=max(np.abs(o).max(),1e-6); o=o/m*.42
    import wave
    with wave.open('son/tension_appel.wav','wb') as w: w.setnchannels(1);w.setsampwidth(2);w.setframerate(SR);w.writeframes((o*32767).astype('<i2').tobytes())
def half(i):
    f=f'voix/ap_l_{"ab"[i]}.wav'; e=K2.e[0]+.3; subprocess.run(['ffmpeg','-y','-loglevel','error','-i',K2.file,'-af',(f'atrim=0:{e:.3f},afade=t=out:st={e-.2:.3f}:d=0.2' if i==0 else f'atrim={K2.w[1]-.04:.3f}:9,asetpts=PTS-STARTPTS,afade=t=in:d=0.02'),f],check=True); return f
LAND=T5+.9+.55+.05+.27
def cues():
    score(); st=(Q-T7)/4
    return [('son/tension_appel.wav',0,1.0),('son/vibration1.wav',0,.75),('son/impact.wav',0,.5),('son/vibration1.wav',.62,.5),A.cue(tA),B.cue(tB),('son/souffle.wav',T1-.1,.4),('son/pop.wav',word(B,tB,4)-.06,.3),('son/souffle.wav',word(B,tB,7)-.15,.3),('son/impact.wav',word(B,tB,11)-.06,.5),('son/tick.wav',TAP,.7),('son/tick.wav',PLAY,.7),
     ('voix/maman_ap.wav',tM,1.5),('son/coeur.wav',T3-.75,.6),('son/impact.wav',T3,.45),K1.cue(tK),C_.cue(tC),('son/souffle.wav',T4-.12,.35),('son/paper.wav',T4+.3,.4),('son/tick.wav',PR,.7),('son/vibration1.wav',PR+.05,.3),('son/paper_slide.wav',PR+.15,.5),('son/stamp.wav',PR+.5,.9),
     ('son/souffle.wav',T5-.12,.35),('son/tick.wav',T5+.38,.6),('son/paper_slide.wav',T5+.45,.5),('son/montee.wav',LAND-1.75,.35),('son/tick.wav',T5+1.45,.7),('son/impact.wav',LAND,1.1),('son/stamp.wav',LAND,.7),('son/coeur.wav',LAND+.62,.9),K2.cue(tL),
     D_.cue(tD)]+[('son/pop.wav',T7+i*st,.4) for i in range(4)]+[('son/impact.wav',Q,.9),('son/stamp.wav',T8,.4),('son/vibration1.wav',RING,.7),('son/vibration1.wav',RING+.62,.7),E_.cue(tE)]+([('son/vibration1.wav',RING+1.24,.6)] if RING+1.6<DUR else [])
if __name__=='__main__':
    film.AMT=.5; print('dur %.2f'%DUR,{k:round(float(v),2) for k,v in dict(T1=T1,TAP=TAP,T2=T2,PLAY=PLAY,T3=T3,T4=T4,PR=PR,T5=T5,LAND=LAND,T6=T6,T7=T7,Q=Q,T8=T8,RING=RING).items()})
    if 'still' in sys.argv: still(frame,[0,.6,T1+.3,word(B,tB,4)+.4,word(B,tB,7)+.4,TAP-.2,TAP+.4,PLAY,tM+.8,tM+3.4,tM+5,T3+.6,T4+.3,PR-.2,PR+.9,T5+.2,T5+1.2,LAND-.15,LAND+.5,T6+.3,tL+K2.w[1]-.3,T7+.1,(T7+Q)/2+.05,Q+.4,T8+.8,RING+.15,tE+.5,DUR-.03],'s_appel.jpg',7)
    else: render(frame,DUR,cues(),'out_appel')
