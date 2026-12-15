import copy, importlib.util, pathlib, tempfile, unittest, sys
ROOT=pathlib.Path(__file__).resolve().parents[1]
sys.path.insert(0,str(ROOT/'tools'))
import prepare_r03 as P
class TestR03(unittest.TestCase):
    def test_original_data(self):
        m,r,i,a=P.load_specs();self.assertEqual(len(m['models']),121);self.assertEqual(sum(len(s['colliders']) for s in m['models'].values()),581);self.assertEqual(len(r),18);self.assertNotIn('BR008_DISTRICT',r)
    def test_catalog(self):
        q=P.catalog();self.assertEqual(len(q),100);self.assertEqual({x['id']:(x['xp'],x['credits']) for x in q if x['id'] in P.LEGACY},P.LEGACY);self.assertEqual(sum(x['credits'] for x in q if x['id'] in P.LEGACY),60)
    def test_registry_fails_closed(self):
        _,r,i,_=P.load_specs()
        with self.assertRaisesRegex(P.Blocked,'BLOCKED_ART_IMPORT'):P.validate_registry({'owner':P.OWNER,'models':{}},r,i)
        with self.assertRaisesRegex(P.Blocked,'BLOCKED_ART_IMPORT'):P.validate_registry({'owner':'0','models':{}},r,i)
    def test_registry_missing_perms(self):
        _,r,i,_=P.load_specs();reg={'owner':P.OWNER,'models':{k:{'source_sha256':i[k]['sha256'],'studio_status':'LOAD_VERIFIED','moderation':'Approved','permission':'VERIFIED','mesh_ids':['123'],'evidence':'SYNTHETIC UNIT TEST ONLY'} for k in r}}
        self.assertIs(P.validate_registry(reg,r,i),reg)
        for field,bad in [('permission','UNKNOWN'),('source_sha256','bad'),('mesh_ids',[]),('moderation','Reviewing'),('evidence','')]:
            broken=copy.deepcopy(reg);broken['models'][next(iter(r))][field]=bad
            with self.assertRaises(P.Blocked):P.validate_registry(broken,r,i)
    def test_quest_ui_does_not_grant(self):
        s=(ROOT/'src/client/MissionsR03.client.luau').read_text();self.assertNotIn('FireServer',s);self.assertNotIn('OnServerEvent',s);self.assertIn('if english[q.id]',s)
    def test_loader_gate(self):
        s=(ROOT/'src/server/ArtLoaderR03.luau').read_text();self.assertIn('BLOCKED_ART_IMPORT',s);self.assertIn('count==121 and colliders==581',s);self.assertIn('meshes==1052',s);self.assertNotIn('InsertService',s);self.assertNotIn('LoadAsset',s);self.assertIn('if not ok then root:Destroy()',s)
    def test_base_recovery_package(self):
        with tempfile.TemporaryDirectory() as tmp:
            m=P.load_alpha03_patch(pathlib.Path(tmp));self.assertEqual(len((pathlib.Path(tmp)/'hashes.txt').read_text().splitlines()),44);self.assertEqual(len(m.REWARDS),6)
    def test_strict_anchor(self):
        self.assertEqual(P.change('abc','b','B'),'aBc')
        for s in ('xyz','bb'):
            with self.assertRaises(P.Blocked):P.change(s,'b','B')
    def test_glb_corruption_rejected(self):
        with self.assertRaises(P.Blocked):P.verify_glb(b'bad',{'sha256':P.sha(b'bad')})
    def test_registry_gate_before_file_access(self):
        with tempfile.TemporaryDirectory() as tmp:
            d=pathlib.Path(tmp);reg=d/'r.json';reg.write_text('{"owner":"12185514645","models":{}}')
            out=d/'new.rbxlx'
            with self.assertRaisesRegex(P.Blocked,'BLOCKED_ART_IMPORT'):P.build(d/'a.rbxlx',d/'b.rbxlx',reg,out)
            self.assertFalse(out.exists())
if __name__=='__main__':unittest.main(verbosity=2)
