import json,urllib.request,urllib.error
B='http://localhost:18089/api/v1'
R='/var/lib/t3-code/worktrees/Darb/t3-1b34d669-bce13f12653a3d62'
A={a['email'].split('@')[0]:a for a in json.load(open(R+'/orchestration/living-path/stack/accounts.json'))}
def req(m,p,tok=None,body=None,h=None):
    r=urllib.request.Request(B+p,method=m,data=None if body is None else json.dumps(body).encode(),headers={'Content-Type':'application/json',**({'Authorization':'Bearer '+tok} if tok else {}),**(h or {})})
    try:
        with urllib.request.urlopen(r,timeout=20) as x: return x.status,json.loads(x.read() or b'{}')
    except urllib.error.HTTPError as e:
        try: return e.code,json.loads(e.read())
        except Exception: return e.code,{}
T={}
def login(n):
    if n not in T:
        s,d=req('POST','/auth/login',body={'email':A[n]['email'],'password':A[n]['password']})
        T[n]=d['data']['accessToken']
    return T[n]
