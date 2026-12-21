"""Run with python -m unittest test_face_import from code_experment."""
import tempfile, unittest, json, subprocess, sys
from pathlib import Path
from PIL import Image
from face_import import process, apply

class TestFace(unittest.TestCase):
    def setUp(self):
        tmp=tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.base=Path(tmp.name)/'face_use'
        self.src=self.base/'original'
        self.src.mkdir(parents=True)
        self.job=dict(base=str(self.base),set='use')
        for k,i in enumerate(['01F','02M']):
            for e,label in enumerate(['HA','NE','AN']):
                Image.new('L',(20,40),10*k+e).save(self.src/f'{i}_{label}_C.png')
        self.first=self.src/'01F_HA_C.png'
    def test_scan_apply_cli(self):
        req,plan,res=[self.base/p for p in ['request','plan','response']]
        req.write_text(json.dumps(self.job))
        for action in ('scan','apply','scan'):
            subprocess.run([sys.executable,'face_import.py',action,req,plan,res],check=True,capture_output=True)
        self.assertTrue(json.loads(res.read_text())['verified'])
        img=self.base/'prepared/upright/face_001_positive.png'
        with Image.open(img) as im:
            self.assertEqual(im.size,(1000,1000))
            self.assertEqual(im.getpixel((0,0)),128)
            self.assertEqual(im.getpixel((500,500)),0)
        img.write_bytes(b'corrupt')
        with self.assertRaises(ValueError): process(self.job)
    def test_missing(self):
        self.first.unlink()
        self.assertIn('missing positive',process(self.job)['message'])
    def test_duplicate(self):
        self.first.with_suffix('.jpg').write_bytes(self.first.read_bytes())
        self.assertIn('duplicate identity',process(self.job)['message'])
    def test_corrupt(self):
        self.first.write_bytes(b'invalid')
        self.assertFalse(process(self.job)['allowed'])
    def test_changed(self):
        plan=process(self.job)
        Image.new('L',(20,40),55).save(self.first)
        with self.assertRaises(ValueError): apply(self.job,plan)
        self.assertFalse((self.base/'prepared').exists())
