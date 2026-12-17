#include <flutter/runtime_effect.glsl>
precision highp float;
out vec4 fragColor;

uniform vec4 uView; // side, clock, voice intensity, edge softness
uniform vec4 uCosLo;
uniform vec4 uSinLo;
uniform vec4 uCosHi;
uniform vec4 uSinHi;

mat2 rotate2(float a) {
  float c=cos(a), s=sin(a);
  return mat2(c,s,-s,c);
}

float sq(float v){ return v*v; }

vec2 shape(float a) {
  vec4 m=vec4(1.,2.,3.,4.);
  vec4 n=m+4.;
  vec4 x=cos(m*a), y=sin(m*a);
  vec4 z=cos(n*a), w=sin(n*a);
  return vec2(dot(x,uCosLo)+dot(y,uSinLo)+dot(z,uCosHi)+dot(w,uSinHi),
              dot(m*x,uSinLo)-dot(m*y,uCosLo)+dot(n*z,uSinHi)-dot(n*w,uCosHi));
}

// Soft-edged rectangular lights, evaluated along the reflected ray.
float card(vec3 ray, vec3 centre, vec2 size, float feather, float tilt) {
  vec3 right=normalize(vec3(centre.z,0.,-centre.x));
  vec3 up=cross(centre,right);
  float facing=dot(ray,centre);
  vec2 coord=vec2(dot(ray,right),dot(ray,up))/max(.01,facing);
  vec2 d=abs(rotate2(tilt)*coord)-size;
  float dist=length(max(d,0.))+min(max(d.x,d.y),0.);
  return 1.-smoothstep(-feather,feather,dist);
}

vec3 studio(vec3 ray){
  vec3 ice=vec3(.83,.98,1.);
  vec3 mint=vec3(.25,1.,.78);
  vec3 light=mix(vec3(.002,.005,.009),vec3(.24,.35,.42),smoothstep(.19,.95,ray.y));
  light+=ice*card(ray,normalize(vec3(-.63,.94,.11)),vec2(.59,.122),.018,-.33)*46.;
  light+=ice*card(ray,normalize(vec3(-.61,.85,.15)),vec2(.5,.24),.42,-.33)*3.;
  light+=ice*card(ray,normalize(vec3(.9,.31,-.48)),vec2(.031,.61),.018,.35)*22.;
  light+=ice*card(ray,normalize(vec3(.9,.31,-.48)),vec2(.16,.69),.16,.35)*2.;
  light+=mint*card(ray,normalize(vec3(-.64,-.17,-.68)),vec2(.12,.81),.09,-.31)*2.9;
  light+=ice*card(ray,normalize(vec3(.35,-.74,-.64)),vec2(.42,.026),.021,.12)*7.;
  light+=ice*card(ray,normalize(vec3(-.14,.18,-.98)),vec2(1.12,.092),.026,-.18)*3.;
  light+=ice*pow(max(0.,dot(ray,normalize(vec3(-.74,.59,.47)))),620.)*183.;
  light+=ice*pow(max(0.,dot(ray,normalize(vec3(-.57,.62,.54)))),1900.)*40.;
  return light;
}

// A refracted ray crosses three flowing sheets of coloured glass. Phase and
// curvature change independently, revealing fine striations at grazing angles.
vec3 inclusion(vec3 col, vec3 pos, float phase, float layer, float pixel){
  float s=layer-1.;
  vec2 uv=rotate2(.18*s+.22*sin(phase*.54+layer*2.)+.39)*pos.xy;
  float x=uv.x, y=uv.y;
  float p=phase*(.81-.17*layer)+layer*2.4;
  float bend=.21*sin(5.4*x+p)+.13*sin(3.1*x-p*.62);
  float width=.128+.114*cos(4.2*x+phase*.84+layer);
  float f=y-bend+.26*s+.123*sin(4.9*y+3.4*x+phase*.85)+.032*sin(11.*y+7.*x-p);
  float v=f/(width+.024);
  float edge=abs(f)-width;
  float inside=1.-smoothstep(-pixel,pixel,edge);
  float filament=sin(260.*f+9.*sin(13.*f+phase)+3.*sin(13.*x+p));
  float fibre=sin(380.*f+11.*sin(17.*f+phase)+4.*sin(6.*x+p));
  vec3 ink=mix(vec3(.001,1.21,.66),vec3(.002,.71,1.12),.5+.5*sin(4.*x+layer*2.+phase));
  float shift=2.1*v+2.4*x+p;
  float line=.5+.5*sin(shift+2.*sin(shift*.64));
  vec3 silk=mix(vec3(.001,.009,.015),ink,.003+1.7*line*line*line);
  silk+=ink*(.5+.5*filament)*.24*smoothstep(.21,.89,abs(v));
  silk+=vec3(.32,1.,.82)*exp(-sq((v+.71)*12.))*(.37+.34*cos(shift));
  silk+=vec3(.2,.82,1.)*exp(-sq((v-.84)*21.))*.86;
  silk+=vec3(.48,1.,.88)*exp(-sq((v+.58)*46.))*.29;
  float gleam=exp(-abs(edge)/(pixel+.001));
  float opacity=.78+.19*cos(3.*x-p);
  col=mix(col,silk,inside*opacity);
  col+=gleam*(.43+1.45*sq(cos(5.5*x+p)))*mix(ink,vec3(.85,1.,.92),.35);
  col+=ink*.32*exp(-abs(edge)*26.);
  float grain=sq(.5+.5*fibre);
  col+=ink*(.03+.24*grain*grain)*exp(-abs(edge)*9.)*smoothstep(.003,.012,.013-pixel);
  return col;
}

vec4 crystal(vec2 frag) {
  vec2 uv=(frag/uView.x-.5)*vec2(2.27,-2.27);
  float time=uView.y*.62;
  float pixel=2.27/uView.x*uView.w;
  float r=length(uv);
  if(r>1.15) return vec4(0.);
  vec2 mode=shape(atan(-uv.y,uv.x+1e-7));
  float radius=1.+mode.x;
  float d=r-radius;
  float alpha=1.-smoothstep(-pixel*.8,pixel*.8,d);
  if(alpha<.001)return vec4(0.);
  vec2 p=uv/radius;
  float rr=min(1.,dot(p,p));
  float z=sqrt(max(.00001,1.-rr));
  vec2 tangent=vec2(-p.y,p.x);
  vec2 slope=p+mode.y*tangent*rr;
  vec2 swirl=vec2(sin(4.*p.y+3.*p.x+time),cos(4.5*p.x-3.2*p.y-time*.74));
  slope+=swirl*(.024+.045*uView.z)*z;
  vec3 normal=normalize(vec3(slope,z));
  vec3 eye=vec3(0.,0.,-1.);
  vec3 ray=refract(eye,normal,1./1.455);
  vec3 hit=vec3(p,z);
  float path=-2.*dot(hit,ray);
  vec3 farSide=normalize(hit+path*ray);
  vec3 exitRay=refract(ray,-farSide,1.455);
  vec3 reflected=reflect(eye,normal);
  vec3 light=studio(reflected);
  vec3 through=studio(exitRay);
  float fresnel=.034+.966*pow(max(0.,1.-normal.z),5.);
  vec3 attenuation=exp(-vec3(3.1,1.13,1.19)*path);
  vec3 mid=hit+ray*path*.5;
  vec3 base=vec3(.0004,.006,.014)+vec3(.001,.086,.063)*sq(.5+.5*sin(mid.x*11.+mid.y*8.+time));
  base+=vec3(.006,.81,.62)*pow(max(0.,-p.y),4.)*.58;
  base+=through*attenuation*.115;
  vec3 exit2=reflect(ray,farSide);
  base+=studio(exit2)*attenuation*vec3(.003,.034,.033);
  float beam=mid.y+.22*sin(mid.x*5.+time)+.15*mid.x;
  base+=vec3(.003,.68,.52)*exp(-sq((beam+.37)*10.));
  for(int j=0;j<3;j++){
    vec3 pos=hit+ray*path*(.69-float(j)*.235);
    pos.xy+=p*.087*sin(-21.*d+.4*sin(time))*rr;
    base=inclusion(base,pos*1.42,time,float(j),pixel);
  }
  float edge=-d;
  float rim=1.-smoothstep(.88,.932,r/radius);
  float angle=atan(p.y,p.x);
  float phase=5.*angle+time;

  vec3 internal=vec3(.0003,.012,.012)+through*attenuation*.14;
  float bend=sin(phase+12.*edge)*.014;
  float focus=edge-.101+bend;
  vec3 spectrum=exp(-pow(abs((vec3(focus)+vec3(.005,0.,-.005))*108.),vec3(2.)));
  internal+=base*sq(sin(47.*edge+.76*sin(phase)))*.71;
  internal+=spectrum*vec3(.79,1.14,1.25)*sq(.5+.5*sin(phase*2.+time));
  internal+=vec3(.007,.72,.68)*exp(-sq((edge-.023+bend*.42)*190.));
  internal+=vec3(.004,.59,.48)*exp(-sq((edge-.06-.012*sin(phase))*51.));
  vec3 body=mix(internal,base,rim);
  body+=vec3(.25,1.,.8)*exp(-sq((edge-.139+bend)*208.))*sq(.5+.5*sin(phase));
  body+=vec3(.02,.77,.58)*exp(-sq((edge-.17+bend)*22.))*pow(max(0.,-p.y),3.);
  body+=vec3(.44,1.,.91)*exp(-sq((beam+.37)*218.))*max(0.,-p.y)*rim;
  body+=vec3(.011,.58,.37)*exp(-sq((edge-.095)*44.))*(.64+.55*sin(p.x*6.+time));
  body+=vec3(.49,1.,.81)*exp(-sq((edge-.012)*200.))*.81;
  vec3 color=mix(body,light,fresnel);
  // Reflected light wraps around the base as it approaches the critical angle.
  float line=edge-.081-.012*sin(phase*2.);
  color+=vec3(.24,1.,.83)*exp(-abs(line)*95.)*(.5+.5*cos(phase+.4))*1.5;
  color*=1.-.76*exp(-sq((edge-.036)*155.));
  color+=vec3(.36,1.,.87)*exp(-sq((edge-.063)*201.))*.27;
  color=max(color,0.);
  color=1.-exp(-color*vec3(1.08,1.22,1.02));
  return vec4(pow(color,vec3(.53))*alpha,alpha);
}

void main(){fragColor=crystal(FlutterFragCoord().xy);}
