"""The take, tightened, in a real kitchen: writes voix.wav (48k) and T.json (words in film time)."""
import json,subprocess,numpy as np,wave
from coupe import a,SR,N
K=[(1.18,2.08,.34),(4.24,5.17,.42),(7.53,8.89,.42),(12.60,13.07,.36),(13.62,13.90,.18),(15.67,16.93,.46),(17.92,18.19,1.12),(19.81,20.30,.62),(22.75,23.80,.42),(26.43,27.52,.46)]
SP=1.03
seg=[];p=.09;m=[]           # m: (src start, src end, out start)
o=0
for s,e,k in K:
    if k>=e-s: q=(s+e)/2; seg.append(a[int(p*SR):int(q*SR)]); m.append((p,q,o)); o+=q-p; z=k-(e-s); seg.append(np.zeros(int(z*SR),np.float32)); o+=z; p=q
    else: c=(e-s-k)/2; q=(s+e)/2-c; seg.append(a[int(p*SR):int(q*SR)]); m.append((p,q,o)); o+=q-p; p=(s+e)/2+c
seg.append(a[int(p*SR):int(28.80*SR)]); m.append((p,28.8,o))
def f(x):
    x=x.copy(); n=min(240,len(x)//2)
    if n: x[:n]*=np.linspace(0,1,n); x[-n:]*=np.linspace(1,0,n)
    return x
v=np.concatenate([f(x) for x in seg]); open('t.raw','wb').write(v.tobytes())
v=np.frombuffer(subprocess.run(f'ffmpeg -loglevel error -f f32le -ar {SR} -ac 1 -i t.raw -af atempo={SP},highpass=f=120,equalizer=f=220:t=q:w=1:g=-2,equalizer=f=2800:t=q:w=1.2:g=2.5,lowpass=f=10500,acompressor=threshold=-22dB:ratio=3:attack=6:release=120:makeup=4dB -f f32le -'.split(),capture_output=True).stdout,np.float32)
def out(t):
    for s,e,q in m:
        if s-.02<=t<=e+.02: return (q+max(0,t-s))/SP
    return min((q/SP for s,e,q in m if s>t),default=None)
d=json.load(open(N+'.json')); ks=[x for x in d if 'start' in x][0]; ke=[x for x in d if 'end' in x][0]; W=[];w='';tag=False
for c,s,e in zip(d['characters']+[' '],d[ks]+[99],d[ke]+[99]):
    if c=='[': tag=True
    if not tag:
        if c.isspace():
            if w: W.append([w,round(out(s0),3),round(out(l) or 0,3)]); w=''
        else:
            if not w: s0=s
            w+=c;l=e
    if c==']': tag=False
W=[x for x in W if x[0] not in '«»:!?']; json.dump(W,open('T.json','w'),ensure_ascii=False)
r=np.random.default_rng(3); n=int(.32*SR); t=np.arange(n)/SR; ir=r.normal(0,1,n)*np.exp(-t*17)*(t>.007)
ir=np.convolve(ir,np.ones(5)/5,'same')
for dl,g in((.0058,.55),(.0094,-.4),(.0137,.35),(.0191,.28),(.0263,-.2)): ir[int(dl*SR)]+=g*9
ir/=np.sqrt((ir**2).sum()); D=len(v)/SR; L=int((D+1.6)*SR); x=np.zeros(L); x[:len(v)]=v
F=np.fft.rfft(x,2**21)*np.fft.rfft(ir,2**21); wet=np.fft.irfft(F)[:L]; y=x+.17*wet
y=y/np.abs(y).max()*.80
# room: fridge hum, air, very low
q=np.arange(L)/SR; b=np.cumsum(r.normal(0,1,L)); b-=np.convolve(b,np.ones(4800)/4800,'same'); b/=b.std(); air=np.convolve(r.normal(0,1,L),np.ones(24)/24,'same')
room=.0028*b+.006*air*.35+.0016*(np.sin(2*np.pi*50*q)+.6*np.sin(2*np.pi*100*q+1)+.25*np.sin(2*np.pi*200*q))*(1+.1*np.sin(q*.7))
np.save('voix.npy',(y).astype(np.float32)); np.save('room.npy',room.astype(np.float32))
z=(np.clip(y+room,-1,1)*32767).astype('<i2'); g=wave.open('voix.wav','wb'); g.setnchannels(1); g.setsampwidth(2); g.setframerate(SR); g.writeframes(z.tobytes()); g.close()
print('durée',round(D,2)); print(' '.join(f'{w}[{s:.2f}-{e:.2f}]' for w,s,e in W))
