import say,json,dire,concurrent.futures as cf
L=[('lacaze','L_a','[intense, movie trailer, close to the mic] Et si le jeu de l\'année venait de sortir ?'),
('lacaze','L_b','[low, tense] On vous donne le téléphone d\'un disparu. [pause] Ses messages. [pause] Ses photos. [pause] Ses secrets.'),
('lacaze','L_c','[intense, low] Quelqu\'un vous ment. [pause] À vous de le coincer.'),
('lacaze','L_d','[warm, confident] Si vous aimez résoudre des enquêtes, celui-là est pour vous.'),
('lacaze','L_e','[warm, confident] Conclude : Enquêtes. Disponible maintenant sur l\'App Store. Gratuit, et uniquement sur iPhone.')]
used=json.load(open('credits.json'))
with cf.ThreadPoolExecutor(2) as ex:
    for r in ex.map(say.go,[(w,n,t,s) for w,n,t in L for s in (1,2)]):
        if r: used[r[0]]=r[1]; json.dump(used,open('credits.json','w'),indent=0)
print('crédits',sum(used.values()))
