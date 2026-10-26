"""Atcha 1.1 "Atölye" paper-cut objects — original spot illustrations that replace the
Microsoft Fluent Emoji 3D set (assets/art/objects/*) and the glass-object game art.

Rules: flat layered shapes in the Atcha palette, one hue per object, a hard paper shadow
(drop-shadow, no blur gradients), no outlines, no gloss, 64 x 64 viewBox, readable at 32 px.
"""

CREAM = '#F6E7DA'; CREAM2 = '#E9D3C3'; INK = '#3A0F22'; WINE = '#5B1D3A'; KRAFT = '#D2A878'

HUES = {
    'saffron': '#F4B94B', 'coral': '#FF8F73', 'lav': '#BBA6E8', 'kraft': '#DDB88C',
    'sage': '#A0CDA6', 'rose': '#F4A3BF', 'cini': '#62BEC8', 'nar': '#F27A91',
}

DEFS = ('<defs><filter id="ps" x="-20%" y="-20%" width="140%" height="150%">'
        '<feDropShadow dx="0" dy="1.8" stdDeviation="0.9" flood-color="#14020a" flood-opacity=".42"/></filter>'
        '<filter id="wobble" x="-5%" y="-5%" width="110%" height="110%"><feTurbulence type="fractalNoise" baseFrequency="0.06" numOctaves="2" seed="4" result="n"/>'
        '<feDisplacementMap in="SourceGraphic" in2="n" scale="1.1"/></filter></defs>')


def _o(name, h):
    H = HUES[h]
    d = {
        'mug': f'''<g filter="url(#ps)"><path d="M13 22h29v17c0 8-6.2 14-14.5 14S13 47 13 39z" fill="{CREAM}"/>
            <path d="M13 30h29v6.5H13z" fill="{H}"/><path d="M42 27h3.8a6.2 6.2 0 0 1 0 12.4H42" fill="none" stroke="{CREAM}" stroke-width="4.4" stroke-linecap="round"/></g>
            <path d="M21 8.5c-3.2 3.2 3 5.2 0 9M29.5 8.5c-3.2 3.2 3 5.2 0 9" fill="none" stroke="#FFEFE4" stroke-width="2.3" stroke-linecap="round" opacity=".8"/>''',
        'key': f'''<g filter="url(#ps)"><circle cx="22" cy="25" r="12" fill="{H}"/><circle cx="22" cy="25" r="4.6" fill="{INK}"/>
            <rect x="32" y="22.6" width="25" height="5.4" rx="2.7" fill="{H}"/><rect x="45" y="28" width="5.4" height="8.5" fill="{H}"/><rect x="53" y="28" width="4.2" height="6.2" fill="{H}"/>
            <path d="M11 38l13 4.2-3.4 13.4-13-4.2z" fill="{CREAM}"/><circle cx="12.6" cy="43.2" r="1.7" fill="{INK}" opacity=".55"/></g>''',
        'camera': f'''<g filter="url(#ps)"><rect x="7" y="16" width="50" height="38" rx="6.5" fill="{CREAM}"/><path d="M7 22.5a6.5 6.5 0 0 1 6.5-6.5h37A6.5 6.5 0 0 1 57 22.5V28H7z" fill="{H}"/>
            <circle cx="32" cy="40" r="11.5" fill="{INK}"/><circle cx="32" cy="40" r="7.2" fill="{WINE}"/><circle cx="29" cy="37" r="2.3" fill="#fff" opacity=".55"/>
            <rect x="44" y="20" width="8" height="4.2" rx="1.8" fill="{CREAM}"/><rect x="13" y="20" width="13" height="4.2" rx="2.1" fill="#FFEFE4" opacity=".7"/></g>''',
        'headphones': f'''<g filter="url(#ps)"><path d="M12 38v-6a20 20 0 0 1 40 0v6" fill="none" stroke="{H}" stroke-width="5.2" stroke-linecap="round"/>
            <rect x="7" y="35" width="13" height="19" rx="6.5" fill="{CREAM}"/><rect x="44" y="35" width="13" height="19" rx="6.5" fill="{CREAM}"/>
            <rect x="9.6" y="39.5" width="7.8" height="10.5" rx="3.9" fill="{H}"/><rect x="46.6" y="39.5" width="7.8" height="10.5" rx="3.9" fill="{H}"/></g>''',
        'letter': f'''<g filter="url(#ps)"><rect x="6" y="14" width="52" height="37" rx="5" fill="{CREAM}"/><path d="M7.5 18.5L32 37l24.5-18.5" fill="none" stroke="{CREAM2}" stroke-width="2.6" stroke-linejoin="round"/>
            <circle cx="32" cy="38" r="8.6" fill="{H}"/><path d="M32 43.2c-3.6-2.3-5.4-4-5.4-6.1 0-1.5 1.1-2.6 2.6-2.6 1 0 2 .6 2.8 1.7.8-1.1 1.8-1.7 2.8-1.7 1.5 0 2.6 1.1 2.6 2.6 0 2.1-1.8 3.8-5.4 6.1z" fill="#FFEFE4"/></g>''',
        'piggy': f'''<g filter="url(#ps)"><ellipse cx="31" cy="37" rx="22" ry="16.5" fill="{H}"/><rect x="45" y="30" width="13" height="11" rx="5.5" fill="{H}"/><circle cx="52.5" cy="35.2" r="1.3" fill="{INK}" opacity=".7"/><circle cx="55.4" cy="35.2" r="1.3" fill="{INK}" opacity=".7"/>
            <path d="M18 24l5-9 6 8z" fill="{H}"/><rect x="16" y="49" width="6.5" height="9" rx="3" fill="{H}"/><rect x="38" y="49" width="6.5" height="9" rx="3" fill="{H}"/>
            <circle cx="40.5" cy="30.6" r="2.1" fill="{INK}"/><path d="M24 25h13" stroke="{INK}" stroke-width="2.8" stroke-linecap="round" opacity=".55"/></g>
            <g filter="url(#ps)"><circle cx="30.5" cy="11.5" r="7" fill="#F4B94B"/><circle cx="30.5" cy="11.5" r="3.6" fill="none" stroke="#C98B1F" stroke-width="1.6"/></g>''',
        'tree': f'''<g filter="url(#ps)"><path d="M29 58V34h6v24z" fill="{KRAFT}"/><circle cx="32" cy="22" r="17" fill="{H}"/><circle cx="19" cy="30" r="10" fill="{H}"/><circle cx="45" cy="30" r="10" fill="{H}"/></g>
            <g fill="#F27A91"><path d="M24 24.2c-2.4-1.5-3.6-2.6-3.6-4 0-1 .8-1.7 1.7-1.7.7 0 1.3.4 1.9 1.1.6-.7 1.2-1.1 1.9-1.1 1 0 1.7.7 1.7 1.7 0 1.4-1.2 2.5-3.6 4z"/><path d="M41 31c-2.2-1.4-3.3-2.4-3.3-3.7 0-.9.7-1.6 1.6-1.6.7 0 1.2.4 1.7 1 .5-.6 1.1-1 1.7-1 .9 0 1.6.7 1.6 1.6 0 1.3-1.1 2.3-3.3 3.7z"/><path d="M33 16c-2-1.3-3-2.2-3-3.4 0-.8.6-1.4 1.4-1.4.6 0 1.1.4 1.6.9.5-.5 1-.9 1.6-.9.8 0 1.4.6 1.4 1.4 0 1.2-1 2.1-3 3.4z"/></g>''',
        'mend': f'''<g filter="url(#ps)"><path d="M32 56C14 43 7 34 7 24.5 7 17 12.5 12 19.2 12c4.9 0 9.2 2.7 12.8 8 3.6-5.3 7.9-8 12.8-8C51.500 12 57 17 57 24.5 57 34 50 43 32 56z" fill="{H}"/>
            <rect x="24" y="24" width="18" height="15" rx="2.5" fill="{CREAM}" transform="rotate(-8 33 31)"/></g>
            <path d="M26.5 27.5l13-2M26 36.5l13-2" stroke="{INK}" stroke-width="1.7" stroke-dasharray="2.6 2.2" stroke-linecap="round" opacity=".6"/>''',
        'balloons': f'''<g filter="url(#ps)"><ellipse cx="23" cy="22" rx="13" ry="15.5" fill="{H}"/><ellipse cx="42" cy="26" rx="12" ry="14.5" fill="#F4B94B"/><path d="M23 37.5l-3 4.6h6zM42 40.5l-2.8 4.4h5.6z" fill="{H}"/></g>
            <path d="M23 42c1 7-3 9 2 17M42 45c-1 6 3 8-1 14" fill="none" stroke="#FFEFE4" stroke-width="1.8" stroke-linecap="round" opacity=".7"/>''',
        'bell': f'''<g filter="url(#ps)"><path d="M32 8c-9 0-15 6.6-15 15.5V34c0 4-2 6.4-5 9.2h40c-3-2.8-5-5.200-5-9.200V23.500C47 14.600 41 8 32 8z" fill="{H}"/><circle cx="32" cy="9" r="3.4" fill="{H}"/>
            <path d="M25.500 47.200a6.800 6.800 0 0 0 13 0z" fill="{CREAM}"/></g><path d="M22 20c2-4 5-6.200 9-6.600" fill="none" stroke="#FFEFE4" stroke-width="2.600" stroke-linecap="round" opacity=".55"/>''',
        'ring': f'''<g filter="url(#ps)"><circle cx="32" cy="40" r="15.500" fill="none" stroke="{H}" stroke-width="6.500"/><path d="M24 20l5-8h6l5 8-8 8z" fill="{CREAM}"/><path d="M24 20h16l-8 8z" fill="{CREAM2}"/></g>''',
        'cards': f'''<g filter="url(#ps)"><rect x="8" y="14" width="30" height="40" rx="5" fill="{CREAM}" transform="rotate(-12 23 34)"/><rect x="26" y="10" width="30" height="40" rx="5" fill="{H}" transform="rotate(10 41 30)"/></g>
            <path d="M41 36c-4-2.600-6-4.500-6-6.800 0-1.700 1.200-2.900 2.900-2.900 1.100 0 2.200.7 3.100 1.900.9-1.200 2-1.900 3.100-1.900 1.700 0 2.900 1.200 2.900 2.900 0 2.300-2 4.200-6 6.800z" fill="#FFEFE4" transform="rotate(10 41 30)"/>''',
        'flags': f'''<g filter="url(#ps)"><rect x="12" y="10" width="4" height="46" rx="2" fill="{KRAFT}"/><path d="M16 12c8-5 12 4 20-1v16c-8 5-12-4-20 1z" fill="#F27A91"/>
            <rect x="40" y="18" width="4" height="38" rx="2" fill="{KRAFT}"/><path d="M44 20c6-4 9 3 15-1v13c-6 4-9-3-15 1z" fill="#A0CDA6"/></g>''',
        'sprout': f'''<g filter="url(#ps)"><path d="M17 40h30l-3.500 16H20.500z" fill="{KRAFT}"/><rect x="14" y="36" width="36" height="7" rx="3" fill="#C99A68"/>
            <path d="M32 36V22" stroke="{H}" stroke-width="3.500" stroke-linecap="round" fill="none"/><path d="M32 24c0-8-5.500-12-14-11.500 0 8.500 5.500 12.500 14 11.500z" fill="{H}"/><path d="M32 28c0-6.500 4.500-9.500 11.500-9 0 6.500-4.500 9.500-11.500 9z" fill="{H}"/></g>''',
        'sunset': f'''<g filter="url(#ps)"><circle cx="32" cy="32" r="26" fill="{CREAM}"/><circle cx="32" cy="28" r="10" fill="{H}"/>
            <path d="M6 40c8-5 14-5 20 0s13 5 19 0 10-4 13-3a26 26 0 0 1-52 4z" fill="{INK}" opacity=".78"/><path d="M8 47c7-3.500 13-3.500 19 0s13 3.500 20 0 9-3 10-3a26 26 0 0 1-49 3z" fill="{WINE}"/></g>''',
        'clapper': f'''<g filter="url(#ps)"><rect x="8" y="26" width="48" height="28" rx="4" fill="{CREAM}"/><path d="M8 19l46-8 2.200 11.500L10.200 30.500z" fill="{INK}"/>
            <path d="M16 17.500l5.500 9.500M28.500 15.500L34 25M41 13.300l5.500 9.500" stroke="{H}" stroke-width="4.200" stroke-linecap="round"/><circle cx="32" cy="42" r="5.600" fill="{H}"/></g>''',
        'cake': f'''<g filter="url(#ps)"><rect x="10" y="34" width="44" height="20" rx="4" fill="{CREAM}"/><path d="M10 38c4 5 8 5 11 0s7 5 11 0 7 5 11 0 7 4 11 0v-4a4 4 0 0 0-4-4H14a4 4 0 0 0-4 4z" fill="{H}"/>
            <rect x="30" y="18" width="4" height="12" rx="2" fill="{CREAM}"/></g><path d="M32 8c3 3.500 3 6.500 0 9-3-2.500-3-5.500 0-9z" fill="#F4B94B"/>''',
        'moon': f'''<g filter="url(#ps)"><path d="M46 44A24 24 0 0 1 20 10a24 24 0 1 0 26 34z" fill="{H}"/></g><g filter="url(#ps)"><path d="M47 13l2.200 4.800 5.200.700-3.800 3.600.9 5.200-4.500-2.500-4.500 2.500.9-5.200-3.800-3.600 5.200-.7z" fill="{CREAM}"/></g>''',
        'puzzle': f'''<g filter="url(#ps)"><path d="M8 24h14a5 5 0 1 1 10 0h8v14a5 5 0 1 1 0 10v8H8z" fill="{H}"/><path d="M40 8h16v14a5 5 0 1 0 0 10v14H40v-8a5 5 0 1 0 0-10z" fill="{CREAM}" opacity="0"/></g>
            <g filter="url(#ps)"><path d="M34 12h14a4 4 0 0 1 4 4v10a5 5 0 1 0 0 10v12H36V44a5 5 0 1 0-10 0H14V32a5 5 0 1 0 0-10z" fill="{CREAM}" opacity="0"/></g>''',
        'star': f'''<g filter="url(#ps)"><path d="M32 6l7.500 16 17.500 2.300-12.800 12.200 3.200 17.400L32 45.500 16.600 53.900l3.200-17.400L7 24.300 24.500 22z" fill="{H}"/></g>''',
    }
    return d[name]


def obj(name, hue='saffron', size=64, cls=''):
    cls = (cls + ' obj').strip()
    body = _o(name, hue)
    return f'<span class="ic {cls}" style="width:{size}px;height:{size}px"><svg viewBox="0 0 64 64" xmlns="http://www.w3.org/2000/svg">{DEFS}{body}</svg></span>'


NAMES = ['mug', 'key', 'camera', 'headphones', 'letter', 'piggy', 'tree', 'mend', 'balloons', 'bell',
         'ring', 'cards', 'flags', 'sprout', 'sunset', 'clapper', 'cake', 'moon', 'star']
