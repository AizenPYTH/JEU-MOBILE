"""« Il vient de se trahir » : one conversation, nobody filmed. The whole exchange is readable on the first frame."""
import sys; from film2 import *
import film; from homme2 import card
I='Inter-Regular.otf'; IS='Inter-SemiBold.otf'
M=[('d',"Quelqu'un a pris un taxi avec notre compte cette nuit."),('g','Pas moi. Je dormais chez ma mère.'),('d','Bizarre.'),('g','Franchement, qui va au port à minuit ?'),('d',"J'ai jamais parlé du port.")]
def nbs(s): return s.replace(' ?','\u00a0?').replace(' !','\u00a0!')
@functools.lru_cache(None)
def bub(i,hot=False):
    side,s=M[i]; f=font(I,50); L=wrap(nbs(s),f,640); w=int(max(f.getlength(l) for l in L))+76; h=62*len(L)+46; k=3
    im=Image.new('RGBA',(w*k,h*k)); d=ImageDraw.Draw(im); d.rounded_rectangle((0,0,w*k-1,h*k-1),46*k,fill=(0,122,255) if side=='d' else (233,233,235)); im=im.resize((w,h),Image.LANCZOS); d=ImageDraw.Draw(im)
    for j,l in enumerate(L): d.text((38,20+62*j),l,font=f,fill=(255,255,255) if side=='d' else (12,12,14))
    if hot: pass
    return bgra(im)
@functools.lru_cache(None)
def dots(n):
    im=Image.new('RGBA',(150*3,92*3)); d=ImageDraw.Draw(im); d.rounded_rectangle((0,0,449,275),138,fill=(233,233,235))
    for j in range(3): d.ellipse(((36+j*30)*3,38*3,(54+j*30)*3,56*3),fill=(120,120,128) if j==n else (178,178,184))
    return bgra(im.resize((150,92),Image.LANCZOS))
@functools.lru_cache(None)
def label(s,size=84,bg=(12,12,14),fg=(255,255,255)):
    f=font(IS,size); L=s.split('\n'); lh=int(size*1.3); w=int(max(f.getlength(l) for l in L))+64; im=Image.new('RGBA',(w,lh*len(L)+20)); d=ImageDraw.Draw(im)
    for j,l in enumerate(L): q=f.getlength(l); d.rounded_rectangle(((w-q)/2-26,j*lh+4,(w+q)/2+26,(j+1)*lh+6),20,fill=bg)
    for j,l in enumerate(L): d.text(((w-f.getlength(l))/2,j*lh+int(size*.02)),l,font=f,fill=fg)
    return bgra(im)
HINT='Il sait un truc\nqu\'elle ne lui a jamais dit'
Y=[]; y=0
for i,(a,s) in enumerate(M): h=bub(i).shape[0]; Y.append(y); y+=h+26
TOP=640
def base():
    g=np.full((H,W,3),255,np.uint8); return g
def head(g):
    put(g,text('Antoine',IS,44,(12,12,14),600),540,250); put(g,text("Aujourd'hui · histoire fictive",I,30,(120,120,126),700),540,304); g[338:340]=222; return g
def row(g,i,a=1,z=1,dy=0,dx=0):
    b=bub(i); d=M[i][0]=='d'; put(g,b,(968 if d else 44)+dx,TOP+Y[i]+dy+b.shape[0],a,z,0,(1,1) if d else (0,1))
def ring_(g,i,a):
    """A red pen stroke under the message."""
    if a<=0: return
    b=bub(i); x0,y0=44,TOP+Y[i]; w=b.shape[1]; h=b.shape[0]; lay=np.zeros((h+120,w+120,4),np.float32); c=np.zeros((h+120,w+120),np.uint8); cv2.ellipse(c,((w+120)//2,(h+120)//2),(w//2+34,h//2+30),-2,-100,-100+int(372*a),255,9,cv2.LINE_AA); lay[...,3]=c; lay[...,:3]=np.float32(REDD[::-1])*(c[...,None]/255.); put(g,lay,x0+w/2,y0+h/2)
if __name__=='__main__' or True:
    v1,v2,v3=[Voice(f'tx_{n}_{k}',1.08) for n,k in(('hook',1),('relis2',1),('fin',1))]
A=v1.dur+.15; R=A+v2.dur+.1       # hook, "relis", then the answer of the other person
Q=max(R,6.6); TY=Q+1.15; ASK=TY+.35; APP=ASK+v3.dur+.15; DUR=APP+2.0
def frame(t):
    g=head(base()); sh=6*np.sin(t*2*np.pi*26)*(1 if t<.32 else 0)
    for i in range(3): row(g,i)
    z=.86+.14*back(t/.22) if t<.22 else 1; row(g,3,1,z,0,sh)
    ring_(g,3,smooth((t-.18)/.4)*fade(t,0,A+.2,0,.25))
    if A+.3<t<Q: # the reader's eye goes from the first message to the last
        k=int(np.clip((t-A-.3)/((Q-A-.3)/4),0,3)); g2=np.full_like(g,255); g2[:400]=g[:400]; row(g2,k); g=cv2.addWeighted(g,.34,g2,.66,0) if fade(t,A+.3,Q,.15,.15)>=1 else cv2.addWeighted(g,1-.66*fade(t,A+.3,Q,.15,.15),g2,.66*fade(t,A+.3,Q,.15,.15),0)
    if t>=Q: u=(t-Q)/.22; row(g,4,1,.8+.2*back(u) if u<1 else 1)
    if t>=TY: put(g,dots(int(t*3.2)%3),44,TOP+Y[4]+bub(4).shape[0]+130,min(1,(t-TY)*8),1,0,(0,1))
    a=fade(t,-1,A,0,.12); put(g,label('IL VIENT\nDE SE TRAHIR',92,REDD),540,500,a,1+.05*np.exp(-t/.12))
    put(g,label(HINT,66),540,500,fade(t,A,Q,.12,.12))
    put(g,label('Tu lui réponds quoi ?',72),540,510,fade(t,ASK,99,.12,0))
    if t>APP: g[:400]=255; card(g,270-260*(1-out((t-APP)/.3)),out((t-APP)/.12))
    if t<.4: g=cam(g,540,1130,1.045-.045*out(t/.4),540,1130,(255,255,255))
    return g
C=[('son/vibration.wav',0,.55),('son/notification.wav',0,.5),v1.cue(.05),('son/drone.wav',0,.08,1,Q,.4,.3),v2.cue(A+.05),('son/keyboard.wav',Q-.75,.5,1,Q-.08,.05),('son/impact.wav',Q-.02,.8),('son/pop.wav',Q,.5),v3.cue(ASK+.05),('son/pop.wav',APP,.4)]+[('son/tick.wav',A+.3+k*(Q-A-.3)/4,.35) for k in range(4)]
if __name__=='__main__':
    film.AMT=.4; print('dur %.1f'%DUR,[round(x,2) for x in(A,R,Q,TY,ASK,APP)])
    if 'still' in sys.argv: still(frame,[0.03,.5,A+.2,A+1,Q-1.5,Q-.4,Q+.1,TY+.3,ASK+.5,DUR-.3],'s_taxi.jpg',5)
    elif 'photos' not in sys.argv: render(frame,DUR,C,'out_taxi')
    if 'photos' in sys.argv:
        def cap(n,lab,rows,dim=(),ring=0,dot=0,size=66,bg=(12,12,14)):
            g=head(base())
            for i in rows: row(g,i,.28 if i in dim else 1)
            if ring: ring_(g,3,1)
            if dot: put(g,dots(1),44,TOP+Y[4]+bub(4).shape[0]+130,1,1,0,(0,1))
            put(g,label(lab,size,bg),540,500); cv2.imwrite(f'photos_taxi/{n}.png',g)
        os.makedirs('photos_taxi',exist_ok=True)
        cap(1,'IL VIENT\nDE SE TRAHIR',range(4),ring=1,size=92,bg=REDD); cap(2,HINT,range(4)); cap(3,'Compare\nces deux messages',range(4),dim=(1,2)); cap(4,'Tu lui réponds quoi ?',range(5),dot=1,size=74)
        g=desk().copy(); p=cv2.imread('src/cap_messages.png'); h=1080; p=cv2.resize(p,(int(p.shape[1]*h/p.shape[0]),h),interpolation=cv2.INTER_AREA); x=540-p.shape[1]//2; m=np.zeros(p.shape[:2],np.uint8); cv2.rectangle(m,(40,0),(p.shape[1]-41,h-1),255,-1); cv2.rectangle(m,(0,40),(p.shape[1]-1,h-41),255,-1)
        for a,b in((40,40),(p.shape[1]-41,40),(40,h-41),(p.shape[1]-41,h-41)): cv2.circle(m,(a,b),40,255,-1,cv2.LINE_AA)
        k=m[...,None]/255.; g[420:420+h,x:x+p.shape[1]]=(p*k+g[420:420+h,x:x+p.shape[1]]*(1-k)).astype(np.uint8)
        put(g,text('Ici, tu as tout\nson téléphone.',SERIF,88,IVORY,1000,1.08,'center',shadow=12),540,280); card(g,1420,1); cv2.imwrite('photos_taxi/5.png',g)
