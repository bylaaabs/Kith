import sys,json
from fontTools.ttLib import TTFont
from fontTools.varLib.instancer import instantiateVariableFont
from fontTools.pens.svgPathPen import SVGPathPen
from fontTools.pens.boundsPen import BoundsPen
rond=float(sys.argv[1]); wght=float(sys.argv[2])
f=TTFont('../allo/AlloVariable.woff2')
inst=instantiateVariableFont(f,{'wght':wght,'ROND':rond,'opsz':32},inplace=False)
gs=inst.getGlyphSet(); cmap=inst.getBestCmap(); upm=inst['head'].unitsPerEm
out={'upm':upm,'g':{}}
for ch in 'kitıh':
    gn=cmap[ord(ch)]; g=gs[gn]
    p=SVGPathPen(gs); g.draw(p); b=BoundsPen(gs); g.draw(b)
    out['g'][ch]={'d':p.getCommands(),'adv':g.width,'bounds':b.bounds}
# kerning not needed
print(json.dumps(out))
