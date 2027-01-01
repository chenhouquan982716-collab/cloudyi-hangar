import sys, zipfile, struct, io, plistlib, pathlib, array
app=pathlib.Path('CloudYi.app/Contents')
dst=app/'Resources/Fleet'
dst.mkdir(parents=True,exist_ok=True)
(app/'MacOS').mkdir()
with zipfile.ZipFile('public/source.zip') as src:
 for k in ['ready','paint']:
  with zipfile.ZipFile(io.BytesIO(src.read('work/'+k+'.zip'))) as z:
   for name in z.namelist():
    assert pathlib.Path(name).name==name
    (dst/name).write_bytes(z.read(name))
 for name in ['LICENSE','README.md']:
  (app/'Resources'/name).write_bytes(src.read('credits/'+name))
for i in range(41):
 raw=(dst/f'{i}_0').read_bytes()
 uv=(dst/f'{i}.uv').read_bytes()
 n,c=struct.unpack_from('<II',raw)
 assert c%3==0 and len(uv)==8*c and len(raw)==8+24*n+4*c
 indices=array.array('I',raw[8+24*n:])
 with (dst/f'{i}uvmesh').open('wb') as fp:
  fp.write(struct.pack('<II',c,c))
  for j,v in enumerate(indices):
   assert v<n
   fp.write(raw[8+24*v:32+24*v]+uv[8*j:8*j+8])
  fp.write(array.array('I',range(c)).tobytes())
 (dst/f'{i}.uv').unlink()
for first in ['0','15','40']:assert (dst/(first+'nose')).exists()
(app/'Info.plist').write_bytes(plistlib.dumps(dict(CFBundleName='云端小一',CFBundleDisplayName='云端小一',CFBundleExecutable='CloudYi',CFBundleIdentifier='com.cloudyi.hangar.desktop',CFBundlePackageType='APPL',CFBundleShortVersionString='3.4',CFBundleVersion='340',LSMinimumSystemVersion='13.0',NSHighResolutionCapable=True)))

# Separate the main rotor at the mast. Both parts retain the original vertex data.
raw=(dst/'37_2').read_bytes()
n,c=struct.unpack_from('<II',raw)
idx=struct.unpack_from(f'<{c}I',raw,8+n*24)
parts=[[],[]]
for j in range(0,c,3):
 tri=idx[j:j+3]
 parts[min(struct.unpack_from('<f',raw,12+v*24)[0] for v in tri)>5.95].extend(tri)
for name,sel in zip(['37_2','rotor37'],parts):
 assert sel
 (dst/name).write_bytes(struct.pack('<II',n,len(sel))+raw[8:8+n*24]+struct.pack(f'<{len(sel)}I',*sel))
