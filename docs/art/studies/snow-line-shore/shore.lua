-- Snow Line. Side view of wind-carved snow across the lake shore, 640 x 72.
local palette = {table.unpack((require("palette")))}
for _,p in ipairs({
  {"shade","#bfc0e7"},{"violet","#cfceef"},
  {"frost","#dedbf6"},{"snow","#eae6fb"},{"blush","#f9edf8"},
  {"sun","#fff7ef"},{"glint","#fffdf9"}
}) do palette[#palette+1]=p end
local s=px.sprite{w=640,h=72,palette=palette}
local c=s:layer("shore")

-- Each knot sets the crest, width of light and depth of the lee shadow.
local function sweep(knots,tones)
  for i=2,#knots do
    local a,b=knots[i-1],knots[i]
    for x=a[1],b[1]-1 do
      local t=(x-a[1])/(b[1]-a[1])
      local function mix(k)
        return a[k]+t*(b[k]-a[k])
      end
      local y=math.floor(mix(2)+.5)
      local w,d=mix(3),mix(4)
      local angle=x*math.pi/320
      local flurry=1.6*math.sin(9*angle)+.65*math.sin(21*angle)+.35*math.sin(48*angle)
      local function paint(offset,col)
        local top=y+math.max(0,math.floor(offset+.5))
        if top<72 then c:fill(x,top,1,72-top,col) end
      end
      paint(0,tones[1])
      paint(w*.29,tones[2])
      paint(w+.5*flurry,tones[3])
      paint(w+d*.48+flurry,tones[4])
      paint(w+d+flurry,tones[5])
    end
  end
end
sweep({
  {0,9,7,9},{27,10,5,9},{62,17,1,4},{98,21,3,6},{126,22,6,6},
  {153,27,2,6},{190,30,1,6},{237,32,1,4},{281,29,6,8},{302,29,2,8},
  {336,32,2,6},{401,30,4,8},{444,25,9,6},{480,23,4,6},{512,24,1,3},
  {543,21,4,4},{596,12,8,7},{625,9,7,9},{640,9,7,9}
},{"sun","blush","frost","violet","shade"})
sweep({
  {0,29,2,5},{51,31,2,7},{80,30,7,9},{113,26,10,8},{146,25,7,8},
  {167,27,3,8},{187,33,1,7},{214,37,2,5},{300,39,2,6},{367,36,6,6},
  {407,33,5,6},{461,33,2,4},{525,30,5,8},{559,25,9,10},{581,24,6,9},
  {604,26,3,7},{640,29,2,5}
},{"blush","snow","frost","violet","shade"})
sweep({
  {0,37,12,11},{38,38,10,10},{121,43,6,8},{169,43,5,8},{230,42,7,12},
  {318,44,3,10},{387,41,6,8},{423,39,9,8},{466,38,7,9},{512,41,4,9},
  {572,42,7,12},{622,37,12,11},{640,37,12,11}
},{"blush","snow","frost","violet","frost"})

-- Shallow scoops with a glint along their lower rim.
for _,p in ipairs({
  {16,22,18},{50,25,8},{115,36,12},{141,34,6},{189,41,9},
  {294,37,13},{414,31,14},{471,29,8},{521,38,17},{596,20,12},
  {37,54,23},{70,53,9},{172,49,21},{260,55,33},{301,54,8},
  {399,50,16},{441,47,10},{531,56,28},{573,53,6},{613,48,13}
}) do
  local x,y,w=table.unpack(p)
  c:fill(x,y,w,1,y<43 and "shade" or "violet")
  c:fill(x+w//3,y+1,w//2,1,"snow")
  c:fill(x-5,y+1,3,1,"blush")
  c:fill(x+1,y+1,w//4,1,"glint")
end
return s
