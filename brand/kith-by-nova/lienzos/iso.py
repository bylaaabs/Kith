import math
def smin(a,b,k):
    h=max(k-abs(a-b),0.0)/k
    return min(a,b)-h*h*k*0.25
def field_fn(circles,k):
    def f(x,y):
        d=None
        for (cx,cy,r) in circles:
            v=math.hypot(x-cx,y-cy)-r
            d=v if d is None else smin(d,v,k)
        return d
    return f
def contour(f,x0,y0,x1,y1,n=360):
    sx=(x1-x0)/n;sy=(y1-y0)/n
    V=[[f(x0+i*sx,y0+j*sy) for i in range(n+1)] for j in range(n+1)]
    segs={}
    def ip(a,b,va,vb):
        t=va/(va-vb);return (a[0]+(b[0]-a[0])*t,a[1]+(b[1]-a[1])*t)
    edges=[]
    for j in range(n):
        for i in range(n):
            P=[(x0+i*sx,y0+j*sy),(x0+(i+1)*sx,y0+j*sy),(x0+(i+1)*sx,y0+(j+1)*sy),(x0+i*sx,y0+(j+1)*sy)]
            v=[V[j][i],V[j][i+1],V[j+1][i+1],V[j+1][i]]
            pts=[]
            for a in range(4):
                b=(a+1)%4
                if (v[a]<0)!=(v[b]<0): pts.append(((j,i,a) if a<2 else None,ip(P[a],P[b],v[a],v[b])))
            if len(pts)==2: edges.append((pts[0][1],pts[1][1]))
            elif len(pts)==4: edges.append((pts[0][1],pts[1][1]));edges.append((pts[2][1],pts[3][1]))
    # stitch
    key=lambda p:(round(p[0],3),round(p[1],3))
    adj={}
    for a,b in edges:
        adj.setdefault(key(a),[]).append(b);adj.setdefault(key(b),[]).append(a)
    start=edges[0][0];loop=[start];prev=None;cur=start
    for _ in range(len(edges)+2):
        nb=[p for p in adj[key(cur)] if prev is None or key(p)!=key(prev)]
        if not nb: break
        nxt=nb[0];prev,cur=cur,nxt
        if key(cur)==key(start): break
        loop.append(cur)
    return loop
def to_path(loop,step=4):
    pts=loop[::step]
    n=len(pts);f=lambda p:f'{p[0]:.1f} {p[1]:.1f}'
    d='M'+f(pts[0])
    for i in range(n):
        p0,p1,p2,p3=pts[i-1],pts[i],pts[(i+1)%n],pts[(i+2)%n]
        c1=(p1[0]+(p2[0]-p0[0])/6,p1[1]+(p2[1]-p0[1])/6);c2=(p2[0]-(p3[0]-p1[0])/6,p2[1]-(p3[1]-p1[1])/6)
        d+='C'+f(c1)+' '+f(c2)+' '+f(p2)
    return d+'Z'
