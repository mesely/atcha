import sys

from fontTools.ttLib import TTFont

root = sys.argv[1]
spec = {
    'Inter-Regular.ttf': ('Inter', 'Regular'), 'Inter-Medium.ttf': ('Inter', 'Medium'),
    'Inter-SemiBold.ttf': ('Inter', 'SemiBold'), 'Inter-Bold.ttf': ('Inter', 'Bold'),
    'Inter-Italic.ttf': ('Inter', 'Italic'),
    'InterDisplay-Medium.ttf': ('Inter Display', 'Medium'),
    'InterDisplay-SemiBold.ttf': ('Inter Display', 'SemiBold'),
    'Fraunces-Light.ttf': ('Fraunces', 'Light'),
    'Fraunces-LightItalic.ttf': ('Fraunces', 'Light Italic'),
    'FrauncesDisplay-Light.ttf': ('Fraunces Display', 'Light'),
}
for fn, (fam, sub) in spec.items():
    p = f'{root}/{fn}'
    f = TTFont(p)
    name = f['name']
    for nid in (1, 2, 3, 4, 6, 16, 17, 25):
        name.removeNames(nameID=nid)
    ribbi = sub in ('Regular', 'Italic', 'Bold', 'Bold Italic')
    full = f'{fam} {sub}'
    ps = fam.replace(' ', '') + '-' + sub.replace(' ', '')
    name.setName(fam if ribbi else full, 1, 3, 1, 0x409)
    name.setName(sub if ribbi else ('Italic' if 'Italic' in sub else 'Regular'), 2, 3, 1, 0x409)
    name.setName(f'{ps};ATCHA', 3, 3, 1, 0x409)
    name.setName(full, 4, 3, 1, 0x409)
    name.setName(ps, 6, 3, 1, 0x409)
    name.setName(fam, 16, 3, 1, 0x409)
    name.setName(sub, 17, 3, 1, 0x409)
    f.save(p)
    print(fn, '->', full, ps)
