"""Publishing: `prepare` checks everything with private drafts, `queue` schedules, `state` shows. Nothing goes out before the app is on the App Store."""
import sys,json,functools,datetime as D,urllib.request
from zoneinfo import ZoneInfo
import buf
P=ZoneInfo('Europe/Paris'); PLAN=json.load(open('plan.json'))
CH={c['service']:c['id'] for c in buf.gql('query($i:ChannelsInput!){channels(input:$i){id service type isDisconnected name}}',{'i':{'organizationId':buf.ORG}})['channels'] if not c['isDisconnected']}
def online():
    d=json.load(urllib.request.urlopen('https://itunes.apple.com/lookup?id=6815301974&country=fr',timeout=30)); return d['results'][0]['trackViewUrl'].split('?')[0] if d['resultCount'] else None
def words(v,s,link):
    own=[x for x in v['tags'].split() if x not in('#jeumobile','#enquete')][:2]
    return v['texte']+"\n\n🔎 JEU DISPO sur l'App Store : CONCLUDE\nGratuit, uniquement sur iPhone. "+('Tape' if v.get('tu') else 'Tapez')+" « conclude » dans l'App Store.\nHistoire fictive, tirée du jeu.\n\n"+' '.join(['#jeumobile','#jeuiphone','#enquete']+own)+(' #shorts' if s=='youtube' else '')
def inp(v,s,due=None,draft=False,link=None):
    m={'tiktok':{'tiktok':{'isAiGenerated':True,'isBrandedContent':False,'isBrandOrganic':True}},'instagram':{'instagram':{'type':'reel','shouldShareToFeed':True,'isAiGenerated':True}},'youtube':{'youtube':{'title':v['titre'],'categoryId':'20','privacy':'public','madeForKids':False,'notifySubscribers':True,'isAiGenerated':True}}}[s]
    vid={'id':asset(v)}; 
    if s!='youtube': vid['metadata']={'thumbnailOffset':int(v['image']*1000)}
    d={'channelId':CH[s],'text':words(v,s,link),'schedulingType':'automatic','mode':'customScheduled' if due else 'addToQueue','needsApproval':False,'assets':[{'video':vid}],'metadata':m,'aiAssisted':True}
    if due: d['dueAt']=due.astimezone(D.timezone.utc).strftime('%Y-%m-%dT%H:%M:%S.000Z')
    if draft: d['saveToDraft']=True
    return d
@functools.lru_cache(None)
def ideas():
    """The finished videos, kept in Buffer as private ideas: title = id, media = the file."""
    e=buf.gql('query($i:IdeasInput!){ideas(first:100,input:$i){edges{node{id content{title media{assetId}}}}}}',{'i':{'organizationId':buf.ORG}})['ideas']['edges']
    return {x['node']['content']['title']:x['node']['content']['media'][0]['assetId'] for x in e if x['node']['content']['media']}
def name(v): return v['id']+v.get('v','')   # an idea can't be replaced: a new version gets a new title, « 01_heure v2 »
def asset(v): return ideas()[name(v)]
def keep(v):
    if name(v) in ideas(): print(name(v),'déjà gardée'); return
    a=buf.upload(v['fichier']); assert a['status']=='ready',a
    r=buf.gql('mutation($i:CreateIdeaInput!){createIdea(input:$i){__typename ...on Idea{id} ...on MutationError{message}}}',{'i':{'organizationId':buf.ORG,'content':{'title':name(v),'text':f"{v['titre']}\n\n{v['texte']}\n\n{v['tags']}",'aiAssisted':True,'media':[{'id':a['id'],'type':'video'}]}}})['createIdea']; print(v['id'],a['video']['durationMs'],r)
def done():
    """What is already waiting or published, read from Buffer itself: {video/network: due}."""
    o={}
    for st in('scheduled','sending','sent','error'):
        c=None
        while True:
            r=buf.gql('query($i:PostsInput!,$a:String){posts(first:100,after:$a,input:$i){pageInfo{hasNextPage endCursor} edges{node{channelService dueAt sentAt text}}}}',{'a':c,'i':{'organizationId':buf.ORG,'filter':{'status':[st]}}})['posts']
            for e in r['edges'] or []:
                n=e['node']; v=next((v['id'] for v in PLAN if (n['text'] or '').startswith(v['texte'])),None)
                if v: o[v+'/'+n['channelService']]=(st,D.datetime.fromisoformat((n['dueAt'] or n['sentAt']).replace('Z','+00:00')).astimezone(P))
            if not r['pageInfo']['hasNextPage']: break
            c=r['pageInfo']['endCursor']
    return o
def create(i):
    return buf.gql('mutation($i:CreatePostInput!){createPost(input:$i){__typename ...on PostActionSuccess{post{id status dueAt channelService text}} ...on MutationError{message}}}',{'i':i})['createPost']
HOURS={'instagram':(8,19),'tiktok':(19,),'youtube':()}
# TikTok again since 01/01/2027, asked by the developer: one a day, in the evening. A riddle always goes out before the video that gives its answer.
ORDER={'tiktok':'07_glacons 05_miroir 03_neige 36_avis 04_bastien 22_maison 06_raphael 09_carnet 10_kevin 11_rome 12_karim 16_lune 18_violon 20_montreal 13_julie 14_sarah 24_dentiste 15_etage 26_gateau 08_maman'.split()}
def plan(s): return [v for i in ORDER[s] for v in PLAN if v['id']==i] if s in ORDER else PLAN
# YouTube: one post per 24 h through Buffer, so each one 24 h 03 after the last.
def slots(first,n,hours=(8,19)):
    """Paris time."""
    d=first.astimezone(P).date(); o=[]
    while len(o)<n:
        for h in hours:
            t=D.datetime(d.year,d.month,d.day,h,0,tzinfo=P)
            if t>first+D.timedelta(minutes=10) and len(o)<n: o.append(t)
        d+=D.timedelta(days=1)
    return o
def when(s,now,last,n):
    if HOURS[s]: return slots(max(now,(last or now)+D.timedelta(minutes=1)),n,HOURS[s])
    f=last+D.timedelta(hours=24,minutes=3) if last else now+D.timedelta(minutes=5); f=max(f,now+D.timedelta(minutes=5)); return [f+k*D.timedelta(hours=24,minutes=3) for k in range(n)]
def queue(per=10):
    """Each network follows the plan in order, on its own calendar."""
    link=online()
    if not link: raise SystemExit("L'app n'est pas sur l'App Store : rien n'est programmé.")
    now=D.datetime.now(P); O=done()
    for s in HOURS:
        mine={k.split('/')[0]:x for k,x in O.items() if k.endswith('/'+s)}; last=max([d for _,d in mine.values()] or [now])
        todo=[v for v in plan(s) if v['id'] not in mine and s not in v.get('sauf',[])][:max(0,per-sum(st=='scheduled' for st,_ in mine.values()))]
        miss=[v for v in todo if name(v) not in ideas()]
        if miss: raise SystemExit(f"{[name(v) for v in miss]} n'est pas dans Buffer")
        for v,due in zip(todo,when(s,now,last if mine else None,len(todo))):
            r=create(inp(v,s,due,link=link)); print(v['id'],s,due.strftime('%d/%m %H:%M') if r['__typename']=='PostActionSuccess' else f'ÉCHEC {r}')
if __name__=='__main__':
    c=sys.argv[1]
    if c=='online': print(online())
    if c=='channels': print(CH)
    if c=='draft':   # a private draft on each account, looked at, then deleted
        v=next(x for x in PLAN if x['id']==sys.argv[2])
        for s in('tiktok','instagram','youtube'):
            r=create(inp(v,s,D.datetime.now(P)+D.timedelta(days=20),True)); print(s,r['__typename'],{k:x for k,x in (r.get('post') or r).items() if k!='text'})
            if r.get('post'): print('   supprimé :',buf.gql('mutation($i:DeletePostInput!){deletePost(input:$i){__typename}}',{'i':{'id':r['post']['id']}})['deletePost'])
    if c=='queue': queue()
    if c=='state':
        for k,(st,d) in sorted(done().items(),key=lambda x:x[1][1]): print(d.strftime('%d/%m %H:%M'),k,st)
        print(sorted(ideas()))
    if c=='keep':
        for v in PLAN:
            if len(sys.argv)<3 or v['id'] in sys.argv[2:]: keep(v)
