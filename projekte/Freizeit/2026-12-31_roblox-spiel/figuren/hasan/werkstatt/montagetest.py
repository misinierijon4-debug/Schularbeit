import json,struct,ctypes as ct
from pathlib import Path
gl=json.load(open("Hasan.gltf"))
lib=ct.CDLL('liblua5.4.so.0')
lib.luaL_newstate.restype=ct.c_void_p
L=ct.c_void_p(lib.luaL_newstate())
lib.luaL_openlibs(L)
def run(program):
 if lib.luaL_loadstring(L,program) or lib.lua_pcallk(L,0,0,0,0,None):
  lib.lua_tolstring.restype=ct.c_char_p
  raise Exception(lib.lua_tolstring(L,-1,None))
mock=b"""
local mt={}
mt.__index=mt
mt.__add=function(a,b)return Vector3.new(a.X+b.X,a.Y+b.Y,a.Z+b.Z)end
mt.__mul=function(a,b) if type(b)=='number' then return Vector3.new(a.X*b,a.Y*b,a.Z*b) else return a+b end end
function mt:ToObjectSpace(b) return b+self*-1 end
Vector3={new=function(a,b,c) return setmetatable({X=a or 0,Y=b or 0,Z=c or 0},mt)end}
CFrame={new=function(a,b,c)if type(a)=='table' then return a end return Vector3.new(a,b,c)end,Angles=function()return Vector3.new()end}
Color3={fromRGB=Vector3.new}
Enum={Material={Neon=1},HumanoidRigType={R15=1},HumanoidDisplayDistanceType={None=0}}
local all={}
Instance={new=function(class)
 local a={class=class}
 function a:IsA(v)return v==class end
 function a:GetChildren()return {}end
 function a:FindFirstChildOfClass()return nil end
 function a:Clone()local c=Instance.new(class);c.Name=self.Name;return c end
 table.insert(all,a);return a
end}
workspace={}
local source=Instance.new("Model")
function source:IsDescendantOf()return true end
function source:GetBoundingBox()return {Position=Vector3.new()},Vector3.new(3,10,3)end
local entries={}
function source:GetDescendants()return entries end
local sel={Get=function()return {source}end, Set=function(self,v)self.res=v[1]end}
game={GetService=function()return sel end}
""" + ('for _,v in ipairs({'+','.join('"'+n["name"]+'"' for n in gl['nodes'])+'}) do local p=Instance.new("MeshPart");p.Name=v;table.insert(entries,p)end\n').encode()
run(mock+Path('Montage.luau').read_bytes()+b"""
local nr={}
for _,o in ipairs(all)do
 nr[o.class]=(nr[o.class] or 0)+1
 if o.class=='Motor6D' then
   local d=o.Part0.CFrame+o.C0+(o.Part1.CFrame+o.C1)*-1
   assert(math.abs(d.X)+math.abs(d.Y)+math.abs(d.Z)<.00001)
 end
 if o.class=='WeldConstraint' then assert(o.Part0 and o.Part1) end
end
assert(sel.res.Name=='Hasan' and nr.Motor6D==6 and nr.WeldConstraint==9 and nr.PointLight==1 and nr.Part==7)
print('Montage mit Testobjekten OK')
""")
