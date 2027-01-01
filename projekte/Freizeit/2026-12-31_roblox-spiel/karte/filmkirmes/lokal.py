"""Lua-5.4-Lauf für die portablen Luau-Module ohne Roblox-Objekte."""
import ctypes as c
import sys
l=c.CDLL('liblua5.4.so.0')
l.luaL_newstate.restype=c.c_void_p
l.lua_tolstring.restype=c.c_char_p
s=c.c_void_p(l.luaL_newstate())
l.luaL_openlibs(s)
code='''
local function require(p) return dofile((p:gsub("^%.%./%.%./",""))..".luau") end
'''+open(sys.argv[1]).read()
if l.luaL_loadstring(s,code.encode()) or l.lua_pcallk(s,0,0,0,0,None):
    raise RuntimeError(l.lua_tolstring(s,-1,None).decode())
