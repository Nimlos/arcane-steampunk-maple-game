"""Build the seven-screen studio proof from the original UI studies."""
import base64
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[2]
BASE = 'ce80c342498082a7d6bebbe36fbced46910adaf0'
SCREENS = ['inventory-02','skills-03','journal-03','hud-06','map-01','professions-03','social-02']
assets = {}


def uri(data, mime='image/png'):
    return 'data:'+mime+';base64,'+base64.b64encode(data).decode()


def source(name):
    if name.startswith('images/'):
        # The concept bitmap loaders still gate initialisation. Give them a
        # tiny local image. No flattened concept pixels enter the assembly.
        return 'parent.art.trim.src'
    path = (ROOT/'docs/ui/previews'/name).resolve()
    assets[path.stem] = uri(path.read_bytes())
    return f'parent.art["{path.stem}"].src'


def screen(name, index):
    text = (ROOT/'docs/ui/previews'/f'{name}.html').read_text()
    text = re.sub(r"\.src='([^']+)'",lambda m:'.src='+source(m[1]),text)
    text = re.sub(r'<canvas width="\d+" height="\d+"','<canvas width="640" height="360"',text)
    text = text.replace('native=false','native=true').replace('Georgia, serif','Cabinet, serif')
    text = text.replace('c.drawImage(art,0,0,640,360)','underlay()')
    if index == 0:
        text = text.replace('tab=4','tab=0').replace("inventory=false;go('gear')","change(0)").replace("inventory=false;return go('gear')","return change(0)")
        text = text.replace("'B','Character'","'B','Gear'").replace('B opens Character. Click Inventory or press I to return.','B returns to Gear.').replace('Character and Inventory are','Inventory is')
        text = text.replace("word('★',x+5,y+5,13,gold,'center')","cell('goods',12,x+6,y+5,28)")
        text = text.replace('word(i===0?"Gear":s',"""cell('goods',13+i,x+w/2,47,28);word(i===0?"Gear":s""")
        text = text[:text.index(' for(const [x,w] of [[4,336]')]+' framePanel(4,336);framePanel(345,291);\n'+text[text.index(' const a=bags[tab]'):]
        text = text.replace('box(x,51,w-2,26','box(x,42,w-2,35').replace('x+w/2,47,28','x+w/2,51,28').replace('x+w/2-1,64','x+w/2-1,68')
        text = text.replace("word('Safe to sell',","word('Bulk sale skips favourites',614,145,10,dim,'right');word('Safe to sell',")
    if index == 1:
        text = text.replace('c.drawImage(hud,205,172','c.drawImage(parent.art.reedbank,180,166')
    if index == 2:
        text = re.sub('  c.drawImage[(]hud,.*\n  c.drawImage[(]sceneArt,.*','  field();',text)
        text = text.replace("word((n+1)+'.',16,y+9,11,gold,'center')","cell('marks',n,16,y+9,20)")
        text = text.replace('String(n+1),v===null',"'',v===null").replace(' questList(index);',""" pins.forEach((v,n)=>cell('marks',v===null?3:n,32+n*33,265,20));
 for(let j=0;j<3;j++)cell('marks',4+j,26,107+j*38,20);
 questList(index);""")
        text = text.replace("word('Speak with',","cell('marks',8,449,126,20);cell('marks',7,413,184,20);word('Speak with',")
        text = text.replace("word(String(pos+1),312,y+18,11,gold,'center')","cell('marks',pos,312,y+18,20)")
        text = text.replace('word(title,x+w/2,y+h/2','word(title,x+w/2+(x===15?8:0),y+h/2')
        text = text.replace('ready=true;reset()', 'ready=true;reset();if(parent.quest){openQuest(parent.quest);parent.quest=0}')
    if index == 3:
        text = text.replace('c.drawImage(scene,0,0,640,360)','field()').replace("word((i+1)+'.',x+9.5,y+9,11,'#ffde87')","cell('marks',i,x+9,y+9,20)")
        text = text.replace("Quest log · Q","Journal · Q").replace('to open the log. Use ← and → to browse and Esc to close.', 'to open the Journal. Select HUD above to return.')
        text = text.replace('openLog=!openLog;if(openLog)play(false);draw()', 'parent.quest=selected+1;parent.location.hash="journal"').replace('selected=h[4];openLog=true;play(false);draw()', 'selected=h[4];logToggle()')
        text = text.replace('301,274','301,270').replace('302,275','302,271').replace('320,280.5','320,276.5')
        text = text.replace("word('38',180,217", "word('38',180,207").replace('162,230','162,218').replace('163,231','163,219')
    if index == 4:
        text = text.replace('if(level<2)p.drawImage(src,0,level?551:0,1254,level?702:546,0,0,1254,702);','if(level<2)return;')
        text = text.replace('c.drawImage(paper,','c.drawImage(level===2?paper:level?parent.art.region:parent.art.world,')
        text = re.sub(r"word\(portal\?'●'.*","cell('markers',portal?0:level===2?1:level===1?[2,3,4,5][j]:[6,2][j],x,y,20);",text)
    if index == 5:
        for i in ['a','r','lesson']:
            text = text.replace(f'icon({i}[1],',f'icon({i},')
        text = text.replace("word(on?'◆':'◇',28,y+13,11,on?mint:'#94899f','center')","cell('tools',25+j,28,y+13,24);if(on)word('◆',131,y+13,9,mint,'center')")
        text = text.replace("word('Universal',","cell('tools',25,30,81,24);word('Universal',").replace("word(town?'Brassworks trainer'","cell('tools',32,193,89,24);word(town?'Brassworks trainer'")
        text = text.replace("symbol([nodes[i][1]],397,y-10,20,2)","cell('tools',i,407,y,24)")
        text = text.replace("cell('tools',25,30,81,24);","").replace("!job,13);","!job,13);cell('tools',25,30,81,24);")
    if index == 6:
        text = text.replace('seal(190,y+19,current)',"seal(190,y+19,job===4?9:people.includes(v)&&online?people.indexOf(v):8)")
        text = text.replace(' const a=list(),n=a.length,i=sel',""" tabs.forEach((_,j)=>cell('seals',10+j,30,154+j*32,24));
 const a=list(),n=a.length,i=sel""")
        text = text.replace("word(title,x+w/2,y+h/2","word(title,x+w/2+(x===16?8:0),y+h/2")
    css = (HERE/'frame.css').read_text().replace('FONTDATA',font)
    text = text.replace('</style>',css+'</style>',1)
    js = (HERE/'assembly.js').read_text()
    return text.replace('</script>',f'\nconst screenIndex={index};\n{js}\n</script>',1)


font = uri((ROOT/'internal/uiparts/fonts/LiberationSerif-Bold.ttf').read_bytes(),'font/ttf')
for path in ['character-icons/equipment','inventory-02-goods/goods','journal-03-marks/marks',
             'skills-03-actions/actions','social-02-seals/seals','settings-01-trim/trim','settings-01-warning/warning',
             'hud-06-console/console','hud-06-reedbank/reedbank','glasswater-ordinary-Dewclaw/dewclaw',
             'professions-03-tools/tools','map-01-world/world','map-01-region/region','map-01-markers/markers']:
    file = ROOT/'docs/art/studies'/(path+'.png')
    assets[file.stem] = uri(file.read_bytes())
frames = [screen(name,i) for i,name in enumerate(SCREENS)]
baseline = [uri(subprocess.check_output(['git','show',f'{BASE}:reviews/{n}/v1/concept.png'],cwd=ROOT)) for n in range(121,128)]
data = json.dumps([assets,frames,baseline],ensure_ascii=False).replace('</','<\\/')
page = (HERE/'gallery.html').read_text().replace('/*DATA*/',data)
page += '<details><summary>Font licence</summary><pre>'+(ROOT/'internal/uiparts/fonts/COPYRIGHT-fonts-liberation.txt').read_text()+'</pre></details>'
Path(sys.argv[1] if len(sys.argv)>1 else '/tmp/art-studio-seven.html').write_text(page)
