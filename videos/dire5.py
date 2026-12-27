"""New voice of the presenter: plain and lively, no whispering (the user found the first one « presque sensuelle »)."""
import dire,say,json,re,concurrent.futures as cf
W="Si je te donne le téléphone d'un disparu, tu l'ouvres ? [x] T'as tous ses messages. Ses photos. Le dernier vocal de sa mère. [y] Et dans ses contacts, y a quelqu'un qui te ment. [z] Toi, tu poses les preuves, et tu le fais craquer. [w] Ça s'appelle Conclude : Enquêtes. C'est gratuit, c'est sur iPhone. [v] Et un conseil : fais confiance à personne."
def tag(a,**k):
    t=W
    for c in 'xyzwv': t=t.replace(f'[{c}]',f"[{k[c]}]" if c in k else '')
    return a+' '+re.sub(r' +',' ',t)
T={'N_a':tag('[excited, talking to a friend, normal voice]',x='fast, enthusiastic',y='serious, clear voice',z='energetic',w='cheerful',v='amused'),
'N_b':tag('[energetic, clear voice]',y='intrigued',z='confident')}
if __name__=='__main__':
    used=json.load(open('credits.json'))
    J=[(w,n+'_'+w,T[n],1) for n in T for w in('jeune','homme')]
    with cf.ThreadPoolExecutor(2) as ex:
        for r in ex.map(say.go,J):
            if r: used[r[0]]=r[1]; json.dump(used,open('credits.json','w'),indent=0)
    print('crédits',sum(used.values()))
