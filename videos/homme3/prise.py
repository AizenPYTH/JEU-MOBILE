import fal,sys
HEAD="""@image_1 is the exact first frame. One single continuous take, vertical, handheld real smartphone footage in an ordinary French kitchen at night. Same man throughout, same clothes, same light. Naturalistic, restrained acting like a very good film actor: small precise expressions, natural blinking, no grimace, no wide grin. Clear normal speaking voice, not whispered, native Parisian French, brisk pace, no long pauses. Close, dry sound. No music, no subtitles, no added text.
Immediately, in the first instant, he snatches the buzzing phone off the table, lifts it beside his face with its back to the camera, screen glow on his cheek, eyes into the lens, and speaks right away. The camera pushes in fast to a close shot on his face, then stays close with tiny handheld movement.
"""
V={'p1':HEAD+"""He speaks French, straight to the viewer:
(tense, startled) « Ce téléphone, c'est pas le mien. »
(worried, faster) « C'est celui d'Alex. Il a disparu samedi. »
(he glances at the screen, then back, suspicious) « Et dans ses contacts, y a quelqu'un qui ment. »
(the tension drops, he lowers the phone a little, a spark in the eyes, energetic and friendly) « C'est un jeu, sur iPhone. Et l'enquêteur, c'est toi. »
(fast, engaged, scrolling the phone with his thumb) « Tu fouilles ses messages. Ses photos. T'écoutes ses vocaux. »
(building up) « Tu choisis ton suspect, tu poses la preuve… et là, il craque. »
(leans in to the lens, one eyebrow up, daring) « Alors. T'accuses qui ? »
(simple, warm, small nod) « Conclude. C'est gratuit, sur iPhone. »""",
'p2':HEAD+"""He talks to the viewer the way you would grab a friend by the sleeve, quick and alive, moving his free hand. He says in French:
« Ce téléphone, c'est pas le mien. » (alarmed)
« C'est celui d'Alex. Il a disparu samedi. » (grave, he shakes his head slightly)
« Et dans ses contacts, y a quelqu'un qui ment. » (he taps the phone with a finger on "quelqu'un")
« C'est un jeu, sur iPhone. Et l'enquêteur, c'est toi. » (he relaxes, then points at the lens on "toi")
« Tu fouilles ses messages. Ses photos. T'écoutes ses vocaux. » (counting fast)
« Tu choisis ton suspect, tu poses la preuve… et là, il craque. » (he puts his palm flat on the table on "preuve", satisfied on "craque")
« Alors. T'accuses qui ? » (very close to the lens, still, challenging look)
« Conclude. C'est gratuit, sur iPhone. » (simple, a small half-smile)"""}
k=sys.argv[1]; fal.run("kling/v4.5-preview/image-to-video",dict(prompt=V[k],start_image_url=fal.uri('debut.jpg','image/jpeg'),duration=23,resolution="480p"),k,1.52)
