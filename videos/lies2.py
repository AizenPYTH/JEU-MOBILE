"""Films 16 to 26 (even numbers): six more riddles of the game, answer at the end."""
from lies import *
import lies
def tent_():
    s=[(line((120,640),(330,330),(560,640),(120,640)),10,BL),(line((330,330),(610,300),(790,610),(560,640)),10,BL),(line((330,340),(300,640)),6,BL),(line((330,340),(390,640)),6,BL),(line((50,660),(820,656)),7,BL),(circ(620,150,82,a0=-90,a1=275),9,RED)]
    return Sketch(860,740,s+[(line((x-14,y),(x+14,y)),5,BL) for x,y in((120,110),(300,170),(450,80),(200,250),(780,240))]+[(line((x,y-14),(x,y+14)),5,BL) for x,y in((120,110),(300,170),(450,80),(200,250),(780,240))],12)
def violin_():
    b=line((430,330),(500,318),(552,350),(556,410),(520,446),(516,486),(556,520),(580,590),(540,664),(430,690),(320,664),(280,590),(304,520),(344,486),(340,446),(304,410),(308,350),(360,318),(430,330))
    return Sketch(860,760,[(b,10,BL),(line((408,470),(408,96),(452,96),(452,470),(408,470)),7,BL),(circ(430,70,30),8,BL)]+[(line((x0,y),(x1,y)),7,BL) for x0,x1,y in((372,408,120),(372,408,160),(452,488,120),(452,488,160))]+[(line((x,110),(x,600)),3,BL) for x in(418,426,434,442)]+[(line((386,560),(474,560)),8,RED),(line((372,500),(360,530),(376,560),(364,596)),5,BL),(line((488,500),(500,530),(484,560),(496,596)),5,BL),(line((690,90),(640,700)),7,BL),(line((712,94),(662,702)),3,BL)],13)
def tooth_():
    t=line((430,250),(360,190),(270,200),(220,280),(236,390),(276,470),(290,600),(326,690),(368,660),(386,540),(430,500),(474,540),(492,660),(534,690),(570,600),(584,470),(624,390),(640,280),(590,200),(500,190),(430,250))
    return Sketch(860,760,[(t,11,BL),(line((280,270),(300,240),(340,232)),6,BL),(circ(520,330,34),8,RED),(line((720,120),(690,400),(700,640)),8,BL),(circ(735,92,34,24),7,BL)],14)
def cake_():
    s=[(line((190,430),(600,300),(700,420),(190,430)),10,BL),(line((190,430),(196,620),(690,612),(700,420)),10,BL),(line((194,520),(696,508)),7,BL),(line((190,440),(220,480),(260,446),(310,490),(360,442),(420,486),(480,436),(540,480),(600,430),(650,466),(696,424)),7,BL),(circ(560,268,34),8,RED),(line((560,234),(580,180)),5,RED),(circ(440,668,340,36),8,BL)]
    return Sketch(860,760,s+[(line((760,250),(700,560)),7,BL)]+[(line((752+d,250),(766+d,150)),5,BL) for d in(-16,0,16)],15)
def empty_():
    im=[(box(230,250,640,660),11,BL),(line((190,256),(435,90),(684,250)),11,BL),(line((50,664),(810,660)),8,BL),(box(396,500,476,660),8,BL),(circ(460,584,5),6,BL)]
    for x in(270,520): im+=[(box(x,320,x+86,430),7,BL)]+[(line((x,340+k*22),(x+86,340+k*22)),4,BL) for k in range(4)]
    return Sketch(860,760,im+[(line((90,660),(90,430)),8,BL),(box(30,360,180,440),7,BL)]+[(line((x,660),(x+10,610)),4,BL) for x in range(560,800,26)],16)
def word(txt,x,y,size=54,after=1.0,color=RED,r=0): return lambda im,t,s: onto(im,txt,SANSB,size,color,x,y,r=r) if t>after else im
lies.DEF.update({
'lune':lambda:Lie('lune',tent_,"Il a tout vu, dit-il. Cette nuit-là, c'était impossible.",'16_a_1','GASPARD, CAMPEUR',"« Dans la nuit du 14, j'ai tout vu depuis ma tente. Pas de lampe, pas besoin : c'était la pleine lune. »",'16_b_1',
  [('Météo · nuit du 14','Ciel dégagé, aucun nuage, 16 degrés.'),('De Gaspard · le 14, 23 h','Quelle nuit, on voit toutes les étoiles !'),('Calendrier du camping','Le 14 : nouvelle lune. Le 29 : pleine lune.'),('Photo · le 14, 20 h','La tente de Gaspard, tournée vers le lac.'),('Accueil du camping','Emplacement 7, du 12 au 16.')],
  'C',"C'était C. Le 14, c'était la nouvelle lune. Il faisait nuit noire.",'16_c_1',fv='x_fin2_1'),
'violon':lambda:Lie('violon',violin_,"Tous les voisins l'ont entendue. Et pourtant, elle ment.",'18_a_1','HÉLÈNE, MUSICIENNE',"« Le 7 au soir, je répétais chez moi, sur mon violon. Les voisins vous le diront. »",'18_b_1',
  [('Voisine du dessous · le 7','On a entendu du violon de 20 h à 22 h, comme tous les soirs.'),("Agenda d'Hélène",'Le 12 : concert. Répéter !!'),('Enceinte du salon · le 7','Allumée de 19 h 58 à 22 h 01.'),('Atelier du luthier',"Un violon au nom d'Hélène. Déposé le 6, repris le 9. Pas d'instrument de prêt."),("D'Hélène · le 5",'Une corde a lâché, et le chevalet bouge.')],
  'D',"C'était D. Son violon était en réparation. Les voisins ont écouté une enceinte.",'18_c_1',ment='ELLE MENT.',stamp_hook=True,q2='Laquelle la trahit ?'),
'montreal':lambda:Lie('montreal',phone_,"Il a raté son appel. Et son excuse est fausse.",'20_a_1','THOMAS, À PARIS',"« Camille m'a appelé de Montréal à midi, heure de là-bas. Je n'ai pas répondu : il était minuit passé ici, je dormais. »",'20_b_1',
  [('Téléphone de Thomas','Un appel manqué de Camille, le jour de son arrivée.'),('Pense-bête sur le frigo',"Camille est à Montréal ! 6 heures de moins qu'ici."),('De Thomas · le lendemain','Désolé, je dormais !'),("Billet d'avion",'Paris → Montréal, un passager : Camille D.'),('De Camille',"Je t'appelle à midi, heure d'ici.")],
  'B',"C'était B. Midi à Montréal, c'est 18 heures à Paris.",'20_c_1',deco=word('APPEL MANQUÉ',430,250,34),fv='x_fin2_1'),
'maison':lambda:Lie('maison',empty_,"Cette maison est vide depuis janvier. Quelqu'un y\u00a0vit.",'22_a_1','MONSIEUR BRUN, PROPRIÉTAIRE',"« La maison est vide depuis janvier. Personne n'y habite, je vous le garantis. »",'22_b_1',
  [('Photo depuis la route · avril',"Les volets sont fermés, l'herbe est haute."),('Agence · avril','Toujours aucune visite pour votre maison.'),('Assurance · janvier','Contrat maintenu pour un logement inoccupé.'),("Compteur d'eau de la maison",'Janvier : 0\u00a0m³. Février : 0\u00a0m³. Mars : 11\u00a0m³. Avril : 12\u00a0m³.'),('Panneau','À VENDRE. Belle maison, travaux à prévoir.')],
  'D',"C'était D. Onze mètres cubes d'eau en mars. Dans une maison vide.",'22_c_1',deco=word('À VENDRE',105,400,30),stamp_hook=True,q2='Laquelle le prouve ?'),
'dentiste':lambda:Lie('dentiste',tooth_,"Il a un agenda, un ticket, un témoin. Et il ment.",'24_a_1','SAMI, TRENTE ANS',"« Mercredi à 15 heures, j'étais dans le fauteuil de mon dentiste, le docteur Vidal. »",D24,
  [('Agenda de Sami','Mercredi, 15 h : dentiste !!'),('Répondeur du docteur Vidal','Le cabinet est ouvert les lundi, mardi, jeudi et vendredi. Fermé le mercredi.'),('De sa sœur · mercredi, 12 h','Courage pour ta dent.'),('Tramway · mercredi, 14 h 20','Un trajet, zone 1.'),('Docteur Vidal · en janvier','Pensez à votre contrôle annuel.')],
  'B',"C'était B. Le mercredi, le cabinet est fermé.",'24_c_1',stamp_hook=True,fv='x_fin2_1'),
'gateau':lambda:Lie('gateau',cake_,"Il a 16 ans. Et il ment très mal.",G26,'THÉO, SEIZE ANS',"« Le gâteau ? Je n'y ai pas touché. Je déteste le chocolat. »",'26_b_1',
  [('De Théo à un copain · 16 h 20','Je rentre, je meurs de faim.'),('Photo · 17 h 05','Un carton de pâtisserie vide sur la table du salon.'),('De Théo à sa grand-mère · en mars',"Ton fondant au chocolat, c'est le meilleur du monde. J'en ai repris trois fois."),('De sa sœur · 17 h 10','QUI a fini le gâteau ???'),('Carnet de santé',"Théo : allergique aux noix. Rien d'autre à signaler.")],
  'C',"C'était C. Le chocolat, il en a repris trois fois.",'26_c_1',stamp_hook=True)})
D24='24_b_2'; G26='26_a_2'
N2={'lune':16,'violon':18,'montreal':20,'maison':22,'dentiste':24,'gateau':26}
if __name__=='__main__':
    k=sys.argv[1]; F=DEF[k](); print(k,'dur %.1f'%F.DUR,'A %.1f B %.1f OV %.1f Q %.1f END %.1f'%(F.A,F.B,F.OV,F.Q,F.END))
    if 'still' in sys.argv: still(F.frame,[.05,1.2,F.A-.1,F.B-.3,F.B+.08,F.IN[1]+.9,F.IN[3]+.9,F.OV+1.2,F.R+1.2,F.END-.3],f's_{k}.jpg',10)
    else: os.makedirs('out',exist_ok=True); render(F.frame,F.DUR,F.cues(),f'out_{N2[k]:02d}_{k}')
