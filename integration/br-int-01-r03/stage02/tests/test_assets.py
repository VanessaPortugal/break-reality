import sys, pathlib, json,tempfile,unittest
ROOT=pathlib.Path(__file__).resolve().parents[1];sys.path.insert(0,str(ROOT/'tools'));import asset_batch as A
class Fake:
    def __init__(self,rows):self.rows=rows;self.posts=0
    def inventory(self):return list(self.rows)
    def get(self,id):return self.rows[id]
    def call(self,*a,**kw):self.posts+=1;raise AssertionError('POST not expected')
class T(unittest.TestCase):
    def setUp(self):self.tmp=tempfile.TemporaryDirectory();self.p=pathlib.Path(self.tmp.name);self.known=A.read(ROOT/'art/known_asset_ids.json')
    def tearDown(self):self.tmp.cleanup()
    def test_historical(self):
        self.assertEqual(len(self.known['assets']),13);self.assertEqual(len(self.known['required']),18);self.assertTrue(all(x['match'] is None for x in self.known['required'].values()))
    def test_metadata_match_needs_owner_hash_revision_moderation(self):
        n,v=next(iter(self.known['required'].items()));r=dict(id='123',owner=A.OWNER,type='Model',name=n,description='BR-INT-01 SHA256 '+v['sha256'],revision='1',moderation='Approved');self.assertTrue(A.evidence_match(r,n,v['sha256']))
        for k,bad in [('owner','999'),('revision',''),('moderation','Reviewing'),('description','###'),('type','Image')]:self.assertFalse(A.evidence_match({**r,k:bad},n,v['sha256']))
    def test_unknown_is_not_absent(self):
        c=Fake({});A.audit(c,self.p/'audit.json');a=A.read(self.p/'audit.json');self.assertFalse(a['inventory_complete']);self.assertTrue(all(x['status']=='NEEDS_MANUAL_RECONCILIATION' for x in a['required'].values()));self.assertEqual(c.posts,0)
    def test_incomplete_scan_no_plan(self):
        A.write_new(self.p/'a',{'owner':A.OWNER,'inventory_complete':False,'errors':['403']});A.write_new(self.p/'r',{})
        with self.assertRaises(ValueError):A.plan(self.p/'a',self.p/'r',self.p,self.p/'out')
        self.assertFalse((self.p/'out').exists())
    def test_no_authorization_no_post(self):
        A.write_new(self.p/'p',{'owner':A.OWNER,'cost_limit':0,'status':'AWAITING_EXPLICIT_UPLOAD_AUTHORIZATION','items':[{'name':'x'}]});A.write_new(self.p/'a',{})
        c=Fake({});with_error=False
        try:A.submit(c,self.p/'p',self.p/'a',self.p/'j')
        except ValueError:with_error=True
        self.assertTrue(with_error);self.assertEqual(c.posts,0);self.assertFalse((self.p/'j').exists())
    def test_file_no_overwrite(self):
        A.write_new(self.p/'f',{'a':1});self.assertRaises(FileExistsError,A.write_new,self.p/'f',{'a':2});self.assertEqual(A.read(self.p/'f'),{'a':1})
if __name__=='__main__':unittest.main(verbosity=2)
