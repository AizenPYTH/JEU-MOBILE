"""python3 rendu.py i  -> part i of 4 (frames with captions); python3 rendu.py son -> sound; python3 rendu.py fin -> film"""
import sys,subprocess,json,numpy as np
import scene as S
from scene import *
from PIL import Image,ImageDraw,ImageFont
FN='/home/user/v14/ScreenshotKit/Sources/ScreenshotUI/Resources/Fonts/'
import glob
B='/usr/share/fonts/opentype/inter/Inter-Bold.otf'
N=int(S.END*30)
LINES=[('attends',0,'Attends, regarde ce message.'),('samedi',0,'« Samedi dernier délai. »'),('sinon',0,'« Sinon je passe chez toi. »'),('ben',0,'Ben… le samedi,'),('le',1,'le mec, il disparaît.'),('là',0,"Là, j'ai son téléphone."),('je',1,'Je peux tout fouiller :'),('ses',0,'ses messages, ses photos,'),('ses',2,'ses appels…'),("c'est",0,"C'est un jeu, hein."),("t'as",0,"T'as quatre proches,"),('et',0,'et y en a un qui ment.'),('moi',0,'Moi, je pars sur Karim.'),('je',3,'Je lui mets son message'),('sous',0,'sous le nez, et là…'),('ah',0,'Ah !'),('il',1,'Il change de version, direct !'),('ça',0,"Ça s'appelle CONCLUDE."),("c'est",1,"C'est gratuit, sur iPhone."),('et',2,'Et toi…'),("t'accuses",0,"Et toi… t'accuses qui ?")]
def cap(s,size,y,sw,fill=(255,255,255,255),x=None):
    f=ImageFont.truetype(B,size); l=f.getlength(s); im=Image.new('RGBA',(W,size*2)); d=ImageDraw.Draw(im); px=(W-l)/2 if x is None else x
    sh=Image.new('RGBA',im.size); ImageDraw.Draw(sh).text((px,size*.35),s,font=f,fill=(0,0,0,150),stroke_width=sw+2,stroke_fill=(0,0,0,150)); from PIL import ImageFilter; im=Image.alpha_composite(im,sh.filter(ImageFilter.GaussianBlur(5))); d=ImageDraw.Draw(im); d.text((px,size*.35),s,font=f,fill=fill,stroke_width=sw,stroke_fill=(0,0,0,fill[3])); a=np.array(im).astype(np.float32); assert l<W-60,s; return a[...,2::-1],a[...,3:]/255,y
C=[(w(k,i)-.06,cap(s,60,170,4)) for k,i,s in LINES]; assert all(a[0]<b[0] for a,b in zip(C,C[1:])),[round(c[0],2) for c in C]
IA=cap('Créé par IA · histoire fictive',27,112,1,(255,255,255,215)); FIN=cap("CONCLUDE · dispo sur l'App Store",42,262,3)
def lay(o,c):
    r,a,y=c; h=r.shape[0]; o[y:y+h]=(o[y:y+h]*(1-a)+r*a).astype(np.uint8)
def out(i):
    o=frame(i); t=i/FPS; k=[c for a,c in C if a<=t]
    if k: lay(o,k[-1])
    lay(o,IA)
    if t>we('qui',1)+.25: lay(o,FIN)
    return o
def son():
    SR=48000; v=np.load('voix.npy'); r=np.load('room.npy'); L=int(S.END*SR); x=np.zeros(L); q=min(L,len(v)); x[:q]=v[:q]; rm=np.resize(r,L); g=np.random.default_rng(5)
    def add(y,t,a): i=int(t*SR); e=min(L,i+len(y)); x[i:e]+=a*y[:e-i]
    def tap(): n=int(.05*SR); t=np.arange(n)/SR; z=np.convolve(g.normal(0,1,n),np.ones(9)/9,'same')*np.exp(-t*420)*2.2+np.sin(2*np.pi*(170-600*t)*t)*np.exp(-t*110); return z/np.abs(z).max()
    for a in S.TAPS: add(tap(),a,.055*g.uniform(.8,1.2))
    n=int(.32*SR); sw=np.convolve(g.normal(0,1,n),np.ones(14)/14,'same')*np.hanning(n); add(sw,.02,.03); add(sw,S.HOME-.08,.03)
    def f(n): return np.frombuffer(subprocess.run(f'ffmpeg -loglevel error -i ../videos/son/{n}.wav -af highpass=f=450,lowpass=f=7000 -ac 1 -ar {SR} -f f32le -'.split(),capture_output=True).stdout,np.float32)
    y=f('paper_slide'); y=y/np.abs(y).max(); add(y[:int(.7*SR)],S.CAR+.05,.05); add(y[:int(.7*SR)],S.PIE+.05,.06)
    fd=np.ones(L); fd[-int(.35*SR):]=np.linspace(1,0,int(.35*SR)); z=((x+rm)*fd).astype(np.float32); open('son.raw','wb').write(z.tobytes())
if __name__=='__main__':
    m=sys.argv[1]
    if m=='son': son()
    elif m=='fin':
        open('l.txt','w').write(''.join(f"file 'part{i}.mp4'\n" for i in range(4)))
        subprocess.run('ffmpeg -y -loglevel error -f concat -i l.txt -f f32le -ar 48000 -ac 1 -i son.raw -map 0:v -map 1:a -c:v libx264 -preset medium -crf 18 -pix_fmt yuv420p -colorspace bt709 -color_primaries bt709 -color_trc bt709 -af loudnorm=I=-15:TP=-1.5:LRA=9 -c:a aac -b:a 192k -ar 48000 -movflags +faststart -shortest film.mp4'.split(),check=True)
    else:
        i=int(m); a,b=N*i//4,N*(i+1)//4; p=subprocess.Popen(f'ffmpeg -y -loglevel error -f rawvideo -pix_fmt bgr24 -s {W}x{H} -r {FPS} -i - -vf scale=out_color_matrix=bt709 -c:v libx264 -preset veryfast -crf 10 -pix_fmt yuv420p part{i}.mp4'.split(),stdin=subprocess.PIPE)
        for k in range(a,b): p.stdin.write(out(k).tobytes())
        p.stdin.close(); p.wait(); print('partie',i,'ok',flush=True)
