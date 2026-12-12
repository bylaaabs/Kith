import json,math
exec(open('iso.py').read())
G=json.load(open('g60.json'))['g']
B='#1193FF';N='#03192E';W='#F6F8FB'
def seg_sdf(px,py,ax,ay,bx,by,r):
    vx,vy=bx-ax,by-ay;t=max(0,min(1,((px-ax)*vx+(py-ay)*vy)/(vx*vx+vy*vy)))
    return math.hypot(px-(ax+vx*t),py-(ay+vy*t))-r
def build(track=-30,rdot=215,gap=430,k=170):
    x=0;parts=[]
    for ch in 'kıth':
        if ch=='ı': xi=x
        parts.append((ch,x));x+=G[ch]['adv']+track
    b=G['ı']['bounds'];cx=xi+(b[0]+b[2])/2;rc=(b[2]-b[0])/2
    y0=b[1]+rc;y1=b[3]-rc;dy=y1+gap
    f=lambda px,py:smin(seg_sdf(px,py,cx,y0,cx,y1,rc),math.hypot(px-cx,py-dy)-rdot,k)
    loop=contour(f,cx-rdot-60,b[1]-40,cx+rdot+60,dy+rdot+60,260)
    idp=to_path(loop,2)
    letters=''.join(f'<path transform="translate({px:.1f} 0)" d="{G[ch]["d"]}"/>' for ch,px in parts if ch!='ı')
    return dict(letters=letters,i=idp,cx=cx,dy=dy,y1=y1,rdot=rdot,width=x-track,top=dy+rdot)
def svg(L,mode='two',fg=W,ink=N,pad=80,bg=None):
    top=L['top']+pad;h=top+pad;wd=L['width']+2*pad
    bgr=f'<rect x="{-pad}" y="{-top:.0f}" width="{wd:.0f}" height="{h:.0f}" fill="{bg}"/>' if bg else ''
    if mode=='two':
        g=f'<linearGradient id="kiG" gradientUnits="userSpaceOnUse" x1="0" y1="{L["dy"]-L["rdot"]*0.15:.0f}" x2="0" y2="{L["y1"]+60:.0f}"><stop offset="0" stop-color="{B}"/><stop offset="1" stop-color="{fg}"/></linearGradient>'
        body=f'<g transform="scale(1 -1)"><g fill="{fg}">{L["letters"]}</g><path d="{L["i"]}" fill="url(#kiG)"/></g>'
    else:
        g='';body=f'<g transform="scale(1 -1)" fill="{ink}">{L["letters"]}<path d="{L["i"]}"/></g>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{-pad} {-top:.0f} {wd:.0f} {h:.0f}" width="{wd/8:.0f}" height="{h/8:.0f}" role="img" aria-label="Kith"><title>Kith</title><defs>{g}</defs>{bgr}{body}</svg>'
if __name__=='__main__':
    cells=''
    for o,l in [(dict(),'gap 430 · k 170'),(dict(gap=400,k=220),'más pegado, cuello gordo'),(dict(gap=470,k=150),'algo más suelto'),(dict(gap=380,k=260,rdot=225),'casi hundido')]:
        L=build(**o);cells+=f'<div class="c"><img src="data:image/svg+xml;utf8,{svg(L,bg=N).replace("#","%23").replace(chr(34),chr(39))}" width="620"><span>{l}</span></div>'
    L=build(gap=400,k=220)
    cells+=f'<div class="c" style="background:#1193FF"><img src="data:image/svg+xml;utf8,{svg(L,mode="mono",ink=N).replace("#","%23").replace(chr(34),chr(39))}" width="620"><span>una tinta</span></div>'
    open('w.html','w').write('<!doctype html><html><head><meta charset="utf-8"><style>body{margin:0;background:#000;padding:10px;font:13px sans-serif;color:#AAD8FF;display:grid;grid-template-columns:repeat(2,1fr);gap:10px}.c{background:#111;border-radius:14px;padding:10px;display:flex;flex-direction:column;align-items:center;gap:6px}</style></head><body>'+cells+'</body></html>')
