"""After the release: failures, figures, comments, answers. `etat` | `commentaires` | `repondre <id> <texte>`"""
import sys,json,os,buf
O=buf.ORG
def posts(status):
    q='query($i:PostsInput!){posts(first:60,input:$i){edges{node{id status dueAt sentAt channelService externalLink text error{message rawError} metrics{type value} metricsUpdatedAt}}}}'
    return [e['node'] for e in buf.gql(q,{'i':{'organizationId':O,'filter':{'status':status}}})['posts']['edges'] or []]
def inbox():
    q='query($i:EngagementInboxByChannelIdsInput!){engagementInboxByChannelIds(first:60,input:$i){edges{node{id serviceType status isOwnEngagement publishedAt text publicUrl parentId author{username}}}}}'
    return [e['node'] for e in buf.gql(q,{'i':{'organizationId':O,'engagementType':'comment'}})['engagementInboxByChannelIds']['edges']]
c=sys.argv[1]
if c=='etat':
    for s in('error','scheduled','sent'):
        P=posts([s]); print(f'== {s} : {len(P)}')
        for p in P: print(p['channelService'],p['sentAt'] or p['dueAt'],p['text'][:50].replace('\n',' '),p['externalLink'] or '',p['error'] or '',{m['type']:m['value'] for m in p['metrics'] or [] if m['value']})
if c=='commentaires':
    for e in inbox():
        if not e['isOwnEngagement'] and e['status']=='unreplied': print(json.dumps(e,ensure_ascii=False))
if c=='repondre':
    R='reponses.json'; done=json.load(open(R)) if os.path.exists(R) else {}
    if sys.argv[2] in done: raise SystemExit('déjà répondu')
    assert len(sys.argv[3])<=150
    r=buf.gql('mutation($i:ReplyToEngagementInput!){replyToEngagement(input:$i){__typename ...on ReplyToEngagementSuccess{engagement{id}} ...on MutationError{message}}}',{'i':{'engagementId':sys.argv[2],'engagementType':'comment','text':sys.argv[3]}})['replyToEngagement']; print(r)
    if r['__typename']=='ReplyToEngagementSuccess': done[sys.argv[2]]=sys.argv[3]; json.dump(done,open(R,'w'),ensure_ascii=False,indent=1)
