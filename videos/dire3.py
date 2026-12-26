"""Voices of the films 16 to 26 (even numbers), one take each. python3 dire3.py [seed name...]"""
import dire,say,json,sys,concurrent.futures as cf
H='[tense, close to the mic] '; R='[low, slowly] '
L=[('lacaze','16_a',H+"Il a tout vu, dit-il. [pause] Cette nuit-là, c'était impossible."),
('homme','16_b',"[calm, certain] Dans la nuit du quatorze, j'ai tout vu depuis ma tente. Pas de lampe, pas besoin : c'était la pleine lune."),
('lacaze','16_c',R+"C'était C. Le quatorze, c'était la nouvelle lune. Il faisait nuit noire."),
('lacaze','18_a',H+"Tous les voisins l'ont entendue. [pause] Et pourtant, elle ment."),
('femme','18_b',"[polite, sure of herself] Le sept au soir, je répétais chez moi, sur mon violon. Les voisins vous le diront."),
('lacaze','18_c',R+"C'était D. Son violon était en réparation. Les voisins ont écouté une enceinte."),
('lacaze','20_a',H+"Il a raté son appel. [pause] Et son excuse est fausse."),
('jeune','20_b',"[casual, sorry] Camille m'a appelé de Montréal à midi, heure de là-bas. Je n'ai pas répondu : il était minuit passé ici, je dormais."),
('lacaze','20_c',R+"C'était B. Midi à Montréal, c'est dix-huit heures à Paris."),
('lacaze','22_a',H+"Cette maison est vide depuis janvier. [pause] Quelqu'un y vit."),
('homme','22_b',"[annoyed, certain] La maison est vide depuis janvier. Personne n'y habite, je vous le garantis."),
('lacaze','22_c',R+"C'était D. Onze mètres cubes d'eau en mars. [pause] Dans une maison vide."),
('lacaze','24_a',H+"Il a un agenda, un ticket, un témoin. [pause] Et il ment."),
('jeune','24_b',"[defensive] Mercredi à quinze heures, j'étais dans le fauteuil de mon dentiste, le docteur Vidal."),
('lacaze','24_c',R+"C'était B. Le mercredi, le cabinet est fermé."),
('lacaze','26_a',H+"Il a seize ans. [pause] Et il ment très mal."),
('jeune','26_b',"[defensive, teenager] Le gâteau ? Je n'y ai pas touché. Je déteste le chocolat."),
('lacaze','26_c',R+"C'était C. Le chocolat, il en a repris trois fois.")]
if __name__=='__main__':
    seed=int(sys.argv[1]) if len(sys.argv)>1 else 1; only=sys.argv[2:]
    used=json.load(open('credits.json'))
    with cf.ThreadPoolExecutor(2) as ex:
        for r in ex.map(say.go,[(w,n,t,seed) for w,n,t in L if not only or n in only]):
            if r: used[r[0]]=r[1]; json.dump(used,open('credits.json','w'),indent=0)
    print('crédits',sum(used.values()))
