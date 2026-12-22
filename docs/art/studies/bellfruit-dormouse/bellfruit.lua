-- Bellfruit Orchard. Three independent 16x16 props in side elevation.
-- The bright fork opens to reveal a heavy violet core beneath the rind.
local s=px.sprite{w=16,h=16,palette=require("palette")}
local ink={
  k="outline", r="leather_l", o="brass_d",
  g="brass", y="brass_l", c="linen_l", v="coat_d", u="coat", f="coat_l",
}
local fruit={
  ".........kkk....",
  "........krggkk..",
  ".......krkkyyok.",
  ".......kk..kkk..",
  ".....kkygkk.....",
  "....kycyyggk....",
  "....kcyyyggk....",
  "....kyyyggok....",
  "...kyyyggggok...",
  "...kyygggggok...",
  "..kyyggogygook..",
  ".kyyggoogyggook.",
  ".kggokgygokgoogk",
  "..kkk.kkkk.kkkk.",
}
local function draw(frame,tag,mark)
  local c=s:cel("bellfruit",frame)
  for j,row in ipairs(fruit) do
    for i=1,#row do
      local x,y=i-1,j
      local key=row:sub(i,i)
      if mark[j] then
        local over=mark[j]:sub(i,i)
        if over~="" and over~=" " then key=over end
      end
      if key~="." then c:px(x,y,ink[key]) end
    end
  end
  s:duration(frame,1000)
  s:tag(tag,frame,frame)
end
draw(1,"ripe",{})
draw(2,"tainted",{
  [6]="         f",
  [7]="     f  uk",
  [8]="     kuvk",
  [9]="      vu",
  [10]="      kuvf",
  [11]="       v",
  [12]="       k",
})
draw(3,"bitten",{
  [5]="......k",
  [6]=".......kvf",
  [7]="........uk",
  [8]="......kvu",
  [9]="...kuuvuf",
  [10]="    uvvvuf",
  [11]="    vuu v",
  [12]="   fuv  k",
  [13]="   ku",
  [14]=" kvuvk",
})
return s
