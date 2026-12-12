import json,os
exec(open('wm2.py').read().split("if __name__=='__main__':")[0])
exec(open('iso.py').read())
OUT='/Users/aaangel/Developer/ClaudexNova/brand/kith-by-nova/logo'
os.makedirs(OUT,exist_ok=True)
L=build(gap=420,k=190)
open(f'{OUT}/kith-wordmark.svg','w').write(svg(L))
open(f'{OUT}/kith-wordmark-noche.svg','w').write(svg(L,mode='mono',ink=N))
open(f'{OUT}/kith-wordmark-blanco.svg','w').write(svg(L,mode='mono',ink='#FFFFFF'))
# icon C (gota que cae) default, E alternative
def icon_path(circles,k): return to_path(contour(field_fn(circles,k),0,0,1024,1024,320),3)
IC={'C':([(390,650,245),(690,350,118)],200),'E':([(392,640,228),(684,356,150)],120),'A':([(400,630,230),(672,368,150)],180)}
paths={k:icon_path(*v) for k,v in IC.items()}
def icon_svg(key,bg=N,two=True,rx=0):
    c=IC[key][0];(ax,ay,_),(bx,by,_)=c[0],c[-1]
    g=f'<linearGradient id="kiI" gradientUnits="userSpaceOnUse" x1="{ax}" y1="{ay}" x2="{bx}" y2="{by}"><stop offset=".45" stop-color="{W}"/><stop offset=".8" stop-color="{B}"/></linearGradient>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><title>Kith</title><defs>{g}</defs><rect width="1024" height="1024" rx="{rx}" fill="{bg}"/><path d="{paths[key]}" fill="{"url(#kiI)" if two else W}"/></svg>'
open(f'{OUT}/kith-icono.svg','w').write(icon_svg('C'))
open(f'{OUT}/kith-icono-alt.svg','w').write(icon_svg('E'))
open(f'{OUT}/kith-icono-una-tinta.svg','w').write(icon_svg('C',bg=B,two=False))
# silhouettes for the shader
top=L['top']+80;h=top+80;wd=L['width']+160
def sil(inner,vb): return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="2048" height="{round(2048*float(vb.split()[3])/float(vb.split()[2]))}"><rect x="-99999" y="-99999" width="199999" height="199999" fill="#000"/>{inner}</svg>'
vb=f'-80 {-top:.0f} {wd:.0f} {h:.0f}'
open('h_word.svg','w').write(sil(f'<g transform="scale(1 -1)" fill="#fff">{L["letters"]}<path d="{L["i"]}"/></g>',vb))
open('t_word.svg','w').write(sil(f'<g transform="scale(1 -1)" fill="#fff"><circle cx="{L["cx"]}" cy="{L["dy"]+30}" r="{L["rdot"]*1.05}"/></g>',vb))
open('h_icon.svg','w').write(sil(f'<path d="{paths["C"]}" fill="#fff"/>','0 0 1024 1024'))
open('t_icon.svg','w').write(sil(f'<circle cx="700" cy="340" r="170" fill="#fff"/>','0 0 1024 1024'))
json.dump(dict(wordVB=vb,icon=paths,i=L['i'],letters=L['letters']),open('paths.json','w'))
print(vb)
