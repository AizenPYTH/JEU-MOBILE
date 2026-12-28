"""Voice: one take, long silences shortened; writes voix.wav and mots.json (word, start, end) in film time."""
import json,re,subprocess,numpy as np,wave
SR=48000; N='q_jeune_11'
a=np.frombuffer(subprocess.run(['ffmpeg','-loglevel','error','-i',N+'.mp3','-ac','1','-ar',str(SR),'-f','f32le','-'],capture_output=True).stdout,np.float32)
h=480; e=np.array([np.sqrt((a[i:i+h]**2).mean()) for i in range(0,len(a)-h,h)]); q=20*np.log10(np.maximum(1e-6,np.convolve(e,np.ones(3)/3,'same')))<-42
S=[];i=0
while i<len(q):
    if q[i]:
        j=i
        while j<len(q) and q[j]: j+=1
        if j-i>=12: S.append((i/100,j/100))
        i=j
    else: i+=1
if __name__=='__main__':
    for s in S: print('%.2f-%.2f %.2f'%(*s,s[1]-s[0]))
