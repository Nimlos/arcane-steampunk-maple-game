"""Running pixelaite's px.lua on scripts under assets/, with assets/ on the require path."""

from pathlib import Path

from lupa import lua54

from artkit.context import ArtContext


class ArtError(Exception):
    pass


def lua_to_py(v):
    if lua54.lua_type(v) == "table":
        keys = list(v.keys())
        if keys and all(isinstance(k, int) for k in keys):
            return [lua_to_py(v[k]) for k in sorted(keys)]
        if not keys:
            return []
        return {k: lua_to_py(v[k]) for k in keys}
    return v


def runtime(ctx: ArtContext):
    if not ctx.px_lua.exists():
        raise ArtError(f"px.lua not found at {ctx.px_lua}: run `git submodule update --init`, or set PIXELAITE_PX")
    lua = lua54.LuaRuntime(unpack_returned_tuples=True)
    lua.globals().px = lua.execute(ctx.px_lua.read_text())
    lua.globals().ASSETS_PATH = f"{ctx.assets.as_posix()}/?.lua;"
    lua.execute("package.path = ASSETS_PATH .. package.path")
    return lua


def relative(ctx: ArtContext, path: Path) -> str:
    try:
        return str(path.resolve().relative_to(ctx.root))
    except ValueError:
        return str(path)


def run_sprite(ctx: ArtContext, script: Path, seed: int | None = None) -> dict:
    """The sprite's export() as Python data: w, h, palette, layers, frames.

    With `seed`, Lua's math.random is seeded with it first, so the lint can
    run a script with two seeds and catch art that depends on randomness.
    """
    lua = runtime(ctx)
    # The two seed checks can run within one second. Keep clocks and file
    # input out of the drawing API so a render cannot depend on either.
    lua.execute("""
        -- No native code and no bytecode: loadlib could dlopen any committed file, and a
        -- binary chunk can corrupt the VM. Only Lua source from assets/ can be required.
        local load_text, loadfile_text, searchpath = load, loadfile, package.searchpath
        package.searchers = {package.searchers[1], function(name)
            local path, err = searchpath(name, package.path)
            if not path then return "\\n\\t" .. err end
            return assert(loadfile_text(path, "t")), path
        end}
        -- Forward env only when given: an explicit nil env would leave the chunk no globals.
        load = function(chunk, name, _, ...) return load_text(chunk, name, "t", ...) end
        package.loadlib = nil
        os, io, python, debug, dofile, loadfile = nil, nil, nil, nil, nil, nil
        package.loaded.os, package.loaded.io, package.loaded.python, package.loaded.debug = nil, nil, nil, nil
        package.path, package.cpath = ASSETS_PATH, ""
    """)
    if seed is not None:
        lua.globals().math.randomseed(seed)
    name = relative(ctx, script)
    try:
        sprite = lua.execute(script.read_text())
    except lua54.LuaError as e:
        raise ArtError(f"Lua error in {name}: {e}") from None
    if sprite is None or lua54.lua_type(sprite) != "table" or sprite.export is None:
        raise ArtError(f"{name} must return a px sprite")
    try:
        return lua_to_py(sprite.export(sprite))
    except lua54.LuaError as e:
        raise ArtError(f"Lua error exporting {name}: {e}") from None


def load_palette(ctx: ArtContext) -> dict[str, str]:
    """Name to lowercase #rrggbb, from assets/palette.lua."""
    lua = runtime(ctx)
    try:
        entries = lua_to_py(lua.eval('(require("palette"))'))
    except lua54.LuaError as e:
        raise ArtError(f"Lua error in assets/palette.lua: {e}") from None
    return {name: hex_.lower() for name, hex_ in entries}


def load_skeleton(ctx: ArtContext) -> dict | None:
    """The character contract from assets/skeleton.lua, or None when there is none."""
    if not (ctx.assets / "skeleton.lua").exists():
        return None
    lua = runtime(ctx)
    try:
        sk = lua.eval('(require("skeleton"))')
        frames = lua_to_py(sk.frames)
        return {
            "w": sk.W, "h": sk.H,
            "order": lua_to_py(sk.order),
            "frames": frames,
            "tags": lua_to_py(sk.tags),
            "anchors": [lua_to_py(sk.anchors(f)) for f in range(1, len(frames) + 1)],
        }
    except lua54.LuaError as e:
        raise ArtError(f"Lua error in assets/skeleton.lua: {e}") from None
