#!/usr/bin/env python3
"""Local Open Cloud audit and consent-gated batch import. No secret in argv, files or logs.
No write on audit/plan; submit requires a separate exact plan authorization. No retry of POST.
The tool never treats absence in a list as proof that a model does not exist.
"""
import argparse, datetime as dt, getpass, hashlib, json, pathlib as P, re, time, urllib.request as U, urllib.parse as Q, urllib.error as E, uuid, os
ROOT=P.Path(__file__).resolve().parents[1]; OWNER='12185514645'; API='https://apis.roblox.com'
def read(p):return json.loads(P.Path(p).read_text())
def sha(p):return hashlib.sha256(P.Path(p).read_bytes()).hexdigest()
def now():return dt.datetime.now(dt.timezone.utc).isoformat()
def write_new(p,v):
    with P.Path(p).open('x',encoding='utf8') as f:json.dump(v,f,indent=2);f.write('\n');f.flush();os.fsync(f.fileno())
def require(x,msg):
    if not x:raise ValueError(msg)
class NoRedirect(U.HTTPRedirectHandler):
    def redirect_request(self,*args,**kwargs):return None
class Client:
    def __init__(self,key):self.key=key;self.opener=U.build_opener(NoRedirect())
    def call(self,path,body=None,ct=None):
        require(path.startswith('/') and not path.startswith('//'),'Invalid endpoint')
        h={'x-api-key':self.key,'Accept':'application/json'}
        if ct:h['Content-Type']=ct
        req=U.Request(API+path,data=body,headers=h,method='POST' if body is not None else 'GET')
        try:
            with self.opener.open(req,timeout=45) as r: return json.loads(r.read(16*1024*1024))
        except E.HTTPError as e:raise RuntimeError('Open Cloud HTTP '+str(e.code)+'; stopped, no automatic retry') from None
        finally:time.sleep(.4)
    def get(self,aid):
        require(re.fullmatch(r'[1-9][0-9]*',str(aid)),'Invalid asset ID');return self.call('/assets/v1/assets/'+str(aid))
    def inventory(self):
        ids=set();token='';seen=set()
        for _ in range(500):
            q={'filter':'inventoryItemAssetTypes=MODEL','maxPageSize':100}
            if token:q['pageToken']=token
            r=self.call('/cloud/v2/users/'+OWNER+'/inventory-items?'+Q.urlencode(q));items=r.get('inventoryItems',[])
            require(isinstance(items,list),'Inventory schema changed')
            for item in items:
                d=item.get('assetDetails',{});aid=str(d.get('assetId',''))
                require(re.fullmatch(r'[1-9][0-9]*',aid),'Unexpected inventory item');ids.add(aid)
            token=r.get('nextPageToken','')
            if not token:return sorted(ids,key=int)
            require(token not in seen,'Pagination loop');seen.add(token)
        raise ValueError('Inventory page limit reached; incomplete')
def meta(m):
    creator=m.get('creationContext',{}).get('creator',{})
    return {'id':str(m.get('assetId','')),'owner':str(creator.get('userId','')),'type':m.get('assetType'),'name':m.get('displayName'),'description':m.get('description'),'revision':str(m.get('revisionId','')),'moderation':m.get('moderationResult',{}).get('moderationState','Unknown')}
def evidence_match(row,asset,expected):
    # Exact source hash marker and name are provenance candidates, never proof of mesh/permission.
    return row['owner']==OWNER and str(row['type']).lower()=='model' and row['name']==asset and row['description']=='BR-INT-01 SHA256 '+expected and row['moderation']=='Approved' and bool(re.fullmatch(r'[1-9][0-9]*',row['revision']))
def audit(c,out):
    known=read(ROOT/'art/known_asset_ids.json');rows=[];errors=[]
    try:ids=c.inventory();complete=True
    except Exception as e:ids=[];complete=False;errors.append(str(e))
    ids=sorted(set(ids)|{v['id'] for v in known['assets'].values()},key=int)
    for aid in ids:
        try:
            r=meta(c.get(aid));require(r['id']==aid,'Metadata ID mismatch');rows.append(r)
        except Exception as e:errors.append(aid+': '+str(e));complete=False
    required={}
    for name,v in known['required'].items():
        matches=[r['id'] for r in rows if evidence_match(r,name,v['sha256'])]
        candidates=[r['id'] for r in rows if r['owner']==OWNER and (r['name']==name or v['sha256'] in (r['description'] or ''))]
        required[name]={'sha256':v['sha256'],'candidate_ids':candidates,'hash_name_matches':matches,'status':'CANDIDATE_NEEDS_TEMPLATE_LOAD' if matches else 'NEEDS_MANUAL_RECONCILIATION'}
    write_new(out,{'owner':OWNER,'time':now(),'inventory_complete':complete,'metadata':rows,'required':required,'errors':errors,'uploads':0})
def plan(audit_file,review_file,glb_dir,out):
    a=read(audit_file);review=read(review_file);require(a['owner']==OWNER and a['inventory_complete'] and not a['errors'],'Incomplete account audit')
    require(review['audit_sha256']==sha(audit_file) and review['owner']==OWNER,'Review does not match audit')
    require(review.get('quota_status')=='MODEL_UPLOAD_QUOTA_NOT_EXPOSED' and review.get('expected_price_robux')==0,'Require documented quota status and zero-price guard')
    require(set(review['decisions'])==set(a['required']),'Review must cover all required assets')
    items=[]
    for n,v in sorted(a['required'].items()):
        d=review['decisions'][n];require(d.get('decision') in {'REUSE','ABSENT_CONFIRMED'},'Unresolved model '+n)
        require(isinstance(d.get('evidence'),str) and len(d['evidence'].strip())>=20,'Missing Creator Dashboard/local history evidence '+n)
        if d['decision']=='REUSE':
            require(d.get('asset_id') in v['candidate_ids'] or d.get('asset_id') in v['hash_name_matches'],'Reuse ID not seen in audit '+n);continue
        require(not v['candidate_ids'] and not v['hash_name_matches'],'Candidate exists; reconcile before upload '+n)
        path=P.Path(glb_dir)/(n+'.glb');require(sha(path)==v['sha256'],'GLB hash mismatch '+n)
        items.append({'name':n,'sha256':v['sha256'],'file':os.path.relpath(path.resolve(),P.Path(out).resolve().parent)})
    write_new(out,{'schema':1,'owner':OWNER,'created_at':now(),'audit_sha256':sha(audit_file),'review_sha256':sha(review_file),'items':items,'cost_limit':0,'expected_price_robux':0,'quota_status':review['quota_status'],'status':'AWAITING_EXPLICIT_UPLOAD_AUTHORIZATION'})
def submit(c,plan_file,auth_file,journal):
    p=read(plan_file);a=read(auth_file);require(p['owner']==OWNER and p['cost_limit']==0 and p.get('expected_price_robux')==0 and p.get('quota_status')=='MODEL_UPLOAD_QUOTA_NOT_EXPOSED' and p['status']=='AWAITING_EXPLICIT_UPLOAD_AUTHORIZATION','Invalid plan')
    require(a=={'owner':OWNER,'plan_sha256':sha(plan_file),'authorize_new_model_uploads':True,'max_uploads':len(p['items']),'cost_limit':0},'Authorization must match exact plan and count')
    require(0<len(p['items'])<=18 and len({x['name'] for x in p['items']})==len(p['items']),'Invalid batch size')
    expected=read(ROOT/'art/known_asset_ids.json')['required']
    def model_file(x):
        return P.Path(plan_file).resolve().parent / x['file']
    for x in p['items']:
        require(x['name'] in expected and x['sha256']==expected[x['name']]['sha256'] and sha(model_file(x))==x['sha256'],'Unapproved file/hash')
    # Re-scan immediately before POST, including all metadata. No silent repeat.
    for aid in c.inventory():
        r=meta(c.get(aid))
        for x in p['items']:
            require(r['owner']!=OWNER or (r['name']!=x['name'] and x['sha256'] not in (r['description'] or '')),'Possible duplicate found; rerun audit')
    # Exclusive journal: ambiguous transmission never repeated automatically.
    with P.Path(journal).open('x',encoding='utf8') as f:
        def log(v):f.write(json.dumps(v)+'\n');f.flush();os.fsync(f.fileno())
        log({'plan_sha256':sha(plan_file),'time':now(),'status':'START','owner':OWNER})
        for x in p['items']:
            raw=model_file(x).read_bytes();require(hashlib.sha256(raw).hexdigest()==x['sha256'],'File changed')
            boundary='BR'+uuid.uuid4().hex
            request={'assetType':'Model','displayName':x['name'],'description':'BR-INT-01 SHA256 '+x['sha256'],'creationContext':{'creator':{'userId':OWNER},'expectedPrice':0}}
            head=(f'--{boundary}\r\nContent-Disposition: form-data; name="request"\r\nContent-Type: application/json\r\n\r\n'+json.dumps(request)+f'\r\n--{boundary}\r\nContent-Disposition: form-data; name="fileContent"; filename="{x["name"]}.glb"\r\nContent-Type: model/gltf-binary\r\n\r\n').encode()
            log({'name':x['name'],'sha256':x['sha256'],'status':'SUBMITTING_DO_NOT_RETRY','time':now()})
            result=c.call('/assets/v1/assets',head+raw+f'\r\n--{boundary}--\r\n'.encode(),'multipart/form-data; boundary='+boundary)
            path=result.get('path','');require(re.fullmatch(r'operations/[a-zA-Z0-9_-]+',path),'Missing operation receipt; stop and reconcile')
            log({'name':x['name'],'status':'SUBMITTED','operation':path,'time':now()})
            # Poll read-only, stop on pending/error rather than repeat POST.
            for _ in range(30):
                op=c.call('/assets/v1/'+path)
                if op.get('done'):
                    require(not op.get('error') and op.get('path')==path,'Operation error or mismatch');aid=str(op.get('response',{}).get('assetId',''));require(re.fullmatch(r'[1-9][0-9]*',aid),'Asset ID missing');log({'name':x['name'],'status':'CREATED_METADATA_PENDING','id':aid,'operation':path,'time':now()});break
                time.sleep(3)
            else:raise RuntimeError('Operation pending; stop and reconcile journal')
        log({'status':'BATCH_SUBMITTED_NOT_LOAD_VERIFIED','time':now()})
def main():
    p=argparse.ArgumentParser();s=p.add_subparsers(dest='cmd',required=True)
    a=s.add_parser('audit');a.add_argument('output')
    a=s.add_parser('plan');[a.add_argument(x) for x in ('audit','review','glb_dir','output')]
    a=s.add_parser('submit');[a.add_argument(x) for x in ('plan','authorization','journal')]
    args=p.parse_args()
    try:
        if args.cmd=='plan':plan(args.audit,args.review,args.glb_dir,args.output)
        elif args.cmd=='audit':audit(Client(getpass.getpass('Roblox Open Cloud key (local only): ')),args.output)
        else:
            # Do not prompt key or make any calls if exact approval absent.
            plan_data=read(args.plan);auth=read(args.authorization)
            require(auth=={'owner':OWNER,'plan_sha256':sha(args.plan),'authorize_new_model_uploads':True,'max_uploads':len(plan_data['items']),'cost_limit':0},'Missing exact authorization')
            require(not P.Path(args.journal).exists(),'Journal exists; never resubmit automatically')
            require(input('Type AUTHORIZED ZERO COST MODEL IMPORT to proceed: ')=='AUTHORIZED ZERO COST MODEL IMPORT','Cancelled')
            submit(Client(getpass.getpass('Roblox Open Cloud key (local only): ')),args.plan,args.authorization,args.journal)
    except (OSError,ValueError,RuntimeError,KeyError,TypeError) as e:print('BLOCKED:',e);return 2
    return 0
if __name__=='__main__':raise SystemExit(main())
