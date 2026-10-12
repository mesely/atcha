"""Record an already visually accepted Gemini original, without modifying it."""
import hashlib,json,shutil,sys
from pathlib import Path
from PIL import Image
root=Path(__file__).resolve().parents[2]
sheet=int(sys.argv[1]);theme=sys.argv[2];source=Path(sys.argv[3])
assert 1<=sheet<=10 and theme in ('red','sun')
target=root/f'art_sources/atcha/catalog/unique/primary_{sheet:02}_{theme}.jpeg'  # then build_catalog_webp.py
p=root/'tool/assets/unique_primary_v19.json';data=json.loads(p.read_text())
assert source.name not in {r['source_name'] for r in data.get('rejected',[])}, 'Rejected original cannot be accepted'
digest=hashlib.sha256(source.read_bytes()).hexdigest()
key=f'{sheet:02}_{theme}'
assert all(a['sha256']!=digest for k,a in data['accepted'].items() if k!=key), 'Duplicate primary original'
if key in data['accepted']:
 assert data['accepted'][key]['sha256']==digest, 'Preserve the already accepted original'
size=Image.open(source).size
assert size[0]>1000 and size[1]>1000
target.parent.mkdir(parents=True,exist_ok=True)
shutil.copy2(source,target)
data['accepted'][key]={'file':str(target.relative_to(root)),'source_name':source.name,'source':sys.argv[4] if len(sys.argv)>4 else data['source'],'sha256':digest,'size':list(size),'inspected':True,'grid_inset':0.02}
p.write_text(json.dumps(data,ensure_ascii=False,indent=2)+'\n')
print(key,size)
