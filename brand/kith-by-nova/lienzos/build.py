import json,math,sys
def mb(r1,r2,d,v,hs=2.4):
    PI=math.pi
    if d<=abs(r1-r2) or d>r1+r2*2.5: return None
    u1=math.acos((r1*r1+d*d-r2*r2)/(2*r1*d)) if d<r1+r2 else 0
    u2=math.acos((r2*r2+d*d-r1*r1)/(2*r2*d)) if d<r1+r2 else 0
    ms=math.acos((r1-r2)/d)
    a1=u1+(ms-u1)*v;a2=-u1-(ms-u1)*v;a3=PI-u2-(PI-u2-ms)*v;a4=-PI+u2+(PI-u2-ms)*v
    P=lambda cx,a,r:(cx+r*math.cos(a),r*math.sin(a))
    p1,p2,p3,p4=P(0,a1,r1),P(0,a2,r1),P(d,a3,r2),P(d,a4,r2)
    tot=r1+r2;dd=math.dist(p1,p3);d2=min(v*hs,dd/tot)*min(1,d*2/tot)
    H=lambda p,a,r:(p[0]+r*math.cos(a),p[1]+r*math.sin(a))
    h1,h2,h3,h4=H(p1,a1-PI/2,r1*d2),H(p2,a2+PI/2,r1*d2),H(p3,a3+PI/2,r2*d2),H(p4,a4-PI/2,r2*d2)
    return [p1,h1,h3,p3,p4,h4,h2,p2]
def neck_path(c1,r1,c2,r2,v):
    d=math.dist(c1,c2);ang=math.atan2(c2[1]-c1[1],c2[0]-c1[0])
    pts=mb(r1,r2,d,v)
    if not pts: return ''
    ca,sa=math.cos(ang),math.sin(ang)
    T=lambda p:(c1[0]+p[0]*ca-p[1]*sa,c1[1]+p[0]*sa+p[1]*ca)
    q=[T(p) for p in pts];f=lambda p:f'{p[0]:.1f} {p[1]:.1f}'
    return f'M{f(q[0])}C{f(q[1])} {f(q[2])} {f(q[3])}L{f(q[4])}C{f(q[5])} {f(q[6])} {f(q[7])}Z'
def circ(c,r): return f'M{c[0]-r:.1f} {c[1]:.1f}a{r} {r} 0 1 0 {2*r} 0a{r} {r} 0 1 0 {-2*r} 0Z'
G=json.load(open(sys.argv[1]))['g']
def wordmark(track=-30,rdot=200,d=470,v=0.7,cap=None):
    # font units, y up -> we flip with transform
    x=0;parts=[]
    def place(ch):
        nonlocal x
        g=G[ch];parts.append((x,g));x+=g['adv']+track
    place('k');xi=x;place('ı');place('t');place('h')
    gi=G['ı'];b=gi['bounds'];cx=xi+(b[0]+b[2])/2;sw=(b[2]-b[0]);rc=sw/2;cyc=b[3]-rc
    dot=(cx,cyc+d)
    neck=neck_path((cx,cyc),rc,dot,rdot,v)
    letters=''.join(f'<path transform="translate({px:.1f} 0)" d="{g["d"]}"/>' for px,g in parts)
    return dict(letters=letters,neck=neck,dot=circ(dot,rdot),dotc=dot,cap=(cx,cyc),rc=rc,width=x-track,top=dot[1]+rdot,neckmid=(cyc+d/2))
