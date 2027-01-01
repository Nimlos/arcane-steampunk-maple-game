-- Same control points as the sampled path, in the water plane.
local halo=s:cel("halo",1)
local d="M367 43C293 38 480 39 452 31C426 24 366 26 398 19C423 13 529 21 559 13C593 5 629 8 652 11C703 18 731 7 774 11C774 11 815 15 896 14"
for _,a in ipairs({{14,"air"},{8,"halo"},{4,"bloom"},{1.4,"violet"},{.55,"crest"}}) do
  halo:draw(d,a[2],a[1])
end
