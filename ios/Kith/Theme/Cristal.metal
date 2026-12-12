#ifndef KITH_CPU
#include <metal_stdlib>
using namespace metal;
#endif

// La escena devuelve únicamente luz. Todas las pantallas usan la misma tinta de base.
static float brilloK(float x) { return 1.f/(1.f+x*x); }
static float combinarK(float a, float b) { return a+b-a*b; }

// Normal de la superficie esférica, reflexión de una ventana y cáustica en el borde.
static float lenteK(float x, float y, float r, float lx, float ly) {
    float q = sqrt(x*x+y*y);
    float d = r-q;
    if (d < -28.f) return 0.f;
    float u = (x*lx+y*ly)/max(q,0.01f);
    float env = 0.12f+0.88f*u*u;
    float rim = brilloK(d/1.05f)*(0.58f+0.42f*env);
    if (d<=0.f) return combinarK(rim,0.13f*brilloK(d/8.f)*env);
    float z = sqrt(max(0.f,1.f-q*q/(r*r)));
    float h = (2.f*z*q/r)*u;
    float light = 0.07f + 0.33f*(1.f-z)*env;
    light += 0.35f*brilloK((h-0.8f)*6.f) + 0.23f*brilloK((h+0.94f)*9.f);
    // Segunda reflexión interna y puntos de luz del arco interior.
    float fold = z - (0.50f + 0.19f*u + 0.08f*(2.f*u*u-1.f));
    light += 0.32f*brilloK(fold*29.f)*env;
    light += 0.76f*brilloK(fold*42.f)*brilloK((u-0.82f)*20.f);
    light += 0.46f*brilloK((z-0.28f)*31.f)*brilloK((u+0.55f)*6.f);
    float focus = d-r*(0.047f+0.031f*u);
    light += (0.25f+0.66f*env)*brilloK(focus/(0.008f*r+0.35f));
    light += 0.82f*brilloK((z-0.48f)*17.f)*brilloK((u+1.f)*70.f);
    return combinarK(rim,light);
}

// Perfil de un tubo de vidrio. El destello se desplaza sobre su sección curva.
static float tuboK(float d,float radio,float luz) {
    float a=abs(d)-radio;
    if(a>18.f) return 0.f;
    float rim=0.73f*brilloK(a/0.85f);
    if(a>=0.f) return rim+0.1f*brilloK(a/6.f);
    float n=d/radio;
    float z=sqrt(max(0.f,1.f-n*n));
    float spec=2.f*n*z;
    float f=0.06f+0.3f*(1.f-z)+0.4f*brilloK((spec-luz)*7.f);
    f+=0.47f*brilloK((n+0.82f)*23.f)*(0.6f+0.4f*luz);
    return combinarK(rim,f);
}

static float escenaK(float x,float y,float t,int mode) {
    // Pequeña órbita y luz oscilante para evitar barridos completos de los reflejos.
    float c=0.24f*cos(t),s=0.24f*sin(t);
    float angulo=0.7f+0.18f*sin(t);
    float lx=cos(angulo),ly=sin(angulo);
    float a=0.f;
    if(mode==0) {
        a=lenteK(x-374.f-53.f*c,y+19.f-68.f*s,242.f,lx,ly);
        a=combinarK(a,lenteK(x-3.f+67.f*s,y-909.f-59.f*c,283.f,-ly,lx));
    } else if(mode==1) {
        float v=y-298.f-89.f*s;
        float d=x-423.f-58.f*c-0.0011f*v*v+0.49f*v-0.30f*s*v;
        for(int i=0;i<3;i++) {
            float k=float(i);
            a=combinarK(a,tuboK(d+58.f*k,39.f+6.f*c,0.62f*sin(angulo-0.7f+k+0.005f*y)));
        }
        a=combinarK(a,lenteK(x+76.f-67.f*s,y-880.f+61.f*c,216.f,lx,ly));
    } else if(mode==2) {
        a=lenteK(x+32.f-97.f*s,y+30.f+44.f*c,234.f,lx,ly);
        a=combinarK(a,lenteK(x-428.f+95.f*s,y-144.f-85.f*c,177.f,-ly,lx));
        a=combinarK(a,lenteK(x-300.f-83.f*c,y-1020.f+52.f*s,254.f,-lx,-ly));
    } else if(mode==3) {
        float dx=x-195.f,dy=y-368.f,q=sqrt(dx*dx+dy*dy);
        float phase=(q-35.f*t/3.14159265f)/70.f;
        float d=(phase-floor(phase+0.5f))*70.f;
        float light=(dx*lx+dy*ly)/max(q,1.f);
        a=0.62f*tuboK(d,22.f,0.78f*light)*smoothstep(20.f,100.f,q)*(1.f-smoothstep(220.f,440.f,q));
    } else if(mode==4) {
        a=lenteK(x-426.f+43.f*s,y-41.f-71.f*c,184.f,lx,ly);
        a=combinarK(a,lenteK(x-406.f-64.f*c,y-503.f+103.f*s,179.f,-lx,-ly));
        a=combinarK(a,lenteK(x+44.f-80.f*c,y-807.f-63.f*s,206.f,-ly,lx));
        a=combinarK(a,lenteK(x-167.f-70.f*s,y-667.f+58.f*c,52.f,ly,-lx));
    } else {
        a=lenteK(x-321.f-90.f*c,y+131.f-79.f*s,316.f,lx,ly);
        a=combinarK(a,lenteK(x-43.f+75.f*c,y-972.f+82.f*s,313.f,-lx,-ly));
    }
    return 0.84f*clamp(a,0.f,1.f);
}

#ifndef KITH_CPU
[[ stitchable ]] half4 cristalKith(float2 pos, half4 color, float2 size, float phase, float scene) {
    float2 p=(pos-size*0.5f)/max(max(size.x/390.f,size.y/844.f),0.001f)+float2(195.f,422.f);
    half light=half(escenaK(p.x,p.y,phase,int(scene)));
    return half4(mix(color.rgb,half3(color.a),light),color.a);
}
#endif
