"""The 2.0: one missing person, six places; the answer is never said. One take per line."""
import say,json,concurrent.futures as cf
L={'a':"[low, serious] Cet homme a disparu. [pause] Et sa voiture n'a pas bougé.",
'b':"[low] Six lieux possibles. Un seul est le bon.",
'c':"[thinking] Sans voiture : ni la maison, ni le golf.",
'd':"[low, intrigued] Il sort de trois nuits de garde. [challenging] D'après vous… il est où ?",
'e':"[confident] Nouveau dans Conclude : vingt-quatre disparus à retrouver. [pause] Et dix nouvelles enquêtes."}
if __name__=='__main__':
    used=json.load(open('credits.json')); J=[('lacaze',f'n6_{n}',t,s) for n,t in L.items() for s in(1,2)]
    with cf.ThreadPoolExecutor(3) as ex:
        for r in ex.map(say.go,J):
            if r: used[r[0]]=r[1]; print(r)
    json.dump(used,open('credits.json','w'),indent=0)
