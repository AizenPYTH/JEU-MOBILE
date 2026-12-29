"""Puts one video first on a network: every waiting post takes the slot of the next one, then the video goes out now or in the freed slot.
python3 devant.py homme instagram now | python3 devant.py homme youtube slot | … slot1 (leaves the next one where it is)"""
import sys,datetime as D,buf,pub
vid,s,how=sys.argv[1:4]; v=next(x for x in pub.PLAN if x['id']==vid)
if vid+'/'+s in pub.done(): raise SystemExit('déjà là : rien à faire')
F='%Y-%m-%dT%H:%M:%S.000Z'; iso=lambda x:D.datetime.fromisoformat(x.replace('Z','+00:00'))
r=buf.gql('query($i:PostsInput!){posts(first:100,input:$i){edges{node{id channelService dueAt text}}}}',{'i':{'organizationId':buf.ORG,'filter':{'status':['scheduled']}}})
w=sorted([e['node'] for e in r['posts']['edges'] if e['node']['channelService']==s],key=lambda x:x['dueAt']); due=[iso(x['dueAt']) for x in w]
K=int(how[4:] or 0) if how.startswith('slot') else 0   # slot1 = after the next one, slot2 = after the next two
full=len(w)>=10; w,due=w[K:],due[K:]
E='mutation($i:EditPostInput!){editPost(input:$i){__typename ...on MutationError{message}}}'
if full:   # Buffer's free limit: the last one leaves, pub.py queue puts it back when there is room
    x=w.pop(); d=due[-1]; print('retirée, reviendra par queue :',x['dueAt'],x['text'][:40],buf.gql('mutation($i:DeletePostInput!){deletePost(input:$i){__typename}}',{'i':{'id':x['id']}}))
slots=due if len(due)>len(w) else due+[due[-1]+D.timedelta(hours=24 if s=='youtube' else 12,minutes=3 if s=='youtube' else 0)]
for k in reversed(range(len(w))):
    print(w[k]['text'][:30],slots[k+1],buf.gql(E,{'i':{'id':w[k]['id'],'dueAt':slots[k+1].strftime(F),'mode':'customScheduled','schedulingType':'automatic'}})['editPost'])
i=pub.inp(v,s,None if how=='now' else slots[0])
if how=='now': i['mode']='shareNow'
r=pub.create(i); print(r)
