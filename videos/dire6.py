import say,json,concurrent.futures as cf
L=[('julie2','tx_hook','[shocked, fast] Il vient de se trahir !'),
('julie2','tx_relis','[intrigued] Relis bien. Y a un détail qu\'elle ne lui a jamais donné.'),
('julie2','tx_relis2','[intrigued, clear voice] Regarde bien. Il sait un truc qu\'elle ne lui a jamais dit.'),
('julie2','tx_fin','[amused] Et toi, tu lui réponds quoi ?')]
used=json.load(open('credits.json'))
with cf.ThreadPoolExecutor(2) as ex:
    for r in ex.map(say.go,[(w,n,t,s) for w,n,t in L for s in(1,2)]):
        if r: used[r[0]]=r[1]
json.dump(used,open('credits.json','w'),indent=0); print('crédits',sum(used.values()))
