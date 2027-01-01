from lib import *
import json,concurrent.futures as cf
st=json.load(open('state.json'));adm=login('admin.a')
def lg(e): return req('POST','/auth/login',body={'email':e,'password':st['pw']})[1]['data']['accessToken']
kid=lg(f"critic.k0.{st['sfx']}@livingpath.test");sid,eid=st['kids'][0]
me=req('GET','/students/'+sid,kid)[1]['data'];print('student sees own parentInviteCode:',bool(me.get('parentInviteCode')))
body={'email':f"critic.par.{st['sfx']}@livingpath.test",'password':st['pw'],'fullName':'Par Critic','role':'PARENT'}
print('register',req('POST','/auth/register',body=body)[0]);p=lg(body['email'])
print('join with code',req('POST','/parent-students/join',p,{'inviteCode':me.get('parentInviteCode'),'relationship':'Father'})[0])
with cf.ThreadPoolExecutor(12) as ex: r=list(ex.map(lambda i:req('POST','/encouragements',p,{'studentId':sid,'code':'PROUD'})[0],range(12)))
print('12 parallel encouragements',sorted(r))
print('other child',req('POST','/encouragements',p,{'studentId':A['student.rich']['studentId'],'code':'PROUD'})[0],' student posts',req('POST','/encouragements',kid,{'studentId':sid,'code':'PROUD'})[0])
