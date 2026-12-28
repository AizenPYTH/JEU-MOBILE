import sys,cv2,numpy as np,time
from concurrent.futures import ProcessPoolExecutor as P
import scene
def f(t): return cv2.resize(scene.frame(int(t*30)),(432,768),interpolation=cv2.INTER_AREA)
if __name__=='__main__':
    ts=[float(x) for x in sys.argv[2:]] ; a=time.time()
    with P(4) as x: r=list(x.map(f,ts))
    n=5; 
    while len(r)%n: r.append(np.zeros_like(r[0]))
    cv2.imwrite(sys.argv[1],np.vstack([np.hstack(r[i:i+n]) for i in range(0,len(r),n)]),[1,88]); print('%.1fs'%(time.time()-a),'fin',scene.END,'C1',scene.C1,'C2',scene.C2)
