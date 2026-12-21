"""Scan and prepare complete identity sets without changing original files."""
import csv, io, json, re, sys, tempfile
from pathlib import Path
from PIL import Image, ImageOps
from food_import import decode, digest, key

LABELS = ('positive','neutral','negative')

def identify(path, practice):
    if practice:
        m=re.fullmatch(r'(10|[1-9])_(happy|neutral|angry)',path.stem.lower())
        if not m: raise ValueError('expected 1_happy, 1_neutral or 1_angry (1..10)')
        return 'C%02d'%int(m[1]),0,1+('happy','neutral','angry').index(m[2])
    m=re.fullmatch(r'(P?[0-9]+)([MF])_(HA|NE|AN)_C',path.stem.upper())
    if not m: raise ValueError('expected e.g. 01F_HA_C, 01F_NE_C, 01F_AN_C')
    return m[1]+m[2],1+(m[2]=='F'),1+('HA','NE','AN').index(m[3])

def render(raw):
    rgba,_=decode(raw)
    canvas=Image.new('RGB',rgba.size,(128,128,128))
    canvas.paste(rgba,mask=rgba.getchannel('A'))
    with Image.open(io.BytesIO(raw)) as orig:
        if orig.mode in ('1','L','LA'): canvas=canvas.convert('L')
    return ImageOps.pad(canvas,(1000,1000),method=Image.Resampling.BILINEAR,
                        color=128 if canvas.mode=='L' else (128,128,128))

def process(job):
    base=Path(job['base'])
    kind=job['set']
    if kind not in ('use','demo','practice') or base.name!='face_'+kind:
        raise ValueError('Wrong face set')
    original=base/'original'
    output=base/'prepared'
    errors=[]; rows=[]; pairs=set(); people=set(); hashes={}
    for p in sorted(original.iterdir(),key=key):
        if p.name.lower() in ('thumbs.db','desktop.ini','.ds_store'): continue
        try:
            if not p.is_file() or p.is_symlink() or p.suffix.lower() not in ('.png','.jpg','.jpeg','.bmp','.tif','.tiff'):
                raise ValueError('unsupported entry in original')
            ident,gender,e=identify(p,kind=='practice')
            if (ident,e) in pairs: raise ValueError('duplicate identity and emotion')
            raw=p.read_bytes(); sha=digest(raw)
            if sha in hashes: raise ValueError('identical file to '+hashes[sha])
            pic=render(raw)
            hashes[sha]=p.name
            pairs.add((ident,e)); people.add(ident)
            rows.append(dict(identity=ident,gender=gender,emotion=e,source=p.name,sha256=sha))
        except Exception as exc: errors.append(f'{p.name}: {exc}')
    if not people: errors.append('No valid images')
    if kind=='practice' and len(people)!=10: errors.append('Expected 10 cartoon identities')
    if kind!='practice' and {r['gender'] for r in rows}!={1,2}: errors.append('Both genders required')
    for i in sorted(people):
        for e,label in enumerate(LABELS,1):
            if (i,e) not in pairs: errors.append(f'{i}: missing {label}')
    rows.sort(key=lambda r:(r['identity'],r['emotion']))
    numbers={i:n for n,i in enumerate(sorted(people),1)}
    for r in rows:
        r['stem']='face_%03d_%s'%(numbers[r['identity']],LABELS[r['emotion']-1])
    summary=f"face_{kind} | {len(people)} identities | {len(rows)} images | 1000 x 1000"
    if errors: return dict(allowed=False,message=summary+'\n'+'\n'.join(errors))
    if output.exists():
        saved=json.loads((output/'manifest.json').read_text(encoding='utf8'))
        if saved['rows']!=rows: raise ValueError('Source changed. Archive prepared and dependent stimuli/orders before rebuilding.')
        for r in rows:
            file=output/'upright'/(r['stem']+'.png')
            if digest(file.read_bytes())!=saved['png'][r['stem']]: raise ValueError('Changed output: '+file.name)
        if digest((output/'mapping.csv').read_bytes())!=saved['csv']: raise ValueError('Changed mapping.csv')
        return dict(allowed=False,verified=True,message=summary+'\nPASS: already prepared and verified. No changes required.')
    return dict(allowed=True,rows=rows,message=summary+'\nPASS: all identities have three emotions. Originals retained.')

def apply(job,plan):
    current=process(job)
    if not current['allowed'] or current!=plan: raise ValueError('Files changed. Run scan again.')
    base=Path(job['base']); rows=current['rows']; png={}
    with tempfile.TemporaryDirectory(dir=base) as tmp:
        dest=Path(tmp)/'prepared'; (dest/'upright').mkdir(parents=True)
        for r in rows:
            raw=(base/'original'/r['source']).read_bytes()
            if digest(raw)!=r['sha256']: raise ValueError('Source changed: '+r['source'])
            pic=render(raw)
            f=dest/'upright'/(r['stem']+'.png')
            pic.save(f)
            with Image.open(f) as check:
                if check.size!=(1000,1000) or check.tobytes()!=pic.tobytes(): raise ValueError('Failed readback: '+f.name)
            png[r['stem']]=digest(f.read_bytes())
        mapping=dest/'mapping.csv'
        with mapping.open('w',encoding='utf8',newline='') as file:
            writer=csv.DictWriter(file,fieldnames=list(rows[0]))
            writer.writeheader(); writer.writerows(rows)
        (dest/'manifest.json').write_text(json.dumps(dict(rows=rows,png=png,csv=digest(mapping.read_bytes()))),encoding='utf8')
        if (base/'prepared').exists(): raise ValueError('Destination already exists')
        dest.rename(base/'prepared')
    return dict(message=f"Saved {len(rows)} images and mapping.csv in {base/'prepared'}")

if __name__=='__main__':
    action,request,plan,response=sys.argv[1:]
    try:
        job=json.loads(Path(request).read_text(encoding='utf-8-sig'))
        if action=='scan':
            result=process(job)
            print(result['message'],flush=True)
            if result['allowed']:
                Path(plan).write_text(json.dumps(result),encoding='utf8')
                for r in result.pop('rows'): print(r['source'],'->',r['stem']+'.png')
        elif action=='apply': result=apply(job,json.loads(Path(plan).read_text(encoding='utf8')))
        else: raise ValueError(action)
    except Exception as exc:
        Path(response).write_text(json.dumps(dict(message=str(exc))),encoding='utf8')
        raise
    Path(response).write_text(json.dumps(result),encoding='utf8')
