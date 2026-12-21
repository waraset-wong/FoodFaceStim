"""FoodFaceStim 11.9, invoked by run_setting_02_food_rename.m. Python 3.10+."""
import csv, hashlib, io, json, re, sys, warnings
from collections import Counter
from datetime import datetime
from pathlib import Path
from PIL import Image, ImageOps, features
try:
    import pillow_heif
    pillow_heif.register_heif_opener()
except ImportError:
    pass
warnings.simplefilter('error', Image.DecompressionBombWarning)
GROUPS = {a+'_'+b for a in ('food','object') for b in ('positive','neutral','negative')}
def key(p):
    return ([int(v) if v.isdigit() and v.isascii() else v for v in re.split('([0-9]+)',p.name.casefold())],p.name)
def digest(raw):
    return hashlib.sha256(raw).hexdigest()
def native(raw):
    with Image.open(io.BytesIO(raw)) as im:
        if getattr(im,'n_frames',1)!=1:
            raise ValueError('multiple frames/pages, export one still image')
        im.load()
        pic=ImageOps.exif_transpose(im)
        if pic.mode.startswith(('I','F')) and pic.getextrema()[1]>255:
            raise ValueError('high bit depth grayscale, export 8-bit first')
        return pic.convert('RGBA'),im.format
def describe(raw):
    if not raw: return 'empty file'
    if raw[4:8]==b'ftyp':
        return 'ftyp '+raw[8:12].decode('ascii','replace')+' / '+raw[16:32].hex()
    if raw.lstrip().lower().startswith((b'<html',b'<!doctype')): return 'HTML page'
    return 'header '+raw[:16].hex()

def ff_still(raw):
    import imageio_ffmpeg, subprocess, tempfile
    # Only local ISO image containers. Decode up to two frames to reject sequences.
    with tempfile.TemporaryDirectory() as tmp:
        path=Path(tmp)/'input.avif'
        path.write_bytes(raw)
        args=[imageio_ffmpeg.get_ffmpeg_exe(),'-nostdin','-v','error','-xerror',
              '-protocol_whitelist','file','-f','mov','-i',str(path),'-map','0:v:0',
              '-frames:v','2','-threads','1',str(Path(tmp)/'frame%d.png')]
        r=subprocess.run(args,capture_output=True,timeout=45)
        if r.returncode: raise ValueError(r.stderr.decode('utf8','replace')[:180])
        if (Path(tmp)/'frame2.png').exists(): raise ValueError('multiple frames')
        return native((Path(tmp)/'frame1.png').read_bytes())[0],'FFmpeg'

def decode(raw):
    try: return native(raw)
    except Exception as ex:
        if 'multiple frames' in str(ex) or raw[4:8]!=b'ftyp': raise
        why=[str(ex)]
    brand=raw[8:12]
    if brand not in (b'avif',b'mif1',b'heic',b'heix',b'miaf'):
        raise ValueError('unrecognized still-image brand')
    try:
        import pillow_heif
        h=pillow_heif.read_heif(raw)
        if len(h)!=1: raise ValueError('multiple frames')
        return ImageOps.exif_transpose(h.to_pillow()).convert('RGBA'),'libheif'
    except Exception as ex:
        if 'multiple frames' in str(ex): raise
        why.append(str(ex))
    try: return ff_still(raw)
    except Exception as ex:
        why.append(str(ex))
        raise ValueError(' | '.join(why)) from ex

def validate(job):
    base=Path(job['base'])
    if job['set'] not in ('use','practice','demo') or base.name!='food_'+job['set']:
        raise ValueError('Wrong set')
    g=job['groups']
    if not g or len(g)!=len(set(g)) or not set(g)<=GROUPS or job['size']!=1000 or not 0<=job['gray']<=255:
        raise ValueError('Invalid input settings')
    return base
def protected(base):
    if (base/'image_database_noise.mat').exists() or (base/'image_database_spiral.mat').exists() or any((base/'noise_spiral').rglob('*.png')): return 'Existing spiral stimuli'
    if (base/'image_database.mat').exists(): return 'Existing image_database.mat'
    if any(p.suffix.lower()=='.png' for p in (base/'noise').rglob('*')): return 'Existing noise PNGs'
    return ''
def scan(job):
    base=validate(job)
    expected=10 if job['set']=='practice' else 256
    rows=[]; lines=[base.name+' | each group needs '+str(expected)]; issues=[]
    total=bad=ignored=0
    for g in job['groups']:
        folder=base/'main'/g
        files=sorted((p for p in folder.iterdir() if p.is_file()),key=key) if folder.is_dir() else []
        count=skip=fail=0; ext=Counter(); readers=Counter(); already=True
        for p in files:
            total+=1
            if p.name.lower() in ('thumbs.db','desktop.ini','.ds_store'):
                skip+=1; continue
            ext[p.suffix.lower() or '(none)']+=1
            raw=b''
            try:
                if p.is_symlink(): raise ValueError('symbolic link')
                raw=p.read_bytes()
                pic,fmt=decode(raw)
                count+=1
                out=f"{job['set']}_{g}_{count:03}.png"
                if p.suffix.lower() in ('.avif','.heic','.heif') or fmt in ('FFmpeg','libheif'):
                    readers[fmt]+=1
                if fmt!='PNG':
                    already=False
                else:
                    with Image.open(io.BytesIO(raw)) as src:
                        already &= p.name==out and fmt=='PNG' and src.size==(1000,1000) and src.mode=='RGB' and 'transparency' not in src.info and src.getexif().get(274,1)==1
                rows.append([g,p.name,out,fmt,pic.width,pic.height,digest(raw)])
            except Exception as ex:
                fail+=1
                print(f'CHECK {g}/{p.name} | {len(raw)} bytes | {describe(raw)} | {ex}',flush=True)
        bad+=fail; ignored+=skip
        lines.append(f'{g}: {count}/{expected} OK, {fail} failed, {skip} system')
        lines.append('  '+'  '.join(f'{k}={v}' for k,v in sorted(ext.items())))
        if readers: lines.append("  Readers: "+str(dict(readers)))
        if count!=expected or fail: issues.append(g)
        if already and count==expected: rows=[r for r in rows if r[0]!=g]
    lines.insert(1,f'Files {total} | readable {total-bad-ignored} | failed {bad} | system {ignored}')
    guard=protected(base)
    if guard: lines.append('Locked: '+guard)
    if issues: lines.append('Fix counts or unreadable files before conversion.')
    if not rows and not issues: lines.append('Already standardized.')
    lines.append(f'To convert: {len(rows)} | RGB PNG 1000 x 1000')
    if guard or issues: lines[-1]='Conversion blocked. No images changed.'
    return dict(job=job,rows=rows,allowed=bool(rows and not issues and not guard),message='\n'.join(lines))
def apply(job,plan):
    base=validate(job)
    if not plan['allowed'] or plan!=scan(job):
        raise ValueError('Files or settings changed. Scan again.')
    work=base/'_import_backup'/datetime.now().strftime('%Y%m%d_%H%M%S_%f')
    work.mkdir(parents=True,exist_ok=False)
    rows=plan['rows']; gray=job['gray']
    print('Backup and mapping:',work,flush=True)
    with (work/'mapping.csv').open('w',encoding='utf-8-sig',newline='') as fp:
        writer=csv.writer(fp); writer.writerow(['group','original','new','format','width','height','sha256']);writer.writerows(rows)
    moves=[]
    for g,name,out,fmt,w,h,sha in rows:
        src=base/'main'/g/name; raw=src.read_bytes()
        if digest(raw)!=sha: raise ValueError('Changed: '+str(src))
        im,_=decode(raw)
        scale=1000/max(w,h)
        im=im.resize((max(1,round(w*scale)),max(1,round(h*scale))),Image.Resampling.LANCZOS)
        canvas=Image.new('RGB',(1000,1000),(gray,)*3)
        canvas.paste(im,((1000-im.width)//2,(1000-im.height)//2),im.getchannel('A'))
        tmp=work/'staged'/g/out; tmp.parent.mkdir(parents=True,exist_ok=True)
        canvas.save(tmp)
        with Image.open(tmp) as check: check.load()
        backup=work/'originals'/g/name; backup.parent.mkdir(parents=True,exist_ok=True)
        moves.append((src,backup,tmp,src.parent/out))
    if plan!=scan(job): raise ValueError('Folder changed while staging. Scan again.')
    done=[]
    try:
        for pairs in ([(a,b) for a,b,c,d in moves],[(c,d) for a,b,c,d in moves]):
            for a,b in pairs:
                if b.exists(): raise FileExistsError(b)
                a.rename(b); done.append((a,b))
    except BaseException:
        for a,b in reversed(done):
            if not a.exists():
                try: b.rename(a)
                except OSError as ex: print('Recovery needed:',a,b,ex)
        raise
    return {'message':f'Converted {len(rows)} images. Backup and mapping.csv in {work}'}
if __name__=='__main__':
    sys.stdout.reconfigure(errors="backslashreplace")
    action,request,manifest,response=sys.argv[1:]
    try:
        print('Food import V11.9 | Python:',sys.executable,flush=True)
        job=json.loads(Path(request).read_text(encoding='utf-8-sig'))
        plan=Path(manifest)
        if action=='scan':
            data=scan(job)
            if data['allowed']: plan.write_text(json.dumps(data),encoding='utf-8')
            result={k:data[k] for k in ('allowed','message')}
        elif action=='apply':
            result=apply(job,json.loads(plan.read_text(encoding='utf-8')))
        else: raise ValueError(action)
    except Exception as ex:
        Path(response).write_text(json.dumps({'message':str(ex)}),encoding='utf-8')
        raise
    Path(response).write_text(json.dumps(result),encoding='utf-8')
