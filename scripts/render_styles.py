#!/usr/bin/env python3
#
# Copyright (c) 2026, Mupen64 Organization (https://github.com/mupen64)
#
# SPDX-License-Identifier: GPL-3.0-or-later
#

"""Batch-convert style SVG sprite sheets under src/res/styles into PNGs and Lua nineslice metadata."""

from __future__ import annotations

import argparse
import copy
import re
import shutil
import subprocess
import sys
import xml.etree.ElementTree as ET
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parent.parent
DEFAULT_STYLES_DIR = REPO_ROOT / "src" / "res" / "styles"
DEFAULT_LUA_OUTPUT = DEFAULT_STYLES_DIR / "nineslice_metadata.lua"

_NUM_RE = re.compile(r"^\s*([0-9]+(?:\.[0-9]+)?)")

# Base 1x nineslice metadata for the standard 106x270 sprite sheet layout.
# Visual state keys match ugui.visual_states: 1=normal, 2=hovered, 3=active, 0=disabled.
Rect = tuple[int, int, int, int]
StateSlice = dict[str, Rect]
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
    """Build scaled nineslice metadata for a style."""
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


def _format_lua_rect(rect: Rect) -> str:
    x, y, w, h = rect
    return f"{{x = {x}, y = {y}, width = {w}, height = {h}}}"


def generate_nineslice_lua(style_names: list[str], scale: float) -> str:
    """Format nineslice metadata for all styles as a Lua module."""
    lines = [
        "--",
        "-- Copyright (c) 2026, Mupen64 Organization (https://github.com/mupen64)",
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

    for style_name in style_names:
        meta = get_style_nineslice_metadata(style_name, scale)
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
            "Batch-convert style.svg sprite sheets in src/res/styles/ "
            "back to style.png at their declared pixel dimensions and "
            "emit Lua nineslice metadata."
        )
    )
    parser.add_argument(
        "--styles-dir",
        type=Path,
        default=DEFAULT_STYLES_DIR,
        help=f"Directory containing style subdirectories (default: {DEFAULT_STYLES_DIR})",
    )
    parser.add_argument(
        "--output-dir",
        type=Path,
        default=None,
        help="Optional output root directory (default: write style.png alongside each style.svg)",
    )
    parser.add_argument(
        "--lua-output",
        type=Path,
        default=None,
        help=f"Path to write the generated Lua nineslice metadata file (default: {DEFAULT_LUA_OUTPUT})",
    )
    parser.add_argument(
        "--no-lua",
        action="store_true",
        help="Skip generating the Lua nineslice metadata file",
    )
    parser.add_argument(
        "--style",
        action="append",
        dest="styles",
        default=None,
        help="Specific style directory name(s) to render (repeatable; default: all)",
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
        help="Print planned conversions without writing files",
    )
    args = parser.parse_args(argv)

    if args.scale <= 0:
        parser.error("--scale must be positive")

    styles_dir: Path = args.styles_dir.resolve()
    if not styles_dir.is_dir():
        print(f"Error: styles directory not found: {styles_dir}", file=sys.stderr)
        return 1

    all_svg_files = sorted(styles_dir.glob("*/style.svg"))
    svg_files = all_svg_files
    if args.styles:
        wanted = set(args.styles)
        svg_files = [p for p in svg_files if p.parent.name in wanted]

    if not svg_files:
        print(f"No style.svg files found in {styles_dir}", file=sys.stderr)
        return 1

    backend = args.backend if args.dry_run else detect_backend(args.backend)

    for svg_path in svg_files:
        style_name = svg_path.parent.name
        base_w, base_h = parse_svg_size(svg_path)
        out_w = max(1, round(base_w * args.scale))
        out_h = max(1, round(base_h * args.scale))

        if args.output_dir is not None:
            png_path = args.output_dir.resolve() / style_name / "style.png"
        else:
            png_path = svg_path.with_suffix(".png")

        if args.dry_run:
            print(f"[dry-run] {style_name}: {svg_path.name} -> {png_path} ({out_w}x{out_h})")
            continue

        render_svg(svg_path, png_path, out_w, out_h, backend)
        display_path = (
            png_path.relative_to(REPO_ROOT)
            if png_path.is_relative_to(REPO_ROOT)
            else png_path
        )
        print(f"Rendered {style_name}: {out_w}x{out_h} -> {display_path}")

    if not args.no_lua:
        if args.lua_output is not None:
            lua_path = args.lua_output.resolve()
        elif args.output_dir is not None:
            lua_path = args.output_dir.resolve() / "nineslice_metadata.lua"
        else:
            lua_path = styles_dir / "nineslice_metadata.lua"

        all_style_names = [p.parent.name for p in all_svg_files]
        if args.dry_run:
            print(
                f"[dry-run] lua metadata ({len(all_style_names)} styles, scale={args.scale}) -> {lua_path}"
            )
        else:
            lua_path.parent.mkdir(parents=True, exist_ok=True)
            lua_path.write_text(
                generate_nineslice_lua(all_style_names, args.scale), encoding="utf-8"
            )
            display_lua = (
                lua_path.relative_to(REPO_ROOT)
                if lua_path.is_relative_to(REPO_ROOT)
                else lua_path
            )
            print(f"Generated nineslice metadata ({len(all_style_names)} styles) -> {display_lua}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
