"""The five new cases of the 1.4: the false voice message, four openings, « laquelle ? ». Nothing here is beyond each case's own brief."""
from crack import *
import film, film2
from taxi import label
P='/home/user/v14/scripts/images/out/case_01'
I=functools.lru_cache(None)(lambda n: cv2.imread(P+n+'.png'))
N=lambda k,s=1.1: Voice('n5_'+k,s,1.35)
A,B,C,D_,E_,F_,G_=N('a_2',1.06),N('b_2'),N('c_2',1.06),N('d_1',1.12),N('e_1',1.06),N('f_2',1.05),N('g_2',1.08)
OFF=.26; VM=5.5-OFF; TA=VM+.12; TB=TA+A.dur+.16; TC=TB+B.dur+.14; TD=TC+C.dur+.5; TE=TD+D_.dur+.14; TF=TE+E_.dur+.2; TG=TF+F_.dur+.85; DUR=TG+3.75
SAUF=TA+A.w[8]-.05; CENT=TB+B.w[2]-.05; VERRE=TB+B.w[6]-.05; LAMPE=TC+C.w[8]-.05; OFFL=TC+C.dur-.18; DISP=TD+D_.w[5]-.05; LEND=TD+D_.w[6]-.05; CORB=TE+E_.w[4]-.05; LAQ=TF+F_.w[3]-.05
SH=np.clip((np.arange(H)-1000)/330,0,1).astype(np.float32)[:,None,None]*.86; TOPD=np.clip((330-np.arange(H))/330,0,1).astype(np.float32)[:,None,None]*.6
def photo(n,t,a,b,c0,c1,k0,k1,oy=820,punch=.05):
    u=smooth((t-a)/(b-a))*.55+(t-a)/(b-a)*.45; p=punch*np.exp(-(t-a)*14); im=I(n); h,w=im.shape[:2]; k=(k0+(k1-k0)*u)*(1+p); cx=c0[0]+(c1[0]-c0[0])*u; cy=c0[1]+(c1[1]-c0[1])*u
    k=max(k,H/h+.001); cx=min(max(cx,540/k),w-540/k); cy=min(max(cy,oy/k),h-(H-oy)/k); return cam(im,cx,cy,k,540,oy,interp=cv2.INTER_CUBIC)
def shade(g,a=1): return (g*(1-SH*a)*(1-TOPD*a)).astype(np.uint8)
def chip(g,t,t0,n,name):
    a=out((t-t0)/.22); put(g,text(f'ENQUÊTE {n}',MONOB,38,(255,176,160),900,1.1,'center',shadow=10),540,186-20*(1-a),a); return put(g,text(nb(name),SERIF,62,IVORY,960,1.1,'center',shadow=14),540,276-20*(1-a),a)
def say_(g,txt,v,t,t0,size=88,hot=None): return karaoke(g,nb(txt),v,t,t0,540,1400,size,width=930,hot=hot)
BARS=np.random.default_rng(8).uniform(.25,1,34); BARS[[0,7,8,15,16,24,25,33]]=.14
WORDS=[(0,'« Mamie…'),(1.06,"c'est grave."),(2.1,"J'ai eu un accident."),(3.34,'Dis rien à papa.'),(4.3,"Tu donnes l'enveloppe\nau monsieur… »")]
def bubble(g,t):
    p=min(1,(t+OFF)/7.7); put(g,rounded(900,250,60,(250,248,244)),540,720); put(g,rounded(136,136,68,(31,138,76),1),200,720)
    for x in(-20,20): cv2.rectangle(g,(200+x-9,690),(200+x+9,750),(255,255,255),-1,cv2.LINE_AA)
    for i,b in enumerate(BARS):
        x=300+i*18; live=1+.35*np.sin(t*21+i*1.7) if abs(i/34-p)<.09 else 1; h=int(62*b*live); cv2.line(g,(x,720-h),(x,720+h),(76,138,31) if i/34<p else (190,186,180),9,cv2.LINE_AA)
    put(g,text('Numéro inconnu',SANSB,54,IVORY,900,1.1,'left',shadow=12),96,478,1,1,0,(0,.5)); return put(g,text(nb('Message vocal, 14 h 06'),SANSM,40,IVORY2,900,1.1,'left',shadow=10),96,546,1,1,0,(0,.5))
@functools.lru_cache(None)
def grid():
    n=8; c=92; im=Image.new('RGB',(n*c+60,n*c+190),(240,234,218)); d=ImageDraw.Draw(im); d.text((30,26),'MOTS CROISÉS',font=font(MONOB,54),fill=INK); d.line((30,104,n*c+30,104),fill=INK,width=4)
    r=np.random.default_rng(21); black={(int(a),int(b)) for a,b in r.integers(0,n,(13,2)) if a!=3}
    for y in range(n):
        for x in range(n):
            q=(30+x*c,140+y*c,30+x*c+c,140+y*c+c); d.rectangle(q,fill=(28,26,23) if (y,x) in black else (252,249,240),outline=INK,width=3)
            if (y,x) not in black and (x==0 or y==0): d.text((q[0]+9,q[1]+5),str(x+1 if y==0 else y+1),font=font(SANSB,24),fill=INK2)
    s=Image.new('RGBA',(im.width+160,im.height+160)); k=Image.new('RGBA',s.size); ImageDraw.Draw(k).rectangle((80,100,im.width+80,im.height+100),fill=(0,0,0,190)); s=Image.alpha_composite(s,k.filter(ImageFilter.GaussianBlur(26))); s.paste(im,(80,80)); return bgra(s)
CASES=[('0_p10_enveloppe_take1','« C\'est moi, Mamie »',.62),('1_p11_table_take1','Le plan de table',.42),('2_p12_lampe_take1','Mode tempête',.62),('3_p13_velo_take1','Quatre horizontal',.62),('4_p14_boites_take1','Chers voisins',.4)]
def frame(t):
    if t<VM:
        g=cam(cv2.GaussianBlur(I('0_p10_enveloppe_take1'),(0,0),9),900,560,1.75+.02*t,540,900); g=(g*.34).astype(np.uint8); bubble(g,t)
        k=[w for w in WORDS if t+OFF>=w[0]-.02][-1]; u=min(1,(t+OFF-k[0])/.12) if k[0] else 1; return put(g,text(nb(k[1]),SERIF,112,(255,226,214),1000,1.1,'center',shadow=16),540,1170,u,.94+.06*u)
    if t<TB:
        g=photo('0_p10_enveloppe_take1',t,VM,SAUF,(1050,520),(1050,540),1.7,1.95) if t<SAUF else photo('0_p10_enveloppe_take1',t,SAUF,TB,(1100,560),(1100,560),2.5,2.65)
        if t>=SAUF: g=np.clip(g*np.float32((.55,.55,.8)),0,255).astype(np.uint8)
        g=shade(g); chip(g,t,VM,'010',"« C'est moi, Mamie »")
        return say_(g,"C'était bien la voix de son petit-fils. Sauf qu'il n'a jamais dit ça.",A,t,TA,hot='jamais')
    if t<TC:
        g=photo('1_p11_riviere_take1',t,TB-.02,CENT,(840,560),(840,540),1.68,1.8) if t<CENT else photo('1_p11_table_take1',t,CENT,VERRE,(1190,640),(1090,640),1.95,1.97) if t<VERRE else photo('1_p11_table_take1',t,VERRE,TC,(330,700),(330,705),2.3,2.6)
        g=shade(g); chip(g,t,TB,'011','Le plan de table'); return say_(g,'Un mariage. Cent deux invités, et un verre trafiqué.',B,t,TC*0+TB,hot='trafiqué')
    if t<TD:
        g=photo('2_p12_lampe_take1',t,TC-.02,TD,(960,690),(960,690),1.7,2.35,oy=860).astype(np.float32)
        if t>OFFL:
            u=t-OFFL; f=(.55 if u<.05 else .9 if u<.1 else .3 if u<.16 else .7 if u<.2 else 0); l=g.mean(2,keepdims=True); g=g*f+(1-f)*(l*np.float32((.26,.17,.11)))
        s=out((t-TC)/.5); r=np.random.default_rng(int(t*30)); 
        g=np.clip(g,0,255).astype(np.uint8)
        for x,y,z in r.uniform(0,1,(90,3)): cv2.line(g,(int(x*W),int(y*H)),(int(x*W-26*z-8),int(y*H+9*z+3)),(200,190,180) if t<OFFL else (74,66,58),1+int(z*2),cv2.LINE_AA)
        g=shade(g); chip(g,t,TC,'012','Mode tempête'); return say_(g,"Un refuge en pleine tempête. Et la lampe s'éteint.",C,t,TC,hot="s'éteint")
    if t<TE:
        if t<DISP: g=photo('3_p13_chat_take1',t,TD-.02,DISP,(576,800),(576,860),1.3,1.42)
        elif t<LEND: g=photo('3_p13_velo_take1',t,DISP,LEND,(980,600),(1000,600),1.72,1.9)
        else:
            g=(photo('3_p13_velo_take1',t,LEND,TE,(1000,600),(1000,600),1.9,1.95,punch=0)*.32).astype(np.uint8); u=t-LEND; e=out(u/.28); put(g,grid(),540,760+(1-e)*500,min(1,u*6),.92*(1.05-.05*e)+.012*u,-2.2*e)
        g=shade(g); chip(g,t,TD,'013','Quatre horizontal'); return say_(g,'Un auteur de mots croisés disparaît. Le lendemain, sa grille arrive quand même.',D_,t,TD,76,hot='disparaît')
    if t<TF:
        g=photo('4_p14_boites_take1',t,TE-.02,CORB,(560,560),(700,520),1.68,1.8) if t<CORB else photo('4_p14_fissure_take1',t,CORB,TF,(576,700),(576,760),1.27,1.4)
        if t>=CORB: u=t-CORB; e=back(u/.3); put(g,sheet(640,420),540,740,min(1,u*8),1.12-.12*e,-3); put(g,text('Chers voisins,',SERIFI,84,INK,600),540,700,min(1,u*8),1.12-.12*e,-3)
        g=shade(g); chip(g,t,TE,'014','Chers voisins'); return say_(g,'Et un immeuble, où un corbeau écrit à tout le monde.',E_,t,TE,hot='corbeau')
    if t<TG:
        g=np.zeros((H,W,3),np.uint8); g[:]=(15,20,26); h=206
        for i,(n,name,fy) in enumerate(CASES):
            u=t-TF-.02-.1*i; e=out(u/.25)
            if e<=0: continue
            im=I(n); k=W/im.shape[1]*1.04; z=cv2.warpAffine(im,np.float32([[k,0,-20],[0,k,h/2-fy*im.shape[0]*k]]),(W,h),flags=cv2.INTER_AREA); z=(z*np.linspace(.34,.9,W)[None,:,None]).astype(np.uint8); y=230+i*(h+14); x=int((1-e)*(W if i%2 else -W)); a,b=max(0,x),min(W,W+x); g[y:y+h,a:b]=z[:,a-x:b-x]
            put(g,text(nb(name),SERIF,74,IVORY,960,1.1,'left',shadow=16),60+x,y+h/2,1,1,0,(0,.5))
        return karaoke(g,nb('Cinq nouvelles enquêtes. Vous commencez par laquelle ?'),F_,t,TF,540,1560,84,width=1000,hot='laquelle')
    return film2.fin(desk().copy(),t,TG)
_t=film2.text
film2.text=lambda s,*a,**k: _t({'CONCLUDE :\nENQUÊTES':"CONCLUDE : Jeu\nd'enquête"}.get(s,s),*a,**k)
QQ=[('voix/n5_faux.mp3',-0,1.25)]
def cues():
    o=[('tmp/n5_faux_c.wav',0,1.5),('son/drone.wav',VM,.13,1,TG,.03,.4),A.cue(TA),B.cue(TB),C.cue(TC),D_.cue(TD),E_.cue(TE),F_.cue(TF),('son/montee.wav',TG-2.0,.2)]
    o+=[('son/impact.wav',x,.6) for x in(VM,TB,TC,TD,TE)]+[('son/impact.wav',SAUF,.95),('son/coeur.wav',SAUF+.6,.6),('son/pop.wav',VERRE,.5),('son/tick.wav',OFFL,.9),('son/neon_buzz.wav',OFFL,.5,1,OFFL+.22,.03),('son/impact.wav',OFFL+.2,.8),('son/souffle.wav',DISP-.1,.35),('son/paper_slide.wav',LEND,.6),('son/paper.wav',CORB,.5),('son/stamp.wav',CORB+.08,.5)]
    return o+[('son/souffle.wav',TF+.1*i,.22) for i in range(5)]+fin_cues(TG,G_)
if __name__=='__main__':
    film.AMT=.8; os.makedirs('tmp',exist_ok=True); subprocess.run(['ffmpeg','-y','-loglevel','error','-ss',str(OFF),'-t',str(VM),'-i','voix/n5_faux.mp3','-af',f'afade=t=out:st={VM-.08:.2f}:d=0.08','-ar','48000','-ac','1','tmp/n5_faux_c.wav'])
    print('dur %.1f'%DUR,[round(x,2) for x in(VM,SAUF,TB,CENT,VERRE,TC,OFFL,TD,DISP,LEND,TE,CORB,TF,LAQ,TG)])
    if 'still' in sys.argv: still(frame,[0,1.2,3.4,4.6,VM+.5,SAUF+.6,TB+.5,CENT+.6,VERRE+.6,TC+1,OFFL+.35,TD+.6,DISP+.4,LEND+.3,LEND+1.2,TE+.6,CORB+.5,TF+.25,TF+2,TG+.6,TG+2.4],'s_cinq.jpg',7)
    else: render(frame,DUR,cues(),'out_34_cinq')
