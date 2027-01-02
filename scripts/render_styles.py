#!/usr/bin/env python3
#
# Copyright (c) 2027, Mupen64 Organization (https://github.com/mupen64)
#
# SPDX-License-Identifier: GPL-3.0-or-later
#

"""Render style SVGs under src/res/styles into a single tightly packed PNG atlas and Lua nineslice metadata."""

from __future__ import annotations

import argparse
import copy
import math
import re
import shutil
import subprocess
import sys
import tempfile
import xml.etree.ElementTree as ET
from dataclasses import dataclass
from pathlib import Path
from typing import Any

try:
    from PIL import Image
except ImportError as exc:  # pragma: no cover
    raise SystemExit(
        "Pillow is required to pack the style atlas. Install it with `pip install pillow`."
    ) from exc

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_STYLES_DIR = REPO_ROOT / "src" / "res" / "styles"
DEFAULT_ATLAS_OUTPUT = DEFAULT_STYLES_DIR / "styles.png"
DEFAULT_LUA_OUTPUT = DEFAULT_STYLES_DIR / "nineslice_metadata.lua"

_NUM_RE = re.compile(r"^\s*([0-9]+(?:\.[0-9]+)?)")

# Base 1x nineslice metadata for the standard 106x270 sprite sheet layout.
# Visual state keys match ugui.visual_states: 1=normal, 2=hovered, 3=active, 0=disabled.
Rect = tuple[int, int, int, int]
StyleMetadata = dict[str, Any]

DEFAULT_NINESLICE_METADATA: StyleMetadata = {
    "button": {
        "states": {
            1: {"source": (1, 1, 11, 9), "center": (6, 5, 1, 1)},
            2: {"source": (1, 12, 11, 9), "center": (6, 16, 1, 1)},
            3: {"source": (1, 23, 11, 9), "center": (6, 27, 1, 1)},
            0: {"source": (1, 34, 11, 9), "center": (6, 38, 1, 1)},
        },
    },
    "textbox": {
        "states": {
            1: {"source": (74, 1, 5, 5), "center": (76, 3, 1, 1)},
            2: {"source": (74, 6, 5, 5), "center": (76, 8, 1, 1)},
            3: {"source": (74, 11, 5, 5), "center": (76, 13, 1, 1)},
            0: {"source": (74, 16, 5, 5), "center": (76, 18, 1, 1)},
        },
    },
    "listbox": {
        "states": {
            1: {"source": (80, 1, 3, 3), "center": (81, 2, 1, 1)},
            2: {"source": (80, 1, 3, 3), "center": (81, 2, 1, 1)},
            3: {"source": (80, 1, 3, 3), "center": (81, 2, 1, 1)},
            0: {"source": (80, 10, 3, 3), "center": (81, 11, 1, 1)},
        },
    },
    "listbox_item": {
        "states": {
            1: {"source": (83, 5, 3, 4), "center": (84, 6, 1, 2)},
            2: {"source": (83, 5, 3, 4), "center": (84, 6, 1, 2)},
            3: {"source": (83, 1, 3, 4), "center": (84, 2, 1, 2)},
            0: {"source": (83, 5, 3, 4), "center": (84, 6, 1, 2)},
        },
    },
    "scrollbar_thumb": {
        "states": {
            1: {"source": (30, 66, 17, 11), "center": (38, 70, 2, 3)},
            2: {"source": (30, 77, 17, 11), "center": (38, 81, 2, 3)},
            3: {"source": (30, 88, 17, 11), "center": (38, 92, 2, 3)},
            0: {"source": (30, 110, 17, 11), "center": (38, 114, 2, 3)},
        },
    },
    "scrollbar_rail": (30, 99, 17, 11),
}

# 11x9 rounded textbox layout (y=100..142) shared by rounded modern styles so
# textboxes support the same corner radius as 11x9 buttons.
ROUNDED_TEXTBOX_METADATA: StyleMetadata = {
    "states": {
        1: {"source": (1, 100, 11, 9), "center": (6, 104, 1, 1)},
        2: {"source": (1, 111, 11, 9), "center": (6, 115, 1, 1)},
        3: {"source": (1, 122, 11, 9), "center": (6, 126, 1, 1)},
        0: {"source": (1, 133, 11, 9), "center": (6, 137, 1, 1)},
    },
}

# Per-style 1x nineslice overrides for themes whose sprite layout or center slices differ.
STYLE_NINESLICE_OVERRIDES: dict[str, StyleMetadata] = {
    "crackhex": {
        "textbox": ROUNDED_TEXTBOX_METADATA,
    },
    "neptune": {
        "textbox": ROUNDED_TEXTBOX_METADATA,
    },
    "windows-11": {
        "textbox": ROUNDED_TEXTBOX_METADATA,
    },
    "windows-11-dark": {
        "textbox": ROUNDED_TEXTBOX_METADATA,
    },
    "input-direction": {
        "button": {
            "states": {
                1: {"source": (1, 1, 11, 9), "center": (2, 2, 8, 6)},
                2: {"source": (1, 12, 11, 9), "center": (2, 13, 8, 6)},
                3: {"source": (1, 23, 11, 9), "center": (2, 24, 8, 6)},
                0: {"source": (1, 34, 11, 9), "center": (2, 35, 8, 6)},
            },
        },
    },
    "windows-7": {
        "button": {
            "states": {
                1: {"source": (1, 1, 11, 21), "center": (4, 4, 5, 15)},
                2: {"source": (1, 24, 11, 21), "center": (4, 27, 5, 15)},
                3: {"source": (1, 47, 11, 21), "center": (4, 50, 5, 15)},
                0: {"source": (1, 70, 11, 21), "center": (4, 73, 5, 15)},
            },
        },
        "textbox": {
            "states": {
                1: {"source": (34, 1, 5, 5), "center": (36, 3, 1, 1)},
                2: {"source": (34, 6, 5, 5), "center": (36, 8, 1, 1)},
                3: {"source": (34, 11, 5, 5), "center": (36, 13, 1, 1)},
                0: {"source": (34, 16, 5, 5), "center": (36, 18, 1, 1)},
            },
        },
        "listbox": {
            "states": {
                1: {"source": (34, 22, 3, 3), "center": (35, 23, 1, 1)},
                2: {"source": (34, 25, 3, 3), "center": (35, 26, 1, 1)},
                3: {"source": (34, 28, 3, 3), "center": (35, 29, 1, 1)},
                0: {"source": (34, 31, 3, 3), "center": (35, 32, 1, 1)},
            },
        },
        "listbox_item": {
            "states": {
                1: {"source": (34, 40, 3, 4), "center": (35, 41, 1, 2)},
                2: {"source": (34, 40, 3, 4), "center": (35, 41, 1, 2)},
                3: {"source": (34, 35, 3, 4), "center": (35, 36, 1, 2)},
                0: {"source": (34, 40, 3, 4), "center": (35, 41, 1, 2)},
            },
        },
        "scrollbar_thumb": {
            "states": {
                1: {"source": (55, 57, 17, 22), "center": (59, 61, 9, 14)},
                2: {"source": (55, 79, 17, 22), "center": (59, 83, 9, 14)},
                3: {"source": (55, 101, 17, 22), "center": (59, 105, 9, 14)},
                0: {"source": (55, 145, 17, 22), "center": (59, 149, 9, 14)},
            },
        },
        "scrollbar_rail": (55, 123, 17, 22),
    },
}

_STATE_ORDER = (1, 2, 3, 0)
_CONTROL_ORDER = ("button", "textbox", "listbox", "listbox_item", "scrollbar_thumb")


@dataclass(frozen=True)
class SpriteKey:
    style_name: str
    source: Rect


def parse_svg_size(svg_path: Path) -> tuple[float, float]:
    """Return the intrinsic (width, height) in pixels declared by an SVG."""
    tree = ET.parse(svg_path)
    root = tree.getroot()

    width_attr = root.attrib.get("width")
    height_attr = root.attrib.get("height")
    if width_attr and height_attr:
        w_match = _NUM_RE.match(width_attr)
        h_match = _NUM_RE.match(height_attr)
        if w_match and h_match:
            return float(w_match.group(1)), float(h_match.group(1))

    viewbox = root.attrib.get("viewBox")
    if viewbox:
        parts = re.split(r"[\s,]+", viewbox.strip())
        if len(parts) == 4:
            return float(parts[2]), float(parts[3])

    raise ValueError(f"Could not determine width/height from {svg_path}")


def get_style_nineslice_metadata(style_name: str, scale: float) -> StyleMetadata:
    """Build scaled source-sheet nineslice metadata for a style."""
    meta = copy.deepcopy(DEFAULT_NINESLICE_METADATA)
    overrides = STYLE_NINESLICE_OVERRIDES.get(style_name)
    if overrides:
        for key, value in overrides.items():
            meta[key] = copy.deepcopy(value)

    def scale_rect(rect: Rect) -> Rect:
        x, y, w, h = rect
        return (
            round(x * scale),
            round(y * scale),
            max(1, round(w * scale)),
            max(1, round(h * scale)),
        )

    for control in _CONTROL_ORDER:
        states = meta[control]["states"]
        for state_key in _STATE_ORDER:
            states[state_key] = {
                "source": scale_rect(states[state_key]["source"]),
                "center": scale_rect(states[state_key]["center"]),
            }
    meta["scrollbar_rail"] = scale_rect(meta["scrollbar_rail"])
    return meta


def _pack_maxrects(
    items: list[tuple[SpriteKey, int, int]], bin_w: int, padding: int
) -> tuple[int, int, dict[SpriteKey, tuple[int, int]]]:
    """Pack rectangles into a fixed-width strip using MaxRects Best-Short-Side-Fit."""
    # Each placed rect reserves `w + padding` x `h + padding`; outer margin is `padding`.
    inner_w = bin_w - padding
    free_rects: list[tuple[int, int, int, int]] = [(padding, padding, inner_w, 10**9)]
    placements: dict[SpriteKey, tuple[int, int]] = {}
    max_bottom = padding

    for key, w, h in items:
        pw = w + padding
        ph = h + padding
        best_score: tuple[int, int, int, int] | None = None
        best_pos: tuple[int, int] | None = None

        for fx, fy, fw, fh in free_rects:
            if pw <= fw and ph <= fh:
                short_side = min(fw - pw, fh - ph)
                long_side = max(fw - pw, fh - ph)
                score = (fy, short_side, long_side, fx)
                if best_score is None or score < best_score:
                    best_score = score
                    best_pos = (fx, fy)

        if best_pos is None:
            raise RuntimeError(f"Failed to place {key} ({w}x{h}) into width {bin_w}")

        px, py = best_pos
        placements[key] = (px, py)
        max_bottom = max(max_bottom, py + ph)

        # Split any free rect overlapping [px, px + pw) x [py, py + ph)
        new_free: list[tuple[int, int, int, int]] = []
        for fx, fy, fw, fh in free_rects:
            if px >= fx + fw or px + pw <= fx or py >= fy + fh or py + ph <= fy:
                new_free.append((fx, fy, fw, fh))
                continue
            if py > fy:
                new_free.append((fx, fy, fw, py - fy))
            if py + ph < fy + fh:
                new_free.append((fx, py + ph, fw, (fy + fh) - (py + ph)))
            if px > fx:
                new_free.append((fx, fy, px - fx, fh))
            if px + pw < fx + fw:
                new_free.append((px + pw, fy, (fx + fw) - (px + pw), fh))

        # Prune free rects fully contained within another free rect
        pruned: list[tuple[int, int, int, int]] = []
        for i, (ax, ay, aw, ah) in enumerate(new_free):
            contained = False
            for j, (bx, by, bw, bh) in enumerate(new_free):
                if i != j and ax >= bx and ay >= by and ax + aw <= bx + bw and ay + ah <= by + bh:
                    contained = True
                    break
            if not contained:
                pruned.append((ax, ay, aw, ah))
        free_rects = pruned

    return bin_w, max_bottom, placements


def pack_sprites(
    sprite_sizes: dict[SpriteKey, tuple[int, int]], padding: int
) -> tuple[int, int, dict[SpriteKey, tuple[int, int]]]:
    """Find a tight atlas width/height and placement for all sprites."""
    items = sorted(
        [(k, w, h) for k, (w, h) in sprite_sizes.items()],
        key=lambda it: (-max(it[1], it[2]), -(it[1] * it[2]), -it[2], -it[1], it[0].style_name, it[0].source),
    )

    min_w = max(w for _, w, _ in items) + 2 * padding
    total_area = sum((w + padding) * (h + padding) for _, w, h in items)
    approx_side = max(min_w, math.ceil(math.sqrt(total_area)))

    # Search candidate widths around the square root of padded area to minimize atlas area.
    low_w = max(min_w, int(approx_side * 0.75))
    high_w = max(low_w + 1, int(approx_side * 1.45))
    step = max(1, (high_w - low_w) // 40)
    candidates = sorted(set(range(low_w, high_w + 1, step)) | {approx_side, high_w})

    best: tuple[int, int, dict[SpriteKey, tuple[int, int]]] | None = None
    best_rank: tuple[int, int] | None = None

    for w in candidates:
        atlas_w, atlas_h, placements = _pack_maxrects(items, w, padding)
        # Shrink width to exact tightest right edge + padding
        tight_w = max(placements[k][0] + sw + padding for k, sw, _ in items)
        rank = (tight_w * atlas_h, abs(tight_w - atlas_h))
        if best_rank is None or rank < best_rank:
            best_rank = rank
            best = (tight_w, atlas_h, placements)

    assert best is not None
    return best


def remap_metadata_to_atlas(
    raw_meta: dict[str, StyleMetadata], placements: dict[SpriteKey, tuple[int, int]]
) -> dict[str, StyleMetadata]:
    """Translate each style's source/center rects into packed atlas coordinates."""
    packed: dict[str, StyleMetadata] = {}

    for style_name, meta in raw_meta.items():
        new_meta: StyleMetadata = {}
        for control in _CONTROL_ORDER:
            new_states: dict[int, dict[str, Rect]] = {}
            for state_key in _STATE_ORDER:
                entry = meta[control]["states"][state_key]
                sx, sy, sw, sh = entry["source"]
                cx, cy, cw, ch = entry["center"]
                px, py = placements[SpriteKey(style_name, (sx, sy, sw, sh))]
                new_states[state_key] = {
                    "source": (px, py, sw, sh),
                    "center": (px + (cx - sx), py + (cy - sy), cw, ch),
                }
            new_meta[control] = {"states": new_states}

        rx, ry, rw, rh = meta["scrollbar_rail"]
        prx, pry = placements[SpriteKey(style_name, (rx, ry, rw, rh))]
        new_meta["scrollbar_rail"] = (prx, pry, rw, rh)
        packed[style_name] = new_meta

    return packed


def _format_lua_rect(rect: Rect) -> str:
    x, y, w, h = rect
    return f"{{x = {x}, y = {y}, width = {w}, height = {h}}}"


def generate_nineslice_lua(packed_meta: dict[str, StyleMetadata]) -> str:
    """Format packed nineslice metadata for all styles as a Lua module."""
    lines = [
        "--",
        "-- Copyright (c) 2027, Mupen64 Organization (https://github.com/mupen64)",
        "--",
        "-- SPDX-License-Identifier: GPL-3.0-or-later",
        "--",
        "-- Auto-generated by scripts/render_styles.py. Do not edit manually.",
        "",
        "---@class StyleNinesliceEntry",
        "---@field button UguiNinesliceMetadata",
        "---@field textbox UguiNinesliceMetadata",
        "---@field listbox UguiNinesliceMetadata",
        "---@field listbox_item UguiNinesliceMetadata",
        "---@field scrollbar_thumb UguiNinesliceMetadata",
        "---@field scrollbar_rail UguiRect",
        "",
        "---@type table<string, StyleNinesliceEntry>",
        "return {",
    ]

    for style_name in sorted(packed_meta):
        meta = packed_meta[style_name]
        lines.append(f"    ['{style_name}'] = {{")
        for control in _CONTROL_ORDER:
            lines.append(f"        {control} = {{")
            lines.append("            states = {")
            states = meta[control]["states"]
            for state_key in _STATE_ORDER:
                entry = states[state_key]
                lines.append(f"                [{state_key}] = {{")
                lines.append(f"                    source = {_format_lua_rect(entry['source'])},")
                lines.append(f"                    center = {_format_lua_rect(entry['center'])},")
                lines.append("                },")
            lines.append("            },")
            lines.append("        },")
        lines.append(f"        scrollbar_rail = {_format_lua_rect(meta['scrollbar_rail'])},")
        lines.append("    },")

    lines.append("}")
    return "\n".join(lines) + "\n"


def detect_backend(requested: str) -> str:
    """Resolve an available SVG-to-PNG rasterizer backend."""
    candidates = (
        ["rsvg-convert", "resvg", "cairosvg", "inkscape"]
        if requested == "auto"
        else [requested]
    )

    for backend in candidates:
        if backend == "cairosvg":
            try:
                __import__("cairosvg")
                return "cairosvg"
            except ImportError:
                continue
        elif shutil.which(backend):
            return backend

    if requested == "auto":
        raise RuntimeError(
            "No SVG-to-PNG renderer found. Install one of: "
            "rsvg-convert (librsvg), resvg, inkscape, or `pip install cairosvg`."
        )
    raise RuntimeError(f"Requested backend '{requested}' is not available.")


def render_svg(
    svg_path: Path, png_path: Path, width: int, height: int, backend: str
) -> None:
    """Rasterize a single SVG file to PNG at the exact target width and height."""
    png_path.parent.mkdir(parents=True, exist_ok=True)

    if backend == "cairosvg":
        import cairosvg  # type: ignore[import-not-found]

        cairosvg.svg2png(
            url=str(svg_path),
            write_to=str(png_path),
            output_width=width,
            output_height=height,
        )
        return

    if backend == "rsvg-convert":
        cmd = [
            "rsvg-convert",
            "--width",
            str(width),
            "--height",
            str(height),
            "--output",
            str(png_path),
            str(svg_path),
        ]
    elif backend == "resvg":
        cmd = [
            "resvg",
            "--width",
            str(width),
            "--height",
            str(height),
            str(svg_path),
            str(png_path),
        ]
    elif backend == "inkscape":
        cmd = [
            "inkscape",
            str(svg_path),
            "--export-type=png",
            f"--export-filename={png_path}",
            f"--export-width={width}",
            f"--export-height={height}",
        ]
    else:
        raise ValueError(f"Unsupported backend: {backend}")

    subprocess.run(cmd, check=True)


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(
        description=(
            "Render all style SVGs in src/res/styles/ into a single tightly "
            "packed PNG atlas with padding and emit Lua nineslice metadata."
        )
    )
    parser.add_argument(
        "--styles-dir",
        type=Path,
        default=DEFAULT_STYLES_DIR,
        help=f"Directory containing <style>.svg files (default: {DEFAULT_STYLES_DIR})",
    )
    parser.add_argument(
        "--atlas-output",
        type=Path,
        default=None,
        help=f"Path to write the packed PNG atlas (default: {DEFAULT_ATLAS_OUTPUT})",
    )
    parser.add_argument(
        "--lua-output",
        type=Path,
        default=None,
        help=f"Path to write the generated Lua nineslice metadata file (default: {DEFAULT_LUA_OUTPUT})",
    )
    parser.add_argument(
        "--padding",
        type=int,
        default=1,
        help="Transparent pixel padding around every packed sprite (default: 1)",
    )
    parser.add_argument(
        "--scale",
        type=float,
        default=1.0,
        help="Scale multiplier applied to each SVG's intrinsic dimensions and nineslice rects (default: 1.0)",
    )
    parser.add_argument(
        "--backend",
        choices=["auto", "rsvg-convert", "resvg", "cairosvg", "inkscape"],
        default="auto",
        help="SVG rasterization backend to use (default: auto)",
    )
    parser.add_argument(
        "--dry-run",
        action="store_true",
        help="Compute packing and print planned outputs without writing files",
    )
    args = parser.parse_args(argv)

    if args.scale <= 0:
        parser.error("--scale must be positive")
    if args.padding < 0:
        parser.error("--padding must be non-negative")

    styles_dir: Path = args.styles_dir.resolve()
    if not styles_dir.is_dir():
        print(f"Error: styles directory not found: {styles_dir}", file=sys.stderr)
        return 1

    svg_files = sorted(styles_dir.glob("*.svg"))
    if not svg_files:
        print(f"No *.svg files found in {styles_dir}", file=sys.stderr)
        return 1

    atlas_path = (
        args.atlas_output.resolve()
        if args.atlas_output is not None
        else styles_dir / "styles.png"
    )
    lua_path = (
        args.lua_output.resolve()
        if args.lua_output is not None
        else styles_dir / "nineslice_metadata.lua"
    )

    raw_meta: dict[str, StyleMetadata] = {}
    sprite_sizes: dict[SpriteKey, tuple[int, int]] = {}

    for svg_path in svg_files:
        style_name = svg_path.stem
        meta = get_style_nineslice_metadata(style_name, args.scale)
        raw_meta[style_name] = meta
        for control in _CONTROL_ORDER:
            for state_key in _STATE_ORDER:
                src = meta[control]["states"][state_key]["source"]
                sprite_sizes[SpriteKey(style_name, src)] = (src[2], src[3])
        rail = meta["scrollbar_rail"]
        sprite_sizes[SpriteKey(style_name, rail)] = (rail[2], rail[3])

    atlas_w, atlas_h, placements = pack_sprites(sprite_sizes, args.padding)
    packed_meta = remap_metadata_to_atlas(raw_meta, placements)

    if args.dry_run:
        print(
            f"[dry-run] Pack {len(sprite_sizes)} sprites from {len(svg_files)} styles "
            f"(scale={args.scale}, padding={args.padding}px) -> {atlas_path} ({atlas_w}x{atlas_h})"
        )
        print(f"[dry-run] Lua metadata -> {lua_path}")
        return 0

    backend = detect_backend(args.backend)
    atlas = Image.new("RGBA", (atlas_w, atlas_h), (0, 0, 0, 0))

    with tempfile.TemporaryDirectory(prefix="sm64_styles_") as tmpdir:
        tmp_root = Path(tmpdir)
        for svg_path in svg_files:
            style_name = svg_path.stem
            base_w, base_h = parse_svg_size(svg_path)
            out_w = max(1, round(base_w * args.scale))
            out_h = max(1, round(base_h * args.scale))
            rendered_png = tmp_root / f"{style_name}.png"
            render_svg(svg_path, rendered_png, out_w, out_h, backend)

            with Image.open(rendered_png) as img:
                rgba = img.convert("RGBA")
                for key, (px, py) in placements.items():
                    if key.style_name != style_name:
                        continue
                    sx, sy, sw, sh = key.source
                    crop = rgba.crop((sx, sy, sx + sw, sy + sh))
                    atlas.paste(crop, (px, py))

    atlas_path.parent.mkdir(parents=True, exist_ok=True)
    atlas.save(atlas_path, format="PNG", optimize=True)

    lua_path.parent.mkdir(parents=True, exist_ok=True)
    lua_path.write_text(generate_nineslice_lua(packed_meta), encoding="utf-8")

    display_atlas = (
        atlas_path.relative_to(REPO_ROOT)
        if atlas_path.is_relative_to(REPO_ROOT)
        else atlas_path
    )
    display_lua = (
        lua_path.relative_to(REPO_ROOT)
        if lua_path.is_relative_to(REPO_ROOT)
        else lua_path
    )
    used_area = sum(w * h for w, h in sprite_sizes.values())
    efficiency = (used_area / (atlas_w * atlas_h)) * 100.0
    print(
        f"Packed {len(sprite_sizes)} sprites from {len(svg_files)} styles -> "
        f"{display_atlas} ({atlas_w}x{atlas_h}, {efficiency:.1f}% fill, {args.padding}px padding)"
    )
    print(f"Generated nineslice metadata ({len(svg_files)} styles) -> {display_lua}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
