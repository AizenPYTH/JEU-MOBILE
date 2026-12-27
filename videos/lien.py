"""Status, link and error of the posts of one video: python3 lien.py homme"""
import sys,buf,pub
t=next(v['texte'] for v in pub.PLAN if v['id']==sys.argv[1])
for st in('sending','sent','scheduled','error'):
    r=buf.gql('query($i:PostsInput!){posts(first:50,input:$i){edges{node{channelService status dueAt externalLink error{message} text}}}}',{'i':{'organizationId':buf.ORG,'filter':{'status':[st]}}})
    for e in r['posts']['edges'] or []:
        n=e['node']
        if (n.pop('text') or '').startswith(t): print(n)
