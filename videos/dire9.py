"""The five new cases (1.4): Lacaze's lines, one take per line."""
import dire,say,json,concurrent.futures as cf
L={'a':"[low, serious] C'était bien la voix de son petit-fils. [dry] Sauf qu'il n'a jamais dit ça.",
'b':"[wry] Un mariage. Cent deux invités, et un verre trafiqué.",
'c':"[low] Un refuge en pleine tempête. Et la lampe s'éteint.",
'd':"[intrigued] Un auteur de mots croisés disparaît. Le lendemain, sa grille arrive quand même.",
'e':"[suspicious] Et un immeuble, où un corbeau écrit à tout le monde.",
'f':"[confident] Cinq nouvelles enquêtes. [challenging, amused] Vous commencez par laquelle ?",
'g':"[clear, friendly] Conclude. C'est gratuit, sur iPhone."}
if __name__=='__main__':
    used=json.load(open('credits.json')); J=[('lacaze',f'n5_{n}',t,s) for n,t in L.items() for s in(1,2)]
    with cf.ThreadPoolExecutor(3) as ex:
        for r in ex.map(say.go,J):
            if r: used[r[0]]=r[1]
    for k,n in (('web/josette',510),('web/maman',256),('web/lacaze',746)): used[k]=n
    json.dump(used,open('credits.json','w'),indent=0); print('crédits',sum(used.values()))
