-- Leaf-tailed Dormouse, Bellfruit Orchard. Side profile, russet with violet forks.
-- One 20x16 snarling dormouse in each 64x64 cell. Origin (22,40), feet at (32,56).
local s = px.sprite{w=64, h=64, palette=require("palette")}
local ink = {
  k="outline", m="hair_d", d="hair", r="hair_l", o="skin_d",
  p="skin", a="skin_l", y="brass_l", c="linen_l", b="linen",
  t="rune_d", g="rune", h="rune_l",
  -- Reserve coat_l for the growing tips in the review colour trial.
  v="coat_d", u="coat", f="coat_l",
}

-- The torn edge and hooked point of the leaf carry the silhouette at 1x.
local leaf = {
  "..kkkkk..kk....",
  ".kffuvvkkggkk.k",
  "kfkkkvuhggghgkk",
  "k..kfvkktghggtk",
  "..kfkk...ktthgk",
  "..kk.....k.kttk",
  "...........kgtk",
}
local body = {
  "....kk..kk..",
  "..kkokkkok..",
  ".koporoorokk",
  "korrrdrrrdmk",
  "krrddmrrdmkk",
  "kdddmmdrdmk.",
  "kmmmbrmdmmk.",
  ".kkbbdmmmk..",
  "...kkkkkk...",
}
-- The brow cuts across the gold eye. The dark mouth separates the teeth
-- from the cheek stripe, even at the bottom of the stride.
local head = {
  ".....kkk...",
  "...kkrook..",
  "..kpoookdk.",
  ".krrkkyykkk",
  "kkmmkyymrok",
  "kmkkkbrokk.",
  ".kcckkpmk..",
  ".kcbkork...",
  "..kkkk.....",
}
local ear = {
  "...kkkk.",
  ".kkoppk.",
  "krpordk.",
  "kdddmk..",
}
local foldedEar = {
  "...kkkk",
  ".kkordk",
  "krddmk.",
}

local n=0
local function draw(right,pose,step)
  n=n+1
  local c=s:cel("creature",n)
  local function dot(x,y,col)
    c:px(right and 41-x or 22+x,40+y,ink[col])
  end
  local function stamp(x,y,rows)
    for j,row in ipairs(rows) do
      for i=1,#row do
        local col=row:sub(i,i)
        if col~="." then dot(x+i-1,y+j-1,col) end
      end
    end
  end

  local walk = pose=="patrol"
  local turn = pose=="turn"
  local down = pose=="settle" or pose=="rest"
  local rest = pose=="rest"
  local hit = pose=="flinch" or pose=="brace"
  local lift = walk and step%4>=2
  local y = down and 6 or lift and 4 or 5
  local hx = pose=="flinch" and 1 or 0
  local hy = turn and 3 or down and 6 or hit and 5 or lift and 4 or 5

  if down then
    stamp(12,10,{"....kkk.", "...kuvtk","..kguutk","kkgttvk.","kkkkkk.."})
    if rest then stamp(15,11,{"ktttk","ttttk"}) end
  elseif hit then
    local h = pose=="brace" and 7 or 8
    stamp(12,h,{ "...kkkk.", "..kggufk", ".kggtuuk", "kgttvkk.", "ktkkk...", "kk......" })
    dot(right and 16 or 15,h+1,"h")
  else
    -- The tip trails the bounce of the hips by one pose.
    local lag=walk and ((step+3)%4<2) and 1 or 0
    stamp(13,6,{"....kgk","....ktk","....ktk","...kgk.", "..kgk..","kkgk...","kkk...."})
    stamp(5,lag,leaf)
    if right then stamp(16,2+lag,{"hh"}) else stamp(12,2+lag,{"hh"}) end
  end

  stamp(5,y,body)
  stamp(right and 12 or 8,y+2,{"pp"})
  if turn then
    stamp(4,8,{"krrrmdk","krddmmk","kdmmbbk",".kmmbbk","..kkkkk"})
  end
  stamp(hx,hy,head)
  if hit or down then
    stamp(hx+5,hy,foldedEar)
    stamp(hx+4,hy+3,{"kkkk","rrkk"})
    stamp(hx+1,hy+6,{"kbbkk","kkkkk"})
  else
    stamp(hx+5,hy-1,ear)
    dot(hx+(right and 10 or 8),hy,"a")
    if turn then
      stamp(1,hy+6,{"kcckkk","kcbdmk",".kkddk","..kkk."})
    end
  end

  -- A fork rises from the shoulder. It folds against the fur in recoil.
  if down then
    stamp(9,y+3,{"vuvk","kuv."})
  elseif hit then
    stamp(9,y+1,{"..kfkk","kvuvfk","kukk..","kvk..."})
  else
    stamp(10,y,{"...kfk.","..ku.kf",".kvvku.","kvuuv..","kvk...."})
    -- A second fork follows the jaw up towards the swept-back ear.
    stamp(hx+7,hy+3,{"..f..",".kvk.","kuuvf","v.k.."})
    dot(hx+2,hy+7,"u")
  end

  if walk then
    -- Diagonal pairs alternate four planted samples and four passing samples.
    for i,root in ipairs({5,11}) do
      local near=(step<4)==(i==1)
      local plant=root-2+step%4
      local swing=root+1-step%4
      stamp(swing,12,{near and "krd" or "kor",near and "kdk" or "kpk","kkk"})
      stamp(plant,13,{"krk", near and "kak" or "kok","kkk"})
    end
  elseif turn then
    stamp(4,11,{"kddmk","krmk.","krk..","kak..","kkk.."})
    stamp(10,13,{".dk","kak","kkk"})
  else
    local front = (hit or down) and 2 or 3
    stamp(front,13,{"krk","kak","kkk"})
    stamp(10,13,{".dk","kpk","kkk"})
  end
end

local function clip(name,facing,poses,ticks)
  local first=n+1
  local elapsed,ms=0,0
  for i,pose in ipairs(poses) do
    draw(facing=="right",pose,i-1)
    elapsed=elapsed+ticks[i]
    -- Round cumulative boundaries to preserve the Dewclaw gallery cadence.
    local endMs=math.floor(elapsed*1000/60+0.5)
    s:duration(n,endMs-ms)
    ms=endMs
  end
  s:tag(name.."_"..facing,first,n)
end
for _,facing in ipairs({"left","right"}) do
  clip("idle",facing,{"idle"},{24})
  local stride = {}
  for i=1,8 do stride[i]="patrol" end
  clip("patrol",facing,stride,{2,2,2,2,2,2,2,2})
  clip("turn",facing,{"turn"},{30})
  clip("hurt",facing,{"flinch","brace","idle"},{4,4,4})
  clip("defeat",facing,{"flinch","settle","rest"},{4,8,30})
end
return s
