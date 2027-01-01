from lib import *
import json,datetime as dt
st=json.load(open('state.json'));r=json.load(open('r2.json'));adm=login('admin.a')
def lg(e): return req('POST','/auth/login',body={'email':e,'password':st['pw']})[1]['data']['accessToken']
kid=lg(f"critic.k1.{st['sfx']}@livingpath.test");par=lg(r['par']);a=r['a']
def show(): d=req('GET','/attendance/'+a,adm)[1]['data'];return (d['status'],d['excuseSelfSubmitted'],d.get('absenceReason'),d.get('excuseDocumentUrl'))
def ex(n,t,b):
    s,d=req('POST',f'/attendance/{a}/excuse',t,b);print(n,s,d.get('message'),show())
req('PUT','/attendance/'+a,adm,{'status':'ABSENT'});print('reset',show())
ex('parent',par,{'absenceReason':'SICK','excuseDocumentUrl':'https://example.org/parent-note'})
ex('student',kid,{'absenceReason':'TRAVEL','excuseDocumentUrl':'https://example.org/child-replaced'})
ex('parent edit',par,{'absenceReason':'FAMILY'})
req('PUT','/attendance/'+a,adm,{'status':'ABSENT'});ex('student first',kid,{'absenceReason':'SICK'});ex('student again',kid,{'absenceReason':'TRAVEL'});ex('parent amends',par,{'absenceReason':'FAMILY'})
