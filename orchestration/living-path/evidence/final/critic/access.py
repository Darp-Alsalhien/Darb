from lib import *
rich=A['student.rich'];mid=A['student.mid'];done=A['student.done']
cid=rich['circleId'];sid=rich['studentId']
s,d=req('GET','/journey/student/'+sid,login('student.rich'));print('own journey',s)
for p in ['parent.two']:
    for n,a in A.items():
        if a['studentId']:
            print(p,'->',n,req('GET','/journey/student/'+a['studentId'],login(p))[0])
ach=req('GET',f'/achievements/student/{sid}',login('student.rich'))[1]['data']['content']
att=req('GET',f'/attendance/student/{sid}',login('student.rich'))[1]['data']['content']
mem=req('GET',f'/memorization/student/{sid}',login('student.rich'))[1]['data']['content']
goals=req('GET',f'/goals/student/{sid}',login('student.rich'))[1]['data']['content']
enr=req('GET',f'/enrollments/student/{sid}',login('student.rich'))[1]['data']['content']
paths=[f'/journey/student/{sid}',f'/journey/circle/{cid}/leaderboard',f'/journey/circle/{cid}/leaderboard?studentId={sid}',f'/encouragements/student/{sid}',f'/achievements/student/{sid}',f'/attendance/student/{sid}',f'/memorization/student/{sid}',f'/goals/student/{sid}',f'/enrollments/student/{sid}',f'/students/{sid}',f'/memorization/circle/{cid}',f'/attendance/circle/{cid}',f'/circles/{cid}',f'/enrollments',f'/students']
for label,l in [('achievement',ach),('attendance',att),('memorization',mem),('goal',goals),('enrollment',enr)]:
    if l: paths.append(f"/{ {'achievement':'achievements','attendance':'attendance','memorization':'memorization','goal':'goals','enrollment':'enrollments'}[label]}/{l[0]['id']}")
    else: print('no',label)
m=req('GET','/students/'+sid,login('student.rich'))[1]['data']['mosqueId']
paths.append('/achievements/mosque/'+m)
who=['student.mid','student.done','student.nocircle','parent.none','teacher.b','admin.b',None]
for p in paths:
    print(p.replace(sid,'{rich}').replace(cid,'{circle}').replace(m,'{mosqueA}')[:60].ljust(60),' '.join(f"{(w or 'anon')}={req('GET',p,login(w) if w else None)[0]}" for w in who))
