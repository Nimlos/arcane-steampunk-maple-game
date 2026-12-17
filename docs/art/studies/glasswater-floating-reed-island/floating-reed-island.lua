-- Floating reed island: original 80x80 side-on scenery study, healthy wild mana.
-- Root crown (40,40). Static; behind patrols, never a landing platform.
local curves = require('arcane.curves')
local s = px.sprite{w=80,h=80,palette=require('palette')}
s:tag('Static',1,1)
s:duration(1,1000)
local c = s:cel('island',1)
local function curve(a,b,d,e,k)
  c:path(curves.cubic(a,b,d,e,32),k,false)
end
-- Cold reflected light in the threads of peat, even on the shadow side.
local roots = {
 {{22,39},{19,43},{24,44},{21,49}},
 {{28,39},{25,49},{31,47},{28,59}},
 {{32,41},{35,49},{28,56},{33,64}},
 {{37,42},{35,47},{39,49},{35,54}},
 {{45,41},{49,48},{43,50},{47,60}},
 {{51,39},{49,46},{57,48},{52,55}},
 {{56,37},{59,41},{54,43},{57,46}},
}
for _,p in ipairs(roots) do
 curve(p[1],p[2],p[3],p[4],'pants_l')
end
c:path({{27,45},{24,48},{24,52}},'iron',false)
c:path({{32,52},{34,55},{34,58}},'iron',false)
c:path({{46,46},{49,49},{49,52}},'iron',false)
-- Fine blades bow out from three separate crowns.
for _,p in ipairs({
 {27,39,16,30},{30,38,21,27},{34,39,29,25},{37,40,41,23},
 {40,40,49,26},{46,39,57,29},{50,37,62,33},{26,39,13,35},
}) do
 local x,y,u,v=table.unpack(p)
 curve({x,y},{x,y-5},{u,v-3},{u,v},'rune_d')
 curve({x-1,y},{x-1,y-4},{u,v-4},{u,v},'rune')
end
-- Plumes turn with the breeze. Each seed head has a sunlit comb
-- and a few grains hanging under the spine.
local plume = {
 '..h....h.....',
 '..gh..hg..h..',
 '...gg.hgggggh',
 '.hgggggbb..gg',
 '..ggbb..g....',
 '.gb.g........',
 'gb...........',
}
local grain = {h='linen_l',g='brass_l',b='brass'}
local function reed(x,y,u,v,dir,head)
 curve({x,y},{x,y-10},{u-dir*4,v+5},{u,v},'brass')
 for j,row in ipairs(head) do
  for i,key in row:gmatch('()([hgb])') do
   c:px(u+dir*(i-1),v+j-#head,grain[key])
  end
 end
end
local small = {'...h.....','.h.gghgh.','..ggbb.gg','.gg.g....','gb.......'}
reed(30,38,21,26,-1,small)
reed(34,39,30,19,-1,small)
reed(34,38,38,14,1,plume)
reed(39,39,48,20,1,plume)
reed(46,38,57,27,1,small)

-- A crooked knot of roots with gaps under each side shoot.
c:path({{21,38},{29,40},{36,38},{41,41},{48,38},{56,37}},'iron',false)
local moss = {s='rune_d',m='linen_d',g='brass',y='brass_l',l='linen',t='rune'}
local function tuft(x,y)
 c:grid(x,y,{
  '...y..t...',
  '.l.gy.g..y',
  '..ygmgg.g.',
  'tgggmmygm.',
  '.mtmssmssm',
  '..smsst.s.',
  '..s.ss..s.',
  '....s.....',
 },moss)
end
tuft(19,34)
tuft(25,30)
tuft(29,35)
tuft(37,37)
tuft(49,31)
tuft(44,35)
c:path({{20,38},{15,37},{13,38}},'linen',false)
c:path({{57,36},{61,35},{63,36}},'brass_l',false)
c:path({{35,38},{38,42},{40,44},{40,48}},'coat_l',false)
c:path({{46,38},{41,43},{40,46}},'coat_l',false)
-- A bright filament gathers into the drop. Keep the pointed neck
-- and leave clear water between the belly and the nearest roots.
c:grid(37,46,{
 '...v...',
 '...v...',
 '...l...',
 '..vl...',
 '..vlv..',
 '.vhlv..',
 '.vhlvv.',
 'vhhllvc',
 'vhlvvvc',
 'vlvvvvc',
 '.vvvvc.',
 '..vlv..',
},{v='coat_l',c='coat',h='rune_l',l='linen_l'})
c:line(35,51,36,49,'coat_l')
c:px(46,52,'coat_l')
return s
