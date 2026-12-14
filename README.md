# dnsdist Lua stubs example

Two pages of the dnsdist reference, [eBPF](https://www.dnsdist.org/reference/ebpf.html)
and [Key Value Store](https://www.dnsdist.org/reference/kvs.html), ported to Lua
definition files. The same files feed the Sphinx docs and give script authors
completion and type checking in editors that use LuaLS.

[dnsdist-pages](https://github.com/taminomara/dnsdist-pages) is a variant that
moves the page prose into the Lua files as well, leaving one `autoobject` per
RST page.

Ported from pdns commit `7514919` (2026-12-10).

## Layout

```
lua/            Definition files: the source of truth for the API.
  ebpf.lua
  kvs.lua
  not_ported.lua  Empty declarations of types from other pages.
docs/           Sphinx project. Pages keep their prose; each directive
                becomes `.. autofunction::` or `.. autoclass::`.
example/        A user script that type-checks against `lua/`.
```

## Build

With [uv](https://docs.astral.sh/uv/) installed:

```console
$ make html    # builds into _build/html; warnings are errors
$ make serve   # serves on http://127.0.0.1:8000, rebuilds when docs/ or lua/ change
```

Without uv, install the dependencies from `pyproject.toml` and pass
`SPHINXBUILD=sphinx-build SPHINXAUTOBUILD=sphinx-autobuild` to `make`.

The first build downloads LuaLS 3.19.4, pinned with `lua_ls_version` in
`docs/conf.py`, into `~/.cache/sphinx-lua-ls`. Links to pages that aren't
ported go to dnsdist.org through intersphinx.

To see editor support, open `example/` in an editor with LuaLS. Its
`.luarc.json` adds `../lua` as a library. The language server's checker
reports the two mistakes at the end of `example/dnsdist.lua`:

```console
$ cd example && lua-language-server --check=.
dnsdist.lua:9:1 [Warning] This function requires 2 argument(s) but instead it is receiving 1. (missing-parameter)
dnsdist.lua:10:34 [Warning] Cannot assign `string` to parameter `integer`. (param-type-mismatch)
```

## How the RST maps to stubs

| dnsdist RST | Lua definition file |
|---|---|
| `.. function:: f(a [, b=1]) -> T` | `function f(a, b) end` with `--- @param b? integer ... Default is 1.` and `--- @return T` |
| `:param int x:`, `str`, `bool` | `--- @param x integer`, `string`, `boolean` |
| `str or list of str` | `string\|string[]` |
| `.. class:: C` with nested `.. method:: m()` | `--- @class C`, `local C = {}`, `function C:m() end` |
| Bullet list of `options` keys | `--- @class FooOptions` with `--- @field key? type description` |
| Extra signatures with version notes | `--- !doc signature: (...): T --(before 1.7.0)` |
| Description, `versionadded`, `versionchanged`, roles | Copied as-is: comments are RST |

`newBPFFilter` shows the last row: editors only see the current
options-table signature, while the docs also list the two older ones with
their version notes.

Methods render without `self` (`hide-self` in `lua_ls_default_options`).

## Doc fixes made while porting

Typed parameters make these mismatches visible:

- `KeyValueLookupKeySourceIP`: `includePort` was documented but missing from
  the signature, and typed `int` although it's a boolean.
- `newCDBKVStore`: the parameter was documented as `refreshDelays`, while the
  signature says `refreshDelay`.
- `BPFFilter:addRangeRule` and `BPFFilter:rmRangeRule`: the parameter was named
  `Netmask` (with name and type swapped in `rmRangeRule`); it's `netmask` now.
- `BPFFilter:blockQName` and `unblockQName`: `versionchanged` was indented at
  class level, so the method descriptions rendered inside the version note.

These are in the C++ bindings but not in the docs, and are left out of the
stubs:

- `BPFFilter:block` and `BPFFilter:blockQName` take an optional `action`.
- `DynBPFFilter:block(address, seconds)` isn't documented.
- `BPFFilter:getStats` and `lsRangeRule` return strings, and
  `KeyValueStore:reload` returns a boolean.

## Known rough edges

- `!doc signature:` lines also show up as text in editor hovers.
- The docs build uses LuaLS. EmmyLua 0.25.1 exports top-level global
  functions without their parameter docs, and most of dnsdist's API is
  global functions.
- The eBPF page links to ``:doc:`dnsdist:advanced/ebpf` `` instead of
  `../advanced/ebpf`, because this example lives outside the dnsdist tree.
