"""The 2.0: a missing surgeon, six places, two crossed out; « il est où ? ». The place is never said nor shown."""
from crack import *
import film, film2
from cinq import photo, shade, say_, SH, TOPD
import cinq
N=lambda k,s=1.1: Voice('n6_'+k,s,1.5)
A,B,C,D_,F_,G_=N('a_2',1.1),N('b_2',1.1),N('c_1',1.16),N('d_2',1.1),N('f_1',1.13),Voice('n5_g_2',1.08,1.35)
OUTP='/home/user/v2/scripts/images/out/'
FACE=cv2.imread(OUTP+'search_s202_take1.png')
CAP=cv2.imread('/tmp/claude-0/s/048096984340/scratchpad/store_2/cap/normal--S2-disparus.png')
TA=.0; TB=TA+A.dur+.18; TC=TB+B.dur+.16; TD=TC+C.dur+.14; TF=TD+D_.dur+.95; TN=TF+F_.w[15]-.06; TG=TF+F_.dur+.25; DUR=TG+3.6
CAR=TA+A.w[4]-.05; X1=TC+C.w[4]-.04; X2=TC+C.w[7]-.04; OU=TD+D_.w[9]-.05
MAP=CAP.copy(); MAP[2300:]=(10,14,19); MAP[:,:46]=MAP[:,1274:]=(10,14,19); MAP[:1205]=(10,14,19)
# places in the capture's pixels
PL=dict(labo=(293,1491),hotel=(662,1379),bar=(1055,1540),maison=(1031,2200),golf=(662,2001),clin=(293,2171))
ORD=['labo','hotel','bar','golf','clin','maison']
MAPC=(660,1800)
def fictif(g,t,y=150): put(g,rounded(620,62,31,(20,15,10,165),1),540,y); return put(g,text("Jeu d'enquête · histoire fictive",SANSM,36,IVORY,900),540,y)
def face(t,cx,cy,k):
    oy=760; k=max(k,H/1280+.004); cx=min(max(cx,540/k),1024-540/k); cy=min(max(cy,oy/k),1280-(H-oy)/k); return cam(FACE,cx,cy,k,540,oy,interp=cv2.INTER_CUBIC)
def cross(g,x,y,u,r=60):
    for i,(a,b,c,d) in enumerate(((-1,-1,1,1),(1,-1,-1,1))):
        p=out((u-.09*i)/.1)
        if p<=0: continue
        L=np.zeros((H,W),np.uint8); cv2.line(L,(int(x+a*r),int(y+b*r)),(int(x+a*r+(c-a)*r*p),int(y+b*r+(d-b)*r*p)),255,15,cv2.LINE_AA); L=(L.astype(np.float32)/255*.95)[...,None]; g=np.clip(g*(1-L)+np.float32(RED[::-1])*L,0,255).astype(np.uint8)
    return g
def plan(t):
    """The game's own map, close."""
    k=.9+.008*(t-TB); ox,oy=540,800; g=cam(MAP,*MAPC,k,ox,oy,(19,14,10)); X=lambda p:(ox+(p[0]-MAPC[0])*k,oy+(p[1]-MAPC[1])*k)
    g=(g*.96).astype(np.uint8)
    if t<TC:
        for i,n in enumerate(ORD):
            u=t-TB-.12*i
            if 0<u<.5: x,y=X(PL[n]); r=int(54+70*out(u/.45)); a=1-u/.5; L=np.zeros((H,W),np.uint8); cv2.circle(L,(int(x),int(y)),r,255,9,cv2.LINE_AA); L=(L.astype(np.float32)/255*a)[...,None]; g=np.clip(g*(1-L)+np.float32(REDD[::-1])*L,0,255).astype(np.uint8)
    for n,t0 in(('maison',X1),('golf',X2)):
        if t>t0: g=cross(g,*X(PL[n]),t-t0)
    return g
NEW=[('015_p15_baron','Retour au nid',.45),('016_p16_poteau','La clé n° 2',.5),('017_p17_rang','La femme coupée en deux',.5),('018_p18_setup','En léger différé',.5),('019_p19_corde','Trente-huit mètres',.6),('020_p20_phare','La virgule',.5),('021_p21_voie',"L'ombre des feuilles",.5),('022_p22_livre','Rue des Lilas',.5),('023_p23_brume','Neuf heures, deux fois',.5),('024_p24_seine','Le dossier bleu',.55)]
@functools.lru_cache(None)
def strip(i):
    n,name,fy=NEW[i]; im=cv2.imread(OUTP+f'case_{n}_take1.png'); h=124; k=W/im.shape[1]*1.04; z=cv2.warpAffine(im,np.float32([[k,0,-20],[0,k,h/2-fy*im.shape[0]*k]]),(W,h),flags=cv2.INTER_AREA); return (z*np.linspace(.3,.92,W)[None,:,None]).astype(np.uint8)
FACES=[f'search_s{s}0{i}_take1.png' for s in(1,2,3,4) for i in range(1,7)]
@functools.lru_cache(None)
def wall():
    """The twenty-four missing people, in four columns."""
    w=250; h=300; g=np.zeros((6*(h+14),4*(w+14),3),np.uint8); g[:]=(15,20,26)
    for i,f in enumerate(FACES):
        im=cv2.imread(OUTP+f)
        s=max(w/im.shape[1],h/im.shape[0]); im=cv2.resize(im,None,fx=s,fy=s,interpolation=cv2.INTER_AREA); y0=(im.shape[0]-h)//3; x0=(im.shape[1]-w)//2; y,x=i//4*(h+14),i%4*(w+14); g[y:y+h,x:x+w]=im[y0:y0+h,x0:x0+w]
    return g
def frame(t):
    if t<TB:
        if t<CAR: u=t/CAR; g=face(t,540,520,1.53+.12*u)
        else: g=face(t,255,690,2.1+.06*(t-CAR)+.14*np.exp(-(t-CAR)*12))
        g=shade(g); put(g,text('AVIS DE RECHERCHE',MONOB,66,(255,176,160),1000,1.1,'center',shadow=14),540,250)
        if t<CAR: put(g,text('Cet homme\na disparu.',SERIF,172,IVORY,1040,1.02,'center',shadow=22,hot='disparu'),540,1370,1,1+.012*t)
        else: e=back((t-CAR)/.25); put(g,text("Et sa voiture\nn'a pas bougé.",SERIF,146,IVORY,1040,1.04,'center',shadow=22,hot='voiture'),540,1370,min(1,(t-CAR)*9),1.1-.1*e)
        return fictif(g,t)
    if t<TD:
        g=plan(t); txt,v,t0,hot=('Six lieux possibles. Un seul est le bon.',B,TB,'seul') if t<TC else ('Sans voiture : ni la maison, ni le golf.',C,TC,None)
        return fictif(karaoke(g,nb(txt),v,t,t0,540,1430,104,width=960,hot=hot),t,150)
    if t<TF:
        if t<OU-.1: g=shade(face(t,520,500,1.53+.05*(t-TD))); txt=nb("Il sort de trois nuits de garde. D'après vous…"); karaoke(g,txt,D_,t,TD,540,1390,108,width=960); return fictif(g,t)
        g=plan(t); u=t-OU+.1; e=back(u/.28); put(g,text('Il est où ?',SERIF,210,IVORY,1060,1.0,'center',shadow=22),540,1445,min(1,u*8),1.15-.15*e); put(g,text('Dites-le en commentaire',SANSM,50,IVORY2,1000,shadow=12),540,1600,out((u-.3)/.25)); return fictif(g,t,150)
    if t<TN:
        u=(t-TF)/(TN-TF); w=wall(); k=1.02; g=cam(w,w.shape[1]/2,w.shape[0]*(.44+.1*u),k*(1.0+.04*u),540,780,(26,20,15)); g=(g*(1-SH)*(1-TOPD)*.92).astype(np.uint8); fictif(g,t,150)
        return say_(g,'Il y en a 24 comme lui à retrouver, dans la nouvelle version de Conclude.',V24,t,TF,88,hot='24')
    if t<TG:
        g=np.zeros((H,W,3),np.uint8); g[:]=(15,20,26)
        for i in range(10):
            a=t-TN-.055*i; e=out(a/.2)
            if e<=0: continue
            y=300+i*134; x=int((1-e)*(W if i%2 else -W)); p,q=max(0,x),min(W,W+x); g[y:y+124,p:q]=strip(i)[:,p-x:q-x]; put(g,text(nb(NEW[i][1]),SERIF,64,IVORY,1000,1.1,'left',shadow=16),56+x,y+62,1,1,0,(0,.5))
        a=out((t-TN)/.2); return put(g,text('10 nouvelles enquêtes',SERIF,92,IVORY,1040,1.1,'center',shadow=14),540,200,a)
    return film2.fin(desk().copy(),t,TG)
V24=F_
def cues():
    o=[A.cue(TA),B.cue(TB),C.cue(TC),D_.cue(TD),F_.cue(TF),('son/impact.wav',0,.8),('son/drone.wav',0,.13,1,TG,.03,.5),('son/impact.wav',CAR,.7),('son/souffle.wav',TB-.1,.3),('son/coeur.wav',TD+.1,.5),('son/coeur.wav',TD+1.3,.6),('son/impact.wav',OU-.1,.95),('son/souffle.wav',TF-.1,.35),('son/impact.wav',TN,.6),('son/montee.wav',TG-2.0,.18)]
    o+=[('son/pop.wav',TB+.12*i,.3) for i in range(6)]+[('son/stamp.wav',x,.7) for x in(X1,X2)]+[('son/souffle.wav',TN+.055*i,.12) for i in range(0,10,2)]
    return o+fin_cues(TG,G_)
if __name__=='__main__':
    film.AMT=.8; print('dur %.1f'%DUR,dict(CAR=CAR,TB=TB,TC=TC,X1=X1,X2=X2,TD=TD,OU=OU,TF=TF,TN=TN,TG=TG)); print([w[0] for w in F_.words],[w[0] for w in C.words],[w[0] for w in D_.words],[w[0] for w in A.words])
    if 'still' in sys.argv: still(frame,[0,.8,CAR+.3,TB+.35,TC-.1,X1+.15,TD-.05,TD+1,OU+.1,TF-.1,TF+.6,TN-.1,TN+.3,TG-.1,TG+1,TG+2.6],'s_avis.jpg',8)
    else: render(frame,DUR,cues(),'out_36_avis')
