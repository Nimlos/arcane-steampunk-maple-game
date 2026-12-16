-- Sparse bank vegetation; original 48x48 side-on study.
-- Ground anchor (24,48), screen y226; behind action, parallax 1.0.
local s = px.sprite{w=48,h=48,palette=require('palette')}
local curves = require('arcane.curves')
local motion = require('arcane.motion')
local seed = {b='brass', g='brass_l', l='linen_l'}

-- Each spray ends at the stem attachment. Stagger the lit tips along
-- the upper arc and leave blue water visible between the seedlets.
local tall = {
  '.........ll..',
  '......l.ggggl',
  '....l.gg.b...',
  '...lg.ggbggl.',
  '..l.ggb.g....',
  '..gggbgggl...',
  '.l.gbg.......',
  '.ggbgggl.....',
  'l.gb.g.......',
  'ggbggl.......',
  '.gb..........',
  '.bg..........',
  '.b...........',
}
local left = {
  'll........',
  '..gg.l....',
  '.ggbgg....',
  '...gbg.l..',
  '..gggbgg..',
  '.....gb.l.',
  '....ggbgg.',
  '......gb..',
  '.....ggbg.',
  '.......gb.',
  '........b.',
}
local short = {
  '.......ll..',
  '....l.ggggl',
  '...lggb....',
  '..gggbggl..',
  '.l.gb......',
  '.ggbggl....',
  'l.gb.......',
  '.gbgg......',
  '.b.........',
}
local function draw(frame,t)
  local c=s:cel('vegetation',frame):clear()
  local function reed(root,x,y,dx,head,attach)
    -- Only the upper stem bends. Translate the head intact to avoid flicker.
    local stem=curves.cubic({root,47},{root,38},{root,y+5},{x+dx,y},40)
    c:path(stem,'brass',false)
    c:grid(x+dx-attach,y-#head+1,head,seed)
  end
  reed(12,10,21,motion.bob(t,1),left,8)
  reed(15,18,17,motion.bob(t-0.06,2),tall,1)
  reed(33,35,27,motion.bob(t-0.14,1),short,1)
  local dx=motion.bob(t-0.18,1)
  c:line(35,47,35,41,'brass')
  c:path(curves.cubic({35,41},{35,36},{39+dx,29},{44+dx,30},32),'brass',false)
  c:grid(39+dx,28,{'...l.g.','..ggggl','.gbgg..','gggg.l.','gb.....'},seed)
  -- Single-pixel folded blades meet the stems only at their roots.
  c:path({{12,45},{9,40},{7,35}},'brass_d',false)
  c:path({{15,45},{18,39},{20,33}},'brass',false)
  c:path({{33,45},{29,41},{27,37}},'brass_d',false)
  c:path({{35,45},{39,43},{42,39}},'brass',false)
  c:line(7,35,8,38,'brass')
  c:line(20,33,19,36,'brass_l')
  c:line(27,37,28,39,'brass')
  c:px(42,39,'brass_l')
  for _,x in ipairs({12,15,33,35}) do c:px(x,47,'outline') end
  -- Low violet blooms: all petals below ordinary Dewclaw eye height.
  local function bloom(x,y)
    c:line(x,y+1,x,47,'brass_d')
    c:line(x-1,47,x+2,47,'outline')
    c:grid(x-2,y-1,{'.LL..','LLcLo','.LcLo','..oo.'},
      {o='outline',c='coat',L='coat_l'})
    c:px(x,y,'linen')
  end
  bloom(6,43); bloom(19,42); bloom(39,43)
end
draw(1,0)
motion.loop(s,'BankReeds',32,125,draw)
return s
