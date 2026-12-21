"""Read-only stimulus audit. Only writes timestamped reports."""
import csv, json, sys, hashlib
from datetime import datetime
from pathlib import Path
from PIL import Image

LABELS=('positive','neutral','negative')
GROUPS=[a+'_'+b for a in ('food','object') for b in LABELS]
IGNORE={'thumbs.db','desktop.ini','.ds_store'}
COUNTS={'demo':20,'use':24,'practice':10}

def digest(p):
    return hashlib.sha256(p.read_bytes()).hexdigest()

def audit(root):
    base=root/'picture'
    if not base.is_dir(): raise FileNotFoundError(str(base))
    issues=[]; summary=[]; groups=[]
    def issue(level,p,why):
        issues.append([dataset,level,str(p.relative_to(root)),str(why)])
    def files(folder):
        if not folder.is_dir():
            issue('FAIL',folder,'Folder missing')
            return set()
        return {p.name for p in folder.iterdir() if p.is_file() and p.name.lower() not in IGNORE}
    def images(folder,names,face=False):
        actual=files(folder); ok=set()
        for name in sorted(actual-set(names)):
            issue('REVIEW',folder/name,'Extra file, not counted')
        for name in names:
            p=folder/name
            if name not in actual:
                issue('FAIL',p,'Missing expected filename')
                continue
            try:
                with Image.open(p) as im:
                    if im.format!='PNG' or im.size!=(1000,1000) or im.n_frames!=1:
                        raise ValueError(f'{im.format} {im.size}, expected single PNG 1000x1000')
                    if im.mode not in (('RGB','L') if face else ('RGB',)) or 'transparency' in im.info:
                        raise ValueError('Unexpected color mode or transparency: '+im.mode)
                    im.verify()
                with Image.open(p) as im:
                    im.load()
                    if im.getexif().get(274,1)!=1: raise ValueError("EXIF rotation")
                ok.add(name)
            except Exception as e: issue('FAIL',p,e)
        return ok
    def metadata(folder,expected):
        prep=folder/'prepared'; manifest=prep/'manifest.json'; mapping=prep/'mapping.csv'
        if not mapping.is_file(): issue('FAIL',mapping,'Missing mapping.csv')
        if not manifest.is_file():
            issue('FAIL',manifest,'Missing manifest. Run run_setting_03_face_rename and Convert.')
            return
        m=json.loads(manifest.read_text(encoding='utf8'))
        if mapping.is_file():
            if digest(mapping)!=m['csv']: issue('FAIL',mapping,'Changed mapping.csv')
            with mapping.open(encoding='utf-8-sig',newline='') as f:
                if list(csv.DictReader(f))!=[{k:str(v) for k,v in row.items()} for row in m['rows']]:
                    issue('FAIL',mapping,'Mapping differs from manifest')
        rows=m['rows']; sources=files(folder/'original')
        if len(rows)!=len(expected) or {r['stem']+'.png' for r in rows}!=set(expected):
            issue('FAIL',manifest,'Unexpected face IDs or emotions')
        if {r['source'] for r in rows}!=sources: issue('FAIL',folder/'original','Original file list changed')
        for r in rows:
            if Path(r['source']).name!=r['source'] or r['stem']+'.png' not in expected:
                issue('FAIL',manifest,'Invalid name in mapping'); continue
            for p,h in [(folder/'original'/r['source'],r['sha256']),
                        (prep/'upright'/(r['stem']+'.png'),m['png'].get(r['stem']))]:
                if not p.is_file() or digest(p)!=h: issue('FAIL',p,'Missing or checksum changed')
    for kind in ('food','face'):
        for s,n in COUNTS.items():
            dataset=kind+'_'+s; folder=base/dataset
            print('Checking',dataset,flush=True)
            start=len(issues); valid=0
            target=(60 if s=='practice' else 1536) if kind=='food' else 3*n
            try:
                if kind=='food':
                    count=target//6
                    for g in GROUPS:
                        names=[f'{s}_{g}_{i:03}.png' for i in range(1,count+1)]
                        ok=images(folder/'main'/g,names)
                        valid+=len(ok);groups.append([dataset,g,len(ok),count])
                else:
                    names=[f'face_{i:03}_{e}.png' for i in range(1,n+1) for e in LABELS]
                    ok=images(folder/'prepared'/'upright',names,True)
                    valid=len(ok)
                    for e in LABELS: groups.append([dataset,e,sum(x.endswith('_'+e+'.png') for x in ok),n])
                    metadata(folder,names)
            except Exception as exc: issue('FAIL',folder,exc)
            fail=sum(r[1]=='FAIL' for r in issues[start:])
            extra=len(issues)-start-fail
            status='FAIL' if fail or valid!=target else ('REVIEW' if extra else 'PASS')
            summary.append([dataset,status,valid,target,fail,extra])
    out=root/'rename_reports'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    out.mkdir(parents=True)
    for file,cols,rows in [('summary','Dataset Status ValidPNG Expected Errors Extra',summary),
                           ('groups','Dataset Group ValidPNG Expected',groups),
                           ('issues','Dataset Severity Path Reason',issues)]:
        with (out/(file+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
            w=csv.writer(f);w.writerow(cols.split());w.writerows(rows)
    print('\nRENAME CHECK              PNG valid/expected    errors    extra')
    for d,status,v,t,f,x in summary:
        print(f'{d:16} {status:7} {v:5}/{t:<5}         {f:4}     {x:4}')
    print('OVERALL:', 'FAIL' if any(r[1]=='FAIL' for r in summary) else 'REVIEW' if issues else 'PASS')
    print('Reports:',out)
    return summary,issues

if __name__=='__main__':
    audit(Path(sys.argv[1]).resolve())
