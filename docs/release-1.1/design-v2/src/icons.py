"""Atcha 1.1 "Atölye" icon set — original, hand-built thread-line glyphs on a 24 x 24 grid.

Construction rules (so the set stays one hand):
  * one 1.7 stroke, round caps and joins, no fills except small knots;
  * every glyph is drawn slightly off-true (a curve that is not a perfect arc, a closed
    shape that does not quite close) so it reads as stitched, not stamped;
  * a glyph may carry a *felt blob*: an organic shape in the section hue, offset
    (+1.6, +1.6) behind the line, used for the selected / emphasised state;
  * nothing is taken from Material, Phosphor, Fluent or any other library.
"""

# name -> (list of path/shape strings, optional blob key)
ICONS = {
    # ---- the five tabs -------------------------------------------------
    'today': (
        '<path d="M7.3 15.5a4.7 4.7 0 0 1 9.4 0"/>'
        '<path d="M12 5.2v1.8M5.6 8.1l1.25 1.25M18.4 8.1l-1.25 1.25M3.3 14.7h1.9M18.8 14.7h1.9"/>'
        '<path d="M3.5 18.9c2.7-.9 5.5-.9 8.5-.3s5.8.4 8.5-.6"/>', 'a'),
    'explore': (
        '<circle cx="12" cy="12" r="8.3"/>'
        '<path d="M15.9 8.1l-2.2 5.6-5.6 2.2 2.2-5.6z"/>'
        '<circle cx="12" cy="12" r=".9" fill="currentColor" stroke="none"/>'
        '<path d="M19.6 4.9l1.4-1.4"/>', 'b'),
    'talk': (
        '<path d="M3.5 7c0-1.4 1.1-2.5 2.5-2.5h6.6c1.4 0 2.5 1.1 2.5 2.5v3.8c0 1.4-1.1 2.5-2.5 2.5H9.5L6.3 15.8v-2.5H6c-1.4 0-2.5-1.1-2.5-2.5z"/>'
        '<path d="M16.4 9.4h1.7c1.4 0 2.4 1.1 2.4 2.5v3.6c0 1.4-1 2.5-2.4 2.5h-.2v2.3l-3.1-2.3h-3.3c-1.1 0-2-.6-2.3-1.6"/>', 'c'),
    'history': (
        '<g transform="rotate(-4 12 12)"><rect x="4.7" y="3.9" width="14.6" height="16.6" rx="2.4"/>'
        '<path d="M7.5 15.1l3-3.5 2.3 2.5 1.9-1.9 2.2 2.7"/><circle cx="9" cy="8" r="1.15"/></g>', 'd'),
    'us': (
        '<circle cx="9.3" cy="12" r="5.7"/><circle cx="14.8" cy="12" r="5.7"/>'
        '<path d="M12 7.1a5.7 5.7 0 0 1 .1 9.8" opacity="0"/>', 'lens'),

    # ---- actions -------------------------------------------------------
    'plus': ('<path d="M12 5.2v13.6M5.2 12h13.6"/>', None),
    'close': ('<path d="M6 6.2l11.9 11.7M17.9 6.1L6.1 17.9"/>', None),
    'back': ('<path d="M14.6 5.2L7.8 12l6.8 6.8"/>', None),
    'forward': ('<path d="M4.6 12.2h14.4M13.4 6.4l5.8 5.8-5.8 5.7"/>', None),
    'chev_r': ('<path d="M9.4 5.4L15.9 12l-6.5 6.6"/>', None),
    'chev_d': ('<path d="M5.4 9.4L12 15.8l6.6-6.4"/>', None),
    'check': ('<path d="M5.2 12.6l4.4 4.3 9.1-9.7"/>', None),
    'more': ('<circle cx="5.6" cy="12" r="1.3" fill="currentColor" stroke="none"/><circle cx="12" cy="12" r="1.3" fill="currentColor" stroke="none"/><circle cx="18.4" cy="12" r="1.3" fill="currentColor" stroke="none"/>', None),
    'search': ('<circle cx="10.6" cy="10.6" r="6"/><path d="M15.2 15.3l4.7 4.6"/>', None),
    'send': ('<path d="M20.4 3.8L3.6 10.4l6.3 2.3 2.4 6.7z"/><path d="M9.9 12.7l5.6-5.2"/>', None),
    'edit': ('<path d="M4.4 19.6l.9-4.2L16.1 4.6a2 2 0 0 1 2.8 0l.5.5a2 2 0 0 1 0 2.8L8.6 18.7z"/><path d="M13.8 7l3.2 3.2"/>', None),
    'trash': ('<path d="M4.8 6.8h14.4M9.6 6.8V4.9c0-.6.4-1 1-1h2.8c.6 0 1 .4 1 1v1.9"/><path d="M6.4 6.8l.9 12c.1.8.7 1.4 1.5 1.4h6.4c.8 0 1.4-.6 1.5-1.4l.9-12"/><path d="M10.2 10.6v6M13.8 10.6v6"/>', None),
    'share': ('<path d="M12 15V3.8M7.9 7.6L12 3.6l4.1 4"/><path d="M5.3 12.2v6.4c0 .9.7 1.6 1.6 1.6h10.2c.9 0 1.6-.7 1.6-1.6v-6.4"/>', None),
    'copy': ('<rect x="8.6" y="8.6" width="11" height="11" rx="2.2"/><path d="M15.4 8.6V6.4c0-1.2-.9-2.1-2.1-2.1H6.6c-1.2 0-2.1.9-2.1 2.1v6.7c0 1.2.9 2.1 2.1 2.1h2"/>', None),
    'bookmark': ('<path d="M6.6 4.4c0-.6.5-1.1 1.1-1.1h8.6c.6 0 1.1.5 1.1 1.1v15.5l-5.4-3.7-5.4 3.7z"/>', None),
    'link': ('<path d="M10.3 13.7a4 4 0 0 0 5.6 0l3-3a4 4 0 0 0-5.6-5.7l-1 1"/><path d="M13.7 10.3a4 4 0 0 0-5.6 0l-3 3a4 4 0 0 0 5.6 5.7l1-1"/>', None),
    'filter': ('<path d="M4 7.4h9.2M18 7.4h2M4 16.6h2.4M11.2 16.6H20"/><circle cx="15.6" cy="7.4" r="2.2"/><circle cx="8.8" cy="16.6" r="2.2"/>', None),
    'shuffle': ('<path d="M3.8 7.6h3.1c2.2 0 3.4 1.2 4.6 3.4l1.1 2c1.2 2.2 2.4 3.4 4.6 3.4h2.9"/><path d="M3.8 16.4h3.1c1.4 0 2.4-.5 3.2-1.4M13.6 9c.8-.9 1.8-1.4 3.2-1.4h2.9"/><path d="M17.4 4.8l2.5 2.8-2.5 2.8M17.4 13.6l2.5 2.8-2.5 2.8"/>', None),

    # ---- status / system ------------------------------------------------
    'bell': ('<path d="M6.3 16.6c.7-1 1-2.2 1-3.6V10.6a4.7 4.7 0 0 1 9.4 0V13c0 1.4.3 2.6 1 3.6z"/><path d="M5 16.6h14"/><path d="M10.3 19.6a1.9 1.9 0 0 0 3.4 0"/><path d="M12 5.8V4.4"/>', None),
    'settings': ('<circle cx="12" cy="12" r="8.3"/><circle cx="9.6" cy="10.3" r="1" fill="currentColor" stroke="none"/><circle cx="14.4" cy="10.3" r="1" fill="currentColor" stroke="none"/><circle cx="9.6" cy="14.2" r="1" fill="currentColor" stroke="none"/><circle cx="14.4" cy="14.2" r="1" fill="currentColor" stroke="none"/>', None),
    'info': ('<circle cx="12" cy="12" r="8.4"/><path d="M12 11.2v5.3"/><circle cx="12" cy="7.9" r=".95" fill="currentColor" stroke="none"/>', None),
    'clock': ('<circle cx="12" cy="12" r="8.4"/><path d="M12 7.2v5.1l3.3 2"/>', None),
    'eye': ('<path d="M3 12c2.3-4 5.5-6 9-6s6.7 2 9 6c-2.3 4-5.5 6-9 6s-6.7-2-9-6z"/><circle cx="12" cy="12" r="2.7"/>', None),
    'camera': ('<path d="M4.4 8.2c0-1 .8-1.8 1.8-1.8h1.7l1-1.7c.3-.4.7-.6 1.2-.6h3.8c.5 0 .9.2 1.2.6l1 1.7h1.7c1 0 1.8.8 1.8 1.8v8.4c0 1-.8 1.8-1.8 1.8H6.2c-1 0-1.8-.8-1.8-1.8z"/><circle cx="12" cy="12.4" r="3.2"/>', None),
    'image': ('<rect x="3.9" y="4.9" width="16.2" height="14.2" rx="2.3"/><path d="M4.4 16.4l4.6-4.7 3.5 3.5 2.6-2.6 4.6 4.5"/><circle cx="9" cy="9.3" r="1.3"/>', None),
    'calendar': ('<rect x="3.9" y="5.3" width="16.2" height="14.8" rx="2.4"/><path d="M3.9 9.8h16.2M8.2 3.6v3.3M15.8 3.6v3.3"/><path d="M12 17.1c-1.9-1.2-3-2.2-3-3.4 0-.9.7-1.5 1.5-1.5.6 0 1.1.3 1.5.9.4-.6.9-.9 1.5-.9.8 0 1.5.6 1.5 1.5 0 1.2-1.1 2.2-3 3.4z"/>', None),
    'gift': ('<rect x="4" y="9.4" width="16" height="10.6" rx="1.9"/><path d="M3.4 9.4h17.2v-2.2H3.4zM12 7.2v12.8"/><path d="M12 7.2C10.6 7.2 8.4 6.6 8.4 5s1.7-1.5 2.6-.6c.6.5.9 1.5 1 2.8zM12 7.2c1.4 0 3.6-.6 3.6-2.2s-1.7-1.5-2.6-.6c-.6.5-.9 1.5-1 2.8z"/>', None),
    'heart': ('<path d="M12 19.6C6.4 15.7 3.8 12.7 3.8 9.2c0-2.2 1.7-3.9 3.8-3.9 1.7 0 3.2.9 4.4 2.7 1.2-1.8 2.7-2.7 4.4-2.7 2.1 0 3.8 1.7 3.8 3.9 0 3.5-2.6 6.5-8.2 10.4z"/>', None),
    'star': ('<path d="M12 4.2l2.4 5 5.4.7-3.9 3.8.9 5.4L12 16.4l-4.8 2.7.9-5.4-3.9-3.8 5.4-.7z"/>', None),
    'hand': ('<path d="M8.4 12.6V6.5a1.4 1.4 0 0 1 2.8 0v4.6M11.2 10.4V4.9a1.4 1.4 0 0 1 2.8 0v5.5M14 10.4V6.2a1.4 1.4 0 0 1 2.8 0v6.6"/><path d="M8.4 12.6L7.3 11a1.4 1.4 0 0 0-2.3 1.5l2.6 4.9c1 1.9 2.5 3 4.7 3h.6c3 0 5.5-2.4 5.5-5.5v-2.1"/>', None),
    'bulb': ('<path d="M12 3.6a6 6 0 0 0-3.6 10.8c.7.6 1.1 1.3 1.1 2.1h5c0-.8.4-1.5 1.1-2.1A6 6 0 0 0 12 3.6z"/><path d="M9.7 19.1h4.6M10.6 21.2h2.8"/>', None),
    'smile': ('<circle cx="12" cy="12" r="8.4"/><path d="M8.3 14c1.8 2.4 5.6 2.4 7.4 0"/><circle cx="9.3" cy="9.9" r=".95" fill="currentColor" stroke="none"/><circle cx="14.7" cy="9.9" r=".95" fill="currentColor" stroke="none"/>', None),
    'quote': ('<path d="M10.2 7.2C7.4 8 5.6 10.1 5.6 13.2v3.6h4.6v-4.5H8c.1-1.6.9-2.6 2.2-3.2zM18.6 7.2c-2.8.8-4.6 2.9-4.6 6v3.6h4.6v-4.5h-2.2c.1-1.6.9-2.6 2.2-3.2z"/>', None),
    'user': ('<circle cx="12" cy="8.5" r="3.7"/><path d="M4.8 19.6c.6-3.5 3.4-5.4 7.2-5.4s6.6 1.9 7.2 5.4"/>', None),
    'moon': ('<path d="M19.4 14.6A7.9 7.9 0 0 1 9.4 4.6a8.3 8.3 0 1 0 10 10z"/>', None),
    'globe': ('<circle cx="12" cy="12" r="8.4"/><path d="M3.8 12h16.4M12 3.6c2.4 2.3 3.6 5.1 3.6 8.4s-1.2 6.1-3.6 8.4c-2.4-2.3-3.6-5.1-3.6-8.4s1.2-6.1 3.6-8.4z"/>', None),
    'ribbon': ('<path d="M5.4 4.4h13.2v4.4l-3.2 2.9 3.2 2.9v4.4l-6.6-3.6-6.6 3.6v-4.4l3.2-2.9-3.2-2.9z" opacity="0"/><circle cx="12" cy="9.6" r="4.4"/><path d="M8.9 13l-1.9 7 5-2.4 5 2.4-1.9-7"/>', None),
    'flag': ('<path d="M6.2 20.6V4.4"/><path d="M6.2 5.4c3.2-1.8 5.6 1.4 8.8 0 1.4-.6 2.5-.5 3.6 0v8c-1.1-.5-2.2-.6-3.6 0-3.2 1.4-5.6-1.8-8.8 0z"/>', None),
    'puzzle': ('<path d="M10.3 5.2c0-1.2.9-2.1 2-2.1s2 .9 2 2.1c0 .5-.1.9-.4 1.3h3.5c.8 0 1.4.6 1.4 1.4v3.2c-.4-.3-.8-.4-1.3-.4-1.1 0-2 .9-2 2s.9 2 2 2c.5 0 .9-.1 1.3-.4v3.1c0 .8-.6 1.4-1.4 1.4h-3.2c.3-.4.4-.8.4-1.3 0-1.1-.9-2-2-2s-2 .9-2 2c0 .5.1.9.4 1.3H6.6c-.8 0-1.4-.6-1.4-1.4v-3.4c.4.3.8.4 1.3.4 1.1 0 2-.9 2-2s-.9-2-2-2c-.5 0-.9.1-1.3.4V7.9c0-.8.6-1.4 1.4-1.4h3.3c-.2-.4-.3-.8-.3-1.3z"/>', None),
    'book': ('<path d="M12 6.4c-1.7-1.5-4.1-2-7-1.8v12.7c2.9-.2 5.3.3 7 1.8 1.7-1.5 4.1-2 7-1.8V4.6c-2.9-.2-5.3.3-7 1.8zM12 6.4v12.9"/>', None),
    'sprout': ('<path d="M12 20.4v-8.2"/><path d="M12 12.2c0-3.3-2.2-5.4-6.2-5.4 0 3.6 2.4 5.6 6.2 5.4zM12 14.6c0-2.7 1.8-4.5 5.4-4.5 0 3.1-2.1 4.8-5.4 4.5z"/><path d="M8.2 20.4h7.6"/>', None),
    'capsule': ('<rect x="3.9" y="8.4" width="16.2" height="7.6" rx="3.8" transform="rotate(-35 12 12.2)"/><path d="M9.7 6.6l4.8 6.8" opacity=".0"/><path d="M12 8.2l2.9 4.1" transform="rotate(0)"/>', None),
    'mug': ('<path d="M5.4 8.6h10.5v6.2c0 2.7-2.1 4.8-4.8 4.8h-.9c-2.7 0-4.8-2.1-4.8-4.8z"/><path d="M15.9 10.2h1.5a2.3 2.3 0 0 1 0 4.6h-1.5"/><path d="M8.2 4.2c-.7.9.7 1.5 0 2.4M11.4 4.2c-.7.9.7 1.5 0 2.4"/>', None),
    'envelope': ('<rect x="3.7" y="5.7" width="16.6" height="12.6" rx="2.2"/><path d="M4.2 7.2L12 13.1l7.8-5.9"/>', None),
    'stamp': ('<path d="M7.4 4.6h9.2v3.2c0 1.1-.7 2-1.6 2.6l-.4.3c-.5.4-.8.9-.8 1.5v.4h6.2c.7 0 1.2.5 1.2 1.2v2.9H4v-2.9c0-.7.5-1.2 1.2-1.2h6.2v-.4c0-.6-.3-1.1-.8-1.5l-.4-.3c-.9-.6-1.6-1.5-1.6-2.6z" opacity="0"/><rect x="4.6" y="4.6" width="14.8" height="14.8" rx="1.6" stroke-dasharray="1.2 2.1"/><path d="M12 15.4c-2-1.3-3.1-2.3-3.1-3.6 0-.9.7-1.6 1.6-1.6.6 0 1.1.3 1.5.9.4-.6.9-.9 1.5-.9.9 0 1.6.7 1.6 1.6 0 1.3-1.1 2.3-3.1 3.6z"/>', None),
    'cards': ('<rect x="4.8" y="7.4" width="10.4" height="13" rx="1.9" transform="rotate(-8 10 14)"/><rect x="9.2" y="3.6" width="10.4" height="13" rx="1.9" transform="rotate(7 14.4 10)"/>', None),
    'sun': ('<circle cx="12" cy="12" r="3.9"/><path d="M12 3.5v2M12 18.5v2M3.5 12h2M18.5 12h2M6 6l1.4 1.4M16.6 16.6L18 18M6 18l1.4-1.4M16.6 7.4L18 6"/>', None),
    'hourglass': ('<path d="M6.8 3.9h10.4M6.8 20.1h10.4M7.6 3.9c0 4 2.6 5.4 4.4 8.1-1.8 2.7-4.4 4.1-4.4 8.1M16.4 3.9c0 4-2.6 5.4-4.4 8.1 1.8 2.7 4.4 4.1 4.4 8.1"/>', None),
    'key': ('<circle cx="8.2" cy="12" r="4.1"/><path d="M12.3 12H21M17.6 12v3.2M20.9 12v2.4"/>', None),
    'home': ('<path d="M4 11.2L12 4.4l8 6.8"/><path d="M6.2 9.9v8.9c0 .7.6 1.3 1.3 1.3h9c.7 0 1.3-.6 1.3-1.3V9.9"/><path d="M10.2 20.1v-4.9c0-.6.5-1.1 1.1-1.1h1.4c.6 0 1.1.5 1.1 1.1v4.9"/>', None),
    'map': ('<path d="M4.4 6.4l5.2-2 4.8 2 5.2-2v13.2l-5.2 2-4.8-2-5.2 2z"/><path d="M9.6 4.4v13.2M14.4 6.4v13.2"/>', None),
    'wave': ('<path d="M3.6 9.6c2.1-1.8 4.2-1.8 6.3 0s4.2 1.8 6.3 0c1.4-1.2 2.9-1.7 4.2-1.5M3.6 15.6c2.1-1.8 4.2-1.8 6.3 0s4.2 1.8 6.3 0c1.4-1.2 2.9-1.7 4.2-1.5"/>', None),
}

# organic felt blobs, drawn in the same 24-grid; used as a hue-coloured underlay
BLOBS = {
    'a': 'M12.4 3.1c4.6-.2 8.7 3 8.9 7.8.2 4.9-3.2 9.6-8.4 9.9-5 .3-9.1-3-9.4-7.9-.3-5 3.2-9.5 8.9-9.8z',
    'b': 'M12.9 3.4c4.7.5 8.1 4.2 7.9 8.9-.2 4.9-3.9 8.4-8.9 8.2-4.7-.2-8.5-3.9-8.2-8.8.3-4.9 4.4-8.8 9.2-8.3z',
    'c': 'M11.6 3.3c4.9-.6 9.3 2.6 9.5 7.6.2 4.7-3.4 9-8.2 9.4-4.9.4-9.4-3-9.6-8-.1-4.7 3.2-8.4 8.3-9z',
    'd': 'M13 3.2c4.5.8 7.9 4.3 7.7 8.8-.2 4.8-4.1 8.6-8.9 8.5-4.8-.2-8.4-4-8.2-8.7C3.7 7 8 2.4 13 3.2z',
    'lens': 'M12 7.1a5.7 5.7 0 0 1 0 9.8 5.7 5.7 0 0 1 0-9.8z',
}


def icon(name, size=24, color='currentColor', sw=1.7, blob=None, blob_color=None, blob_opacity=1.0, cls=''):
    """Return inline SVG markup for an icon."""
    body, blob_key = ICONS[name]
    parts = []
    key = blob_key if blob else None
    if blob and blob_key:
        parts.append(f'<g transform="translate(1.2 1.4)" fill="{blob_color or "currentColor"}" fill-opacity="{blob_opacity}" stroke="none"><path d="{BLOBS[blob_key]}"/></g>')
    parts.append(f'<g fill="none" stroke="{color}" stroke-width="{sw}" stroke-linecap="round" stroke-linejoin="round">{body}</g>')
    return f'<span class="ic {cls}" style="width:{size}px;height:{size}px"><svg viewBox="0 0 24 24" xmlns="http://www.w3.org/2000/svg">{"".join(parts)}</svg></span>'
