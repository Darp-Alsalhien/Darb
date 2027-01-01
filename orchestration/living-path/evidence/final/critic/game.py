from lib import *
import datetime as dt,random,string,json
adm=login('admin.a'); tea=login('teacher.a1')
m=req('GET','/students/'+A['student.rich']['studentId'],adm)[1]['data']['mosqueId']
c0=req('GET','/circles/'+A['student.rich']['circleId'],adm)[1]['data']
sfx=''.join(random.choices(string.ascii_lowercase,k=5))
s,d=req('POST','/circles',adm,{'mosqueId':m,'teacherId':c0['teacherId'],'name':'Critic circle '+sfx,'level':'BEGINNER','type':'IN_PERSON','status':'ACTIVE','capacity':20,'startTime':'17:00','endTime':'18:00'})
print('circle',s,d.get('message')); cid=d['data']['id']
print('empty lb',req('GET',f'/journey/circle/{cid}/leaderboard',adm)[1]['data'])
pw='Crit!c-'+''.join(random.choices(string.ascii_letters+string.digits,k=12))
def mk(role,n,extra={}):
    body={'email':f'critic.{n}.{sfx}@livingpath.test','password':pw,'fullName':n+' Critic','role':role,**extra}
    s,d=req('POST','/auth/register',body=body); return s,d,body['email']
s,d,em=mk('STUDENT','kid'); print('register',s,d.get('message'))

def reg(role,n,name):
    body={'email':f'critic.{n}.{sfx}@livingpath.test','password':pw,'fullName':name,'role':role}
    s,d=req('POST','/auth/register',body=body); assert s==201,(s,d)
    tok=req('POST','/auth/login',body={'email':body['email'],'password':pw})[1]['data']['accessToken']
    me=req('GET','/users/me',tok)[1]['data']; return tok,me['id']
def today(): return dt.datetime.now(dt.timezone(dt.timedelta(hours=3))).date()
sup=login('superadmin'); meid=req('GET','/users/me',adm)[1]['data']['id']
kids=[]
for i,name in enumerate(['Omar Critic','Sami Critic','Idle Critic']):
    tok,uid=reg('STUDENT',f'k{i}',name)
    s,d=req('POST','/students',adm,{'userId':uid,'mosqueId':m,'fullName':name,'memorizedJuz':2}); assert s==201,(s,d); sid=d['data']['id']
    s,d=req('POST','/enrollments',adm,{'studentId':sid,'circleId':cid,'status':'ACTIVE','enrolledDate':str(today()),'approvedBy':meid}); assert s==201,(s,d)
    kids.append((tok,sid,d['data']['id']))
def J(k): 
    d=req('GET','/journey/student/'+k[1],k[0])[1]['data']; return (d['totalPoints'],d['currentStreak'],d['week']['points'],d['week']['sessionsAttended'],d['week']['sessionsScheduled'],d['memorizedJuz'])
def LB(k=0): 
    d=req('GET',f'/journey/circle/{cid}/leaderboard',kids[k][0])[1]['data']; return (d['participants'],[(e['rank'],e['displayName'],e['points']) for e in d['top']],d['me'],d['challenge'])
json.dump({'cid':cid,'m':m,'pw':pw,'sfx':sfx,'kids':[[k[1],k[2]] for k in kids]},open('state.json','w'))
k=kids[0]; tok,sid,eid=k
print('J fields: total,streak,weekPts,attended,scheduled,juz'); print('start',J(k))
base={'circleId':cid,'teacherId':c0['teacherId'],'surahNumber':1,'ayahFrom':1,'ayahTo':5,'sessionDate':str(today())}
s,d=req('POST','/memorization/me',tok,{**base,'studentId':sid,'grade':'EXCELLENT','tajweedScore':100}); print('self report w/ grade',s,d['data']['grade'],d['data']['selfReported'],d['data']['verified'],'->',J(k)); rid=d['data']['id']
print('student grades own PUT',req('PUT','/memorization/'+rid,tok,{'grade':'EXCELLENT'})[0],' staff POST as student',req('POST','/memorization',tok,base)[0],' juz PUT',req('PUT',f'/journey/student/{sid}/juz',tok,{'memorizedJuz':30})[0],' student PUT',req('PUT','/students/'+sid,tok,{'memorizedJuz':30})[0],' achievement',req('POST','/achievements',tok,{})[0],' goal',req('POST','/goals',tok,{})[0],' attendance',req('POST','/attendance',tok,{})[0])
# teacher marks attendance
def att(k,day,status,circle=cid):
    s,d=req('POST','/attendance',adm,{'enrollmentId':k[2],'circleId':circle,'sessionDate':str(day),'status':status,'recordedBy':meid}); return s,(d.get('data') or {}).get('id'),d.get('message')
mon=today()-dt.timedelta(days=today().weekday())
r=[att(k,mon,'PRESENT'),att(k,mon+dt.timedelta(1),'PRESENT'),att(k,mon+dt.timedelta(2),'ABSENT')]
print('att',[x[0] for x in r],J(k))
print('duplicate same day',att(k,mon,'PRESENT'))
absent=r[2][1]
print('student self-excuses own ABSENT',req('POST',f'/attendance/{absent}/excuse',tok,{'absenceReason':'SICK'})[0],J(k),'record:',{x:req('GET','/attendance/'+absent,tok)[1]['data'][x] for x in ('status','excuseSelfSubmitted')})
present=r[1][1]
print('student "excuses" a PRESENT record',req('POST',f'/attendance/{present}/excuse',tok,{'absenceReason':'SICK'})[0],J(k),{x:req('GET','/attendance/'+present,tok)[1]['data'][x] for x in ('status','excuseSelfSubmitted')})
# future-dated
print('future attendance +30d',att(k,today()+dt.timedelta(30),'PRESENT')[::2],J(k))
k1=kids[1]
print('k1 att',att(k1,mon,'PRESENT')[0],att(k1,mon+dt.timedelta(1),'PRESENT')[0])
print('LB',LB(1))
# goal reopen
s,d=req('POST','/goals',adm,{'studentId':k1[1],'circleId':cid,'title':'g','status':'IN_PROGRESS','dueDate':str(today()),'setBy':meid}); gid=d['data']['id']
for st in ['COMPLETED','IN_PROGRESS','COMPLETED']:
    req('PUT','/goals/'+gid,adm,{'status':st}); print('goal',st,J(k1))
print('LB after goal',LB(2))
