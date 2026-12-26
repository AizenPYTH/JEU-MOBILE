"""The announcement: the hook over four faces, the phone, the piece laid, the App Store."""
from crack import *
A,B,C,D_,E_=[Voice(f'voix/{f}'[5:],v) for f,v in(('L_a_1',1.05),('L_b_1',1.08),('L_c2_3',1.05),('L_d_1',1.05),('L_e2_3',1.08))]
R=Rush('rush4','craquerkarim'); M=Rush('rush3','maman'); K=Crack('karim',R,R,1,'','« L\'argent »','12_k_1',None)
T1=A.dur+.3; T2=T1+B.dur+.25; T3=T2+C.dur+.75; T4=T3+D_.dur+.3; DUR=T4+E_.dur+.55
S=T1+.02; W1,W2,W3=[S+B.w[i]-.06 for i in(7,9,11)]
P=T2+C.w[5]-.1   # « À vous »
FACES=[(925,905),(310,1760),(925,1760),(305,900)]
SH=np.clip((np.arange(H)-900)/260,0,1).astype(np.float32)[:,None,None]*.985
def dark(g,a=1): return (g*(1-SH*a)+np.float32((12,11,13))*SH*a).astype(np.uint8)
def screen(img,u,cx=603,top=0,k0=.895,v=.02):
    k=k0+v*u; return cam(img,cx,top,k,540,0)
def say_(g,txt,v,t,t0,size=94,hot=None): return karaoke(g,nb(txt),v,t,t0,540,1395,size,width=900,hot=hot)
def frame(t):
    if t<T1:
        i=min(3,int(t/T1*4)); u=t-i*T1/4; x,y=FACES[i]; k=1.75+.22*u; g=cam(R.at(221),x,y,k,540,640); return say_(dark(g),"Et si le jeu de l'année venait de sortir ?",A,t,0,120)
    if t<T2:
        if t<W1: g=screen(M.at(90.6),t-T1,k0=.896,v=.03)
        elif t<W2: g=screen(R.at(146),t-W1,top=110,k0=.896,v=.02)
        elif t<W3: g=screen(R.at(170),t-W2,cx=560,top=590,k0=1.0,v=.08)
        else: g=screen(M.at(125),t-W3,cx=603,top=1000,k0=.896,v=.03)
        return say_(dark(g),"On vous donne le téléphone d'un disparu. Ses messages. Ses photos. Ses secrets.",B,t,S,82)
    if t<T3:
        if t<P: g=cam(R.at(221),603,1000,.9+.06*(t-T2),540,700)
        else:
            u=t-P; land=u-.32; j=9*np.exp(-land*11)*np.sin(land*70) if land>0 else 0; z=smooth((u-.5)/1.6); g=cam(K.drop(u-.05),603,760,.9+.06*z,540,215+j)
        return say_(dark(g) if t<P else dark(g,min(1,.55+.45*smooth((t-P)/.2))),"Quelqu'un vous a menti. À vous de le coincer.",C,t,T2+.05,96)
    if t<T4:
        g=screen(R.at(118),t-T3,top=60,k0=.895,v=.006); return say_(dark(g),"Si vous aimez résoudre des enquêtes, celui-là est pour vous.",D_,t,T3+.05,92)
    return fin(desk().copy(),t,T4)
Q=[A.cue(0),B.cue(S),C.cue(T2+.05),D_.cue(T3+.05),('son/drone.wav',0,.14,1,T4,.02,.4),('son/montee.wav',T4-2.2,.22)]
Q+=[('son/impact.wav',i*T1/4,.75 if i else .95) for i in range(4)]+[('son/souffle.wav',T1-.12,.35),('son/pop.wav',W1,.5),('son/pop.wav',W2,.5),('son/pop.wav',W3,.5),('son/coeur.wav',T2,.7),('son/paper_slide.wav',P,.5),('son/impact.wav',P+.3,.95),('son/stamp.wav',P+.3,.6),('son/folder.wav',T3-.05,.5)]
Q+=fin_cues(T4,E_)
if __name__=='__main__':
    film.AMT=.8; print('dur %.1f'%DUR,[round(x,2) for x in(T1,W1,W2,W3,T2,P,T3,T4)])
    if 'still' in sys.argv: still(frame,[0,.5,1.1,1.7,2.4,T1+.3,W1-.2,W1+.4,W2+.4,W3+.5,T2-.1,T2+.8,P+.1,P+.25,P+.5,T3-.1,T3+.6,T4-.2,T4+.6,T4+2.6,DUR-.1],'s_annonce.jpg',7)
    else: render(frame,DUR,Q,'out_00_annonce')
