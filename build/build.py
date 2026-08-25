#!/usr/bin/env python3
"""
Purp build script.

Combines every module under src/ into a single loadstring-ready Luau file.
Each module uses `require("path/Module")` (string literal, relative or
absolute) which this script resolves and rewrites to an internal require.

The resulting file returns the Purp library table:

    local Purp = loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/arena/01a03983-purplib/build/purplib.lua"
    ))()

Usage:
    python build.py [--output path]
"""
from __future__ import annotations

import argparse
import datetime
import os
import re
import sys

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SRC = os.path.join(ROOT, "src")
DEFAULT_OUT = os.path.join(ROOT, "build", "purplib.lua")

# require("...")  with single or double quotes, optional whitespace
REQUIRE_RE = re.compile(
    r'''require\s*\(\s*(?P<q>['"])(?P<path>[^'"]+)(?P=q)\s*\)'''
)


def find_modules() -> dict[str, str]:
    """Return {module_name: absolute_path} for every .lua file under src."""
    modules: dict[str, str] = {}
    for dirpath, _dirs, files in os.walk(SRC):
        for name in files:
            if not name.endswith(".lua"):
                continue
            full = os.path.join(dirpath, name)
            rel = os.path.relpath(full, SRC)
            # Normalize separators and drop the extension
            module = rel.replace(os.sep, "/")[: -len(".lua")]
            if module.endswith("/init"):
                module = module[: -len("/init")]
            if module == "init":
                module = "init"
            modules[module] = full
    return modules


def resolve(from_module: str, target: str, all_modules: dict[str, str]) -> str:
    """Resolve a require path to an absolute module name."""
    if target.startswith("."):
        base = os.path.dirname(from_module).replace("/", os.sep)
        candidate = os.path.normpath(os.path.join(base, target))
        resolved = candidate.replace(os.sep, "/")
    else:
        resolved = target
    if resolved in all_modules:
        return resolved
    init_variant = resolved.rstrip("/") + "/init"
    if init_variant in all_modules:
        return init_variant
    raise KeyError(
        f"Cannot resolve require '{target}' from module '{from_module}' "
        f"(looked for '{resolved}'). Known modules: {sorted(all_modules)}"
    )


def transform_module(name: str, path: str, all_modules: dict[str, str]) -> str:
    with open(path, "r", encoding="utf-8") as f:
        source = f.read()

    def replace(match: re.Match) -> str:
        target = match.group("path")
        resolved = resolve(name, target, all_modules)
        return f'__purp_require("{resolved}")'

    return REQUIRE_RE.sub(replace, source)


HEADER = """\
--[[
    Purp - Modern Roblox UI Library
    Build: {build_time}
    Modules: {count}

    Loadstring / direct-load build. Returns the Purp table.
        local Purp = loadstring(game:HttpGet(
            "https://raw.githubusercontent.com/n7xRqLm4Wk9/purplib/arena/01a03983-purplib/build/purplib.lua"
        ))()

    Source & documentation: https://github.com/n7xRqLm4Wk9/purplib
--]]

return (function()
local __PURP_MODULES = {{}}
local __PURP_CACHE = {{}}
local function __purp_require(name)
    local cached = __PURP_CACHE[name]
    if cached ~= nil then
        return cached
    end
    local factory = __PURP_MODULES[name]
    if factory == nil then
        error("Purp: module not found: " .. tostring(name), 2)
    end
    local result = factory(__purp_require)
    __PURP_CACHE[name] = result
    return result
end
"""

FOOTER = """
return __purp_require("init")
end)()
"""


def build() -> str:
    modules = find_modules()
    if "init" not in modules:
        raise SystemExit("src/init.lua is required as the entry point")

    header = HEADER.format(
        build_time=datetime.datetime.utcnow().strftime("%Y-%m-%d %H:%M UTC"),
        count=len(modules),
    )
    chunks = [header]
    for name in sorted(modules):
        transformed = transform_module(name, modules[name], modules)
        chunks.append(
            f'__PURP_MODULES["{name}"] = function(__purp_require)\n{transformed}\nend\n'
        )
    chunks.append(FOOTER)
    return "".join(chunks)


def main() -> int:
    parser = argparse.ArgumentParser(description="Build the Purp UI library")
    parser.add_argument("--output", "-o", default=DEFAULT_OUT,
                        help="Output path (default: build/purplib.lua)")
    args = parser.parse_args()

    bundled = build()
    os.makedirs(os.path.dirname(args.output), exist_ok=True)
    with open(args.output, "w", encoding="utf-8") as f:
        f.write(bundled)
    print(f"Built {args.output} ({len(bundled)} bytes)")
    return 0


if __name__ == "__main__":
    sys.exit(main())
