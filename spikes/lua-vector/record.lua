-- A second backend for the subset used in these two rooms. Keep Pixelaite's
-- palette, frame/tag logic and layer ordering. Replace the canvas before
-- the first cel is allocated. Coordinates refer to pixel centres.
local S = getmetatable(px.sprite{w=1,h=1})
local C = {}
C.__index = C
local fmt = string.format
local function num(n)
  if n%1==0 then return tostring(math.floor(n)) end
  return (fmt("%.2f",n):gsub("0+$",""):gsub("%.$",""))
end
function S:cel(name,i)
  i = i or 1
  self:_layer(name)
  while #self.frames<i do
    self.frames[#self.frames+1]={duration=self.frames[#self.frames].duration,cels={}}
  end
  local t=self.frames[i].cels
  if not t[name] then
    t[name]=setmetatable({sprite=self,layer=name,w=self.w,h=self.h},C):clear()
  end
  return t[name]
end
function C:clear()
  self.ops,self.count,self.dots={},0,0
  return self
end
function C:copy_from(other)
  self.ops={}
  for i,v in ipairs(other.ops) do self.ops[i]=v end
  self.count,self.dots=other.count,other.dots
  return self
end

-- fill, stroke, or both. Erasures become holes in a clip around earlier marks.
function C:draw(d,col,width,fill)
  local p=col and assert(self.sprite.palette[self.sprite.palette_index[col]],col)
  self.count=self.count+1
  self.ops[#self.ops+1]={d,p and p.hex,width or 0,fill or not width}
  return self
end
function C:fill(x,y,w,h,col)
  if w>0 and h>0 then
    self:draw("M"..num(x-.5).." "..num(y-.5).."h"..num(w).."v"..num(h).."h-"..num(w).."Z",col)
  end
  return self
end
function C:px(x,y,col)
  self.dots=self.dots+1
  return self:fill(math.floor(x+.5),math.floor(y+.5),1,1,col)
end
function C:line(x,y,u,v,col)
  return self:draw("M"..num(x).." "..num(y).."L"..num(u).." "..num(v),col,1)
end
local function chain(points)
  local parts={}
  for i,p in ipairs(points) do parts[i]=num(p[1]).." "..num(p[2]) end
  return "M"..table.concat(parts," ")
end
function C:path(points,col,closed)
  if #points>1 then self:draw(chain(points)..(closed and "Z" or ""),col,1) end
  return self
end
function C:poly(points,col) return self:draw(chain(points).."Z",col,1,true) end
function C:ellipse(x,y,rx,ry,col,filled)
  if rx<=0 or ry<=0 then return self end
  if filled then rx,ry=rx+.4,ry+.4 end
  local arc="a"..num(rx).." "..num(ry).." 0 1 0 "
  local d="M"..num(x-rx).." "..num(y)..arc..num(rx*2).." 0"..arc..num(-rx*2).." 0Z"
  return self:draw(d,col,filled and 0 or 1,filled)
end
function C:circle(x,y,r,col,filled) return self:ellipse(x,y,r,r,col,filled) end
function C:grid(x,y,rows,map)
  if stamp and stamp(self,x,y,rows,map) then return self end
  for j,row in ipairs(rows) do
    for i=1,#row do
      local ch=row:sub(i,i)
      if ch~="." and ch~=" " then self:px(x+i-1,y+j-1,assert(map[ch])) end
    end
  end
  return self
end
function C:outline(col)
  -- A widened copy behind the existing paths, before subsequent stamps.
  local old=self.ops
  self.ops={}
  for _,o in ipairs(old) do self:draw(o[1],col,o[3]+1.8,o[4]) end
  for _,o in ipairs(old) do self.ops[#self.ops+1]=o end
  self.count=self.count-#old
  return self
end

local function emit(ops,prefix)
  local out={}
  local i=1
  while i<=#ops do
    local p=ops[i]
    local paths={p[1]}
    i=i+1
    while i<=#ops do
      local q=ops[i]
      if q[2]~=p[2] or q[3]~=p[3] or q[4]~=p[4] or #paths>=512 then break end
      paths[#paths+1]=q[1]
      i=i+1
    end
    local d=table.concat(paths)
    if not p[2] then
      local id=prefix..i
      out={fmt('<clipPath id="%s"><path clip-rule="evenodd" d="M-1 -1H4096V4096H-1Z%s"/></clipPath><g clip-path="url(#%s)">',id,d,id),table.concat(out),'</g>'}
    else
      local stroke=p[3]>0 and fmt(' stroke="%s" stroke-width="%s"',p[2],num(p[3])) or ""
      out[#out+1]=fmt('<path fill="%s"%s d="%s"/>',p[4] and p[2] or "none",stroke,d)
    end
  end
  return table.concat(out)
end
function S:svg(frame,prefix)
  local result,count,dots={},0,0
  for i,name in ipairs(self.layers) do
    local c=self.frames[frame].cels[name]
    if c then
      result[#result+1]=emit(c.ops,prefix..i.."-")
      count,dots=count+c.count,dots+c.dots
    end
  end
  return '<g transform="translate(.5 .5)" stroke-linejoin="round" stroke-linecap="round">'..table.concat(result)..'</g>',count,dots
end
