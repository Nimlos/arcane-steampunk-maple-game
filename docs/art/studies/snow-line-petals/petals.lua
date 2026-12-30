-- Snow Line, 88 x 46. A gust lifts ten wildflower petals above the snow.
local p={table.unpack((require("palette")))}
for _,v in ipairs({
  {"rose","#fa7887"},{"fold","#c84e74"},{"blush","#ffd0b5"},
  {"gold","#ffbf41"},{"ochre","#d77545"},{"sun","#fff299"}
}) do p[#p+1]=v end
local s=px.sprite{w=88,h=46,duration=100,palette=p}
local function round(x) return math.floor(x+.5) end

-- Release, last cel, stem x, reach, lift, turn offset, colour.
local stems={
  {1,12, 4,68,36,0,"rose"}, {1,10,10,72,21,2,"gold"},
  {1,11,16,43,29,4,"rose"}, {2,10, 8,30,34,1,"gold"},
  {2,12,20,63,13,5,"rose"}, {2, 9,13,38,12,0,"gold"},
  {3,11, 5,22,25,3,"rose"}, {3,12,18,55,26,2,"gold"},
  {4,10, 9,28,15,4,"gold"}, {4,11,15,39,20,1,"rose"}
}
for f=1,12 do
  local c=s:cel("Petals",f)
  for _,stem in ipairs(stems) do
    local start,last,root,reach,lift,phase,colour=table.unpack(stem)
    if f>=start and f<=last then
      local t=(f-start)/(last-start)
      local turn=f-start+phase
      local x=root+round(reach*t)
      local y=41-round(lift*t*(2.55-1.65*t)+2*math.sin(turn*1.1))
      local light=colour=="rose" and "blush" or "sun"
      local dark=colour=="rose" and "fold" or "ochre"
      c:px(x,y,colour)
      if f<last then
        local d=turn%6<3 and 1 or -1
        c:px(x+d,y,dark)
        if turn%3~=2 and f+1<last then
          c:px(x,y-1,light)
          c:px(x-d,y-1,colour)
          if turn%3==0 then
            c:px(x-d,y,dark)
            c:px(x+d,y-1,colour)
          end
        end
      end
    end
  end
end
s:tag("Loop",1,12)
return s
