"""The best film: the man's lines, one take per line so each keeps its own acting."""
import dire,say,json,concurrent.futures as cf
L={'a':"[startled, tense, normal voice] Attends. Ce téléphone… c'est pas le mien.",
'b':"[worried, fast] C'est celui d'Alex. Il a disparu samedi.",
'c':"[serious, clear] Et dans ses contacts, y a quelqu'un qui ment.",
'd':"[energetic, confident] C'est un jeu, sur iPhone. Et l'enquêteur, c'est toi.",
'e':"[engaged, fast] Tu fouilles ses messages. Ses photos. T'écoutes ses vocaux.",
'f':"[confident] Tu choisis ton suspect… tu poses la preuve… [satisfied] et là, il craque.",
'g':"[challenging, amused] Alors. T'accuses qui ?",
'h':"[friendly, clear] Conclude. C'est gratuit, sur iPhone."}
if __name__=='__main__':
    used=json.load(open('credits.json')); J=[(w,f'z_{n}_{w}',t,s) for n,t in L.items() for w in('jeune','homme') for s in(1,2)]
    with cf.ThreadPoolExecutor(3) as ex:
        for r in ex.map(say.go,J):
            if r: used[r[0]]=r[1]
    json.dump(used,open('credits.json','w'),indent=0); print('crédits',sum(used.values()))
