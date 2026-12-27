import say,json,concurrent.futures as cf
L=[('julie2','ap_a','[tense, low voice] Ne décroche pas.'),
('julie2','ap_b','[tense, low voice] C\'est pas ton téléphone. C\'est celui d\'Alex. Et depuis samedi soir… personne l\'a revu.'),
('julie2','ap_c','[ironic, calm] Ah ouais ? Et ça, c\'est quoi ?'),
('julie2','ap_d','[serious] Ils sont quatre. Toi, tu accuses qui ?'),
('julie2','ap_e','[tense, low voice] Attends… Elle rappelle.'),
('bastien','ap_k','[too calm, defensive] L\'argent ? C\'était réglé.'),
('bastien','ap_l','[sighs, giving up, ashamed] OK… C\'était pas réglé.')]
used=json.load(open('credits.json'))
with cf.ThreadPoolExecutor(4) as ex:
    for r in ex.map(say.go,[(w,n,t,s) for w,n,t in L for s in(1,2)]):
        if r: used[r[0]]=r[1]
json.dump(used,open('credits.json','w'),indent=0); print('crédits',sum(used.values()))
