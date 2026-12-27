"""Moves every waiting post of one network by N days: python3 pause.py tiktok 3"""
import sys,datetime as D,buf
s,n=sys.argv[1],int(sys.argv[2])
Q='query($i:PostsInput!){posts(first:100,input:$i){edges{node{id status channelService dueAt text assets{__typename} metadata{__typename ...on TiktokPostMetadata{isAiGenerated isBrandOrganic isBrandedContent}}}}}}'
def waiting():
    r=buf.gql(Q,{'i':{'organizationId':buf.ORG,'filter':{'status':['scheduled']}}})
    return sorted([e['node'] for e in r['posts']['edges'] if e['node']['channelService']==s],key=lambda x:x['dueAt'],reverse=True)
old=waiting()
if len(sys.argv)>3: old=old[:int(sys.argv[3])]
for p in old:
    due=(D.datetime.fromisoformat(p['dueAt'].replace('Z','+00:00'))+D.timedelta(days=n)).strftime('%Y-%m-%dT%H:%M:%S.000Z')
    r=buf.gql('mutation($i:EditPostInput!){editPost(input:$i){__typename ...on PostActionSuccess{post{id status dueAt}} ...on MutationError{message}}}',{'i':{'id':p['id'],'dueAt':due,'mode':'customScheduled','schedulingType':'automatic'}})['editPost']
    print(p['dueAt'][:16],'->',r)
print(); [print(p['dueAt'],p['status'],p['metadata'],len(p['assets']),p['text'][:35]) for p in reversed(waiting())]
