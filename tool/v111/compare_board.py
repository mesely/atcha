#!/usr/bin/env python3
"""Puts a frame of the Atölye board next to what the app draws.

  ATOLYE_SHOTS=/tmp/atolye_shots flutter test test/features/today/...   # writes <name>.png
  python3 tool/v111/compare_board.py <board-key> [<shot-name>]          # board | app

Board frames live in /tmp/atolye_board/<key>.png (rendered from
docs/release-1.1/design-v2 by tool/v111/render_board.sh); shots in
$ATOLYE_SHOTS (default /tmp/atolye_shots). The result is written to
/tmp/atolye_cmp/<shot-name>.png: open it and look, region by region.
"""
import os, sys
from PIL import Image

key = sys.argv[1]
name = sys.argv[2] if len(sys.argv) > 2 else key
board = Image.open(f'/tmp/atolye_board/{key}.png').convert('RGB')
shot = Image.open(f"{os.environ.get('ATOLYE_SHOTS', '/tmp/atolye_shots')}/{name}.png").convert('RGB')
H = 1700
board = board.resize((int(board.size[0] * H / board.size[1]), H), Image.LANCZOS)
shot = shot.resize((int(shot.size[0] * H / shot.size[1]), H), Image.LANCZOS)
out = Image.new('RGB', (board.size[0] + shot.size[0] + 10, H), (128, 128, 128))
out.paste(board, (0, 0))
out.paste(shot, (board.size[0] + 10, 0))
os.makedirs('/tmp/atolye_cmp', exist_ok=True)
path = f'/tmp/atolye_cmp/{name}.png'
out.save(path)
print(path)
