import json,math,os
exec(open('iso.py').read())
G=json.load(open('g100.json'))['g']
B='#1193FF';N='#03192E';W='#F6F8FB'
INF=70
def round_cone(px,py,ax,ay,bx,by,r1,r2):
    # general round cone between a (r1) and b (r2)
    bax,bay=bx-ax,by-ay;l2=bax*bax+bay*bay;rr=r1-r2;a2=l2-rr*rr;il2=1/l2
    pax,pay=px-ax,py-ay;y=pax*bax+pay*bay;z=y-l2
    xx=(pax*l2-bax*y);xy=(pay*l2-bay*y);x2=xx*xx+xy*xy;y2=y*y*l2;z2=z*z*l2
    k=math.copysign(1,rr)*rr*rr*x2
    if math.copysign(1,z)*a2*z2>k: return math.sqrt(x2+z2)*il2-r2
    if math.copysign(1,y)*a2*y2<k: return math.sqrt(x2+y2)*il2-r1
    return (math.sqrt(x2*a2*il2)+y*rr)*il2-r1
def letter_i(cx,head=(1320,240),body_top=(880,150),body_bot=(300,265),k=200):
    f=lambda x,y:smin(round_cone(x,y,cx,body_bot[0],cx,body_top[0],body_bot[1],body_top[1]),math.hypot(x-cx,y-head[0])-head[1],k)
    loop=contour(f,cx-330,-60,cx+330,head[0]+head[1]+60,300)
    return to_path(loop,2)
def build(track=20):
    x=0;parts=[]
    for ch in 'kıth':
        if ch=='ı': xi=x
        parts.append((ch,x));x+=G[ch]['adv']+track+INF
    b=G['ı']['bounds'];cx=xi+(b[0]+b[2])/2
    return dict(parts=parts,i=letter_i(cx),cx=cx,width=x-track-INF+INF)
L=build()
def letters(fill):
    return ''.join(f'<path transform="translate({px:.1f} 0)" d="{G[ch]["d"]}" fill="{fill}" stroke="{fill}" stroke-width="{INF}" stroke-linejoin="round"/>' for ch,px in L['parts'] if ch!='ı')
TOP=1650;PAD=90
VB=f'{-PAD} {-TOP} {L["width"]+2*PAD:.0f} {TOP+PAD+40}'
def wm(mode='two',fg=W,ink=N,bg=None):
    bgr=f'<rect x="-9999" y="-9999" width="99999" height="99999" fill="{bg}"/>' if bg else ''
    if mode=='two':
        g=f'<linearGradient id="kiG" gradientUnits="userSpaceOnUse" x1="0" y1="1250" x2="0" y2="1000"><stop offset="0" stop-color="{B}"/><stop offset="1" stop-color="{fg}"/></linearGradient>'
        body=f'<g transform="scale(1 -1)">{letters(fg)}<path d="{L["i"]}" fill="url(#kiG)"/></g>'
    else:
        g='';body=f'<g transform="scale(1 -1)">{letters(ink)}<path d="{L["i"]}" fill="{ink}"/></g>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{VB}" width="1200" role="img" aria-label="Kith"><title>Kith</title><defs>{g}</defs>{bgr}{body}</svg>'
# icon
def icon_shape():
    Wc=(372,668,232);Bc=(690,334,178)
    def f(x,y):
        a=math.hypot(x-Wc[0],y-Wc[1])-Wc[2];b=math.hypot(x-Bc[0],y-Bc[1])-Bc[2]
        n=round_cone(x,y,Wc[0],Wc[1],Bc[0],Bc[1],120,62)
        return smin(smin(a,n,150),b,150)
    return to_path(contour(f,0,0,1024,1024,320),3),Wc,Bc
IP,Wc,Bc=icon_shape()
def icon(bg=N,two=True,rx=0):
    g=f'<linearGradient id="kiI" gradientUnits="userSpaceOnUse" x1="{Wc[0]}" y1="{Wc[1]}" x2="{Bc[0]}" y2="{Bc[1]}"><stop offset=".55" stop-color="{W}"/><stop offset=".8" stop-color="{B}"/></linearGradient>'
    return f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1024 1024" width="1024" height="1024"><title>Kith</title><defs>{g}</defs><rect width="1024" height="1024" rx="{rx}" fill="{bg}"/><path d="{IP}" fill="{"url(#kiI)" if two else W}"/></svg>'
if __name__=='__main__':
    os.makedirs('v3',exist_ok=True)
    open('v3/kith-wordmark.svg','w').write(wm())
    open('v3/kith-wordmark-noche.svg','w').write(wm('mono',ink=N))
    open('v3/kith-wordmark-blanco.svg','w').write(wm('mono',ink='#FFFFFF'))
    open('v3/kith-icono.svg','w').write(icon())
    open('v3/kith-icono-una-tinta.svg','w').write(icon(bg=B,two=False))
    # silhouettes
    vw=L['width']+2*PAD;vh=TOP+PAD+40
    sil=lambda inner,vb,w,h:f'<svg xmlns="http://www.w3.org/2000/svg" viewBox="{vb}" width="{w}" height="{h}"><rect x="-9999" y="-9999" width="99999" height="99999" fill="#000"/>{inner}</svg>'
    H=round(2048*vh/vw)
    open('v3/h_word.svg','w').write(sil(f'<g transform="scale(1 -1)">{letters("#fff")}<path d="{L["i"]}" fill="#fff"/></g>',VB,2048,H))
    open('v3/t_word.svg','w').write(sil(f'<g transform="scale(1 -1)"><circle cx="{L["cx"]}" cy="1330" r="270" fill="#fff"/></g>',VB,2048,H))
    open('v3/h_icon.svg','w').write(sil(f'<path d="{IP}" fill="#fff"/>','0 0 1024 1024',1024,1024))
    open('v3/t_icon.svg','w').write(sil(f'<circle cx="{Bc[0]}" cy="{Bc[1]}" r="{Bc[2]+30}" fill="#fff"/>','0 0 1024 1024',1024,1024))
    print(H)
    html='<!doctype html><html><body style="margin:0;background:#000;display:grid;grid-template-columns:1fr 1fr;gap:10px;padding:10px">'+f'<div style="grid-column:span 2;background:{N};padding:20px">{wm()}</div><div style="background:{B};padding:20px">{wm("mono",ink=N).replace("width=\"1200\"","width=\"620\"")}</div><div style="padding:20px;background:#111"><img src="data:image/svg+xml;utf8,{icon(rx=230).replace("#","%23").replace(chr(34),chr(39))}" width="380"></div></body></html>'
    open('v3/f.html','w').write(html)
