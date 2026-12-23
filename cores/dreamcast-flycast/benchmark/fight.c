/* "Fight Test": a Dreamcast test program that loads the machine like a 3D stage fighting game with 2D fighters:
   a textured 3D stage, big see-through animated sprites that are unpacked and sent to texture memory for every
   animation step, glowing effects over them, bars, music and hit sounds. All pictures and sounds are made by this program.
   Four parts of 10 seconds in a loop: STAGE, FIGHT, TEAM, SUPER. Like in real games one step of the game is one picture:
   when the machine is too slow, the game itself gets slower. The table shows the pictures a second of every part. */
typedef unsigned u32; typedef volatile unsigned vu32; typedef unsigned short u16; typedef unsigned char u8;
#include "font.h"
#define R(a) (*(vu32*)(a))
#define P(a) R(0xA05F8000+(a))
int main(void);
void* memset(void* d,int c,u32 n) { u8* p=d; while (n--) *p++=c; return d; }
void* memcpy(void* d,const void* s,u32 n) { u8* p=d; const u8* q=s; while (n--) *p++=*q++; return d; }

/* start, and an interrupt handler that counts vertical blanks and finished pictures like the console's own library */
__asm__(".section .text.start\n.globl _start\n_start:\n mov.l 1f,r15\n mov.l 4f,r0\n ldc r0,sr\n mov.l 2f,r0\n lds r0,fpscr\n mov.l 5f,r0\n ldc r0,vbr\n mov.l 3f,r0\n jmp @r0\n nop\n.align 2\n"
"1: .long 0x8cff0000\n2: .long 0x000c0001\n3: .long main\n4: .long 0x400000f0\n5: .long vbase\n"
".align 8\nvbase:\n .org vbase+0x100\n bra .\n nop\n .org vbase+0x400\n bra .\n nop\n .org vbase+0x600\n"
" mov.l 6f,r0\n mov.l @r0,r1\n mov.l r1,@r0\n mov.l 7f,r2\n mov.l @r2,r3\n or r1,r3\n mov.l r3,@r2\n mov #8,r3\n tst r3,r1\n bt 8f\n mov.l 9f,r2\n mov.l @r2,r3\n add #1,r3\n mov.l r3,@r2\n8: rte\n nop\n"
".align 2\n6: .long 0xA05F6900\n7: .long irqs\n9: .long ticks\n.text\n");
volatile u32 irqs, ticks;
static vu32* sq = (vu32*)0xE0000000;
typedef union { u32 u[8]; float f[8]; } W;

static float fsin(float x) { /* period 1 */
	x-=(int)x; if (x<0) x+=1; float s=1; if (x>=.5f) { x-=.5f; s=-1; } if (x>.25f) x=.5f-x; x*=6.2831853f; float y=x*x;
	return s*x*(1-y*(1/6.f-y*(1/120.f-y/5040.f))); }
static float fcos(float x) { return fsin(x+.25f); }
static float fabsf_(float x) { return x<0?-x:x; }
static float fsqrt_(float x) { return __builtin_sqrtf(x); }
static u32 rs=1; static u32 rnd(void) { rs=rs*1103515245u+12345u; return rs>>8; }
static float rn(void) { return (rnd()&0xffff)*(1/65536.f); }

/* ---- tile accelerator ---- */
static u32 npoly;
static inline void send(const u32* d) { for (int i=0;i<8;i++) sq[i]=d[i]; __asm__ volatile("pref @%0"::"r"(sq)); sq=(vu32*)(0xE0000000|(((u32)sq+32)&0x3f)); }
enum { OPAQUE=0, SEETHROUGH=2, CUTOUT=4 };
static void hdr(int list,int src,int dst,int depth,int write,u32 tcw,int us,int vs,int cull) {
	W w; w.u[0]=0x80000002|(list<<24)|(tcw?8:0); w.u[1]=((u32)depth<<29)|(cull<<27)|(write?0:1<<26);
	w.u[2]=((u32)src<<29)|(dst<<26)|(2<<22)|(list!=OPAQUE?1<<20:0)|(1<<13)|((list==OPAQUE?1:3)<<6)|(us<<3)|vs; w.u[3]=tcw; w.u[4]=w.u[5]=w.u[6]=w.u[7]=0; send(w.u); }
static void vtx(float x,float y,float z,float u,float v,u32 c,int end) { W w; w.u[0]=end?0xF0000000:0xE0000000; w.f[1]=x;w.f[2]=y;w.f[3]=z;w.f[4]=u;w.f[5]=v;w.u[6]=c;w.u[7]=0; send(w.u); }
static void quad(float x,float y,float w,float h,float z,float u0,float v0,float u1,float v1,u32 a,u32 b) {
	vtx(x,y+h,z,u0,v1,b,0); vtx(x,y,z,u0,v0,a,0); vtx(x+w,y+h,z,u1,v1,b,0); vtx(x+w,y,z,u1,v0,a,1); npoly+=2; }
static void eol(void) { W w={{0}}; send(w.u); }

/* ---- textures ---- */
#define VR 0xA4000000u /* 64-bit area */
#define TX_ROCK 0x600000u
#define TX_WALL 0x620000u
#define TX_SKY  0x640000u
#define TX_GLOW 0x660000u
#define TX_FONT 0x668000u
#define TX_MAN  0x680000u /* 8 of 256x256, 8 bits */
#define T565(a) ((1u<<27)|((a)>>3))
#define T4444(a) ((2u<<27)|((a)>>3))
#define T8(a,pal) ((6u<<27)|((pal)<<25)|((a)>>3))
static u16 tw[256]; static u32 twid(int x,int y) { return tw[y]|(tw[x]<<1); }
static float hash(int x,int y) { u32 h=x*374761393u+y*668265263u; h=(h^(h>>13))*1274126177u; return ((h^(h>>16))&0xffff)*(1/65536.f); }
static float noise(float x,float y,int m) { int i=(int)x,j=(int)y; float a=x-i,b=y-j; a=a*a*(3-2*a); b=b*b*(3-2*b);
	#define H(p,q) hash((p)&(m-1),(q)&(m-1))
	return (H(i,j)*(1-a)+H(i+1,j)*a)*(1-b)+(H(i,j+1)*(1-a)+H(i+1,j+1)*a)*b; }
static u32 c565(float r,float g,float b) { int R=r*31,G=g*63,B=b*31; if (R>31)R=31; if (G>63)G=63; if (B>31)B=31; if(R<0)R=0; if(G<0)G=0; if(B<0)B=0; return (R<<11)|(G<<5)|B; }
static void put16(u32 t,int x,int y,u32 c) { *(volatile u16*)(VR+t+twid(x,y)*2)=c; }
static void textures(void) {
	for (int i=0;i<256;i++) { u32 r=0; for (int b=0;b<8;b++) if (i>>b&1) r|=1<<(2*b); tw[i]=r; }
	for (int y=0;y<256;y++) for (int x=0;x<256;x++) {
		float n=noise(x/16.f,y/16.f,16)*.6f+noise(x/4.f,y/4.f,64)*.4f; int j=((x&63)<2||(y&63)<2); float k=j?.35f:.6f+n*.4f;
		put16(TX_ROCK,x,y,c565(k*.75f,k*.62f,k*.5f));
		int row=y>>5, off=(row&1)*32; j=((y&31)<3||((x+off)&63)<3); k=j?.25f:.45f+n*.5f; put16(TX_WALL,x,y,c565(k*.55f,k*.65f,k*.9f));
		float v=y/256.f; float cl=noise(x/32.f,y/12.f,8)*.6f+noise(x/8.f,y/4.f,32)*.4f; cl=(cl-.45f)*2.2f; if (cl<0) cl=0; cl*=1-v*.6f;
		put16(TX_SKY,x,y,c565(.10f+.75f*v+cl*.4f,.16f+.35f*v+cl*.35f,.45f+.10f*v+cl*.3f)); }
	for (int y=0;y<128;y++) for (int x=0;x<128;x++) { float a=(x-63.5f)/64,b=(y-63.5f)/64,d=1-fsqrt_(a*a+b*b); if (d<0) d=0; d*=d; int i=d*15.9f; put16(TX_GLOW,x,y,(i<<12)|0xfff); }
	for (int y=0;y<128;y++) for (int x=0;x<128;x++) { int g=(y>>4)*8; int on=0; if (x<64&&g+7<64) { int gy=y&15; on=gy<12?font[g+(x>>3)][gy]>>(x&7)&1:0; } put16(TX_FONT,x,y,on?0xffff:0x0fff); } }

/* ---- fighters: drawn once from round limbs, packed, then unpacked for every step like the real thing ---- */
#define FR 12 /* steps of a move */
#define FW 256
#define FH 256
static u8 pack[2][FR][30000]; static u8 big[FW*FH]; static u8 un[FW*FH] __attribute__((aligned(32)));
static void limb(float x0,float y0,float x1,float y1,float r0,float r1,int col) {
	float mr=r0>r1?r0:r1; int ax=(x0<x1?x0:x1)-mr-1,bx=(x0>x1?x0:x1)+mr+1,ay=(y0<y1?y0:y1)-mr-1,by=(y0>y1?y0:y1)+mr+1;
	if (ax<0)ax=0; if (ay<0)ay=0; if (bx>FW-1)bx=FW-1; if (by>FH-1)by=FH-1; float dx=x1-x0,dy=y1-y0,l=dx*dx+dy*dy+.01f; l=1/l;
	for (int y=ay;y<=by;y++) for (int x=ax;x<=bx;x++) { float t=((x-x0)*dx+(y-y0)*dy)*l; if (t<0)t=0; if (t>1)t=1; float px=x-x0-dx*t,py=y-y0-dy*t,r=r0+(r1-r0)*t,d=px*px+py*py; if (d>r*r) continue;
		float q=d/(r*r); int s=q>.80f?0:1+(int)((1-q)*5.f+(-px-py)/r*3.f+4.f); if (s<0)s=1; if (s>14)s=14; big[y*FW+x]=col*16+s+1; } }
static void fighters(void) {
	for (int k=0;k<2;k++) for (int f=0;f<FR;f++) { memset(big,0,sizeof big); float a=f/(float)FR,s=fsin(a),c=fcos(a),p=s>0?s:0,q=s<0?-s:0; float B=k?1.18f:1; float hx=120+c*6,hy=150+fabsf_(s)*5,sx=hx+14+p*12,sy=hy-62;
		limb(hx-8,hy,hx-34-q*10,hy+44,15*B,12*B,2); limb(hx-34-q*10,hy+44,hx-44,hy+90,12*B,9*B,1); limb(hx-46,hy+94,hx-24,hy+97,9*B,7*B,3);
		limb(sx-10,sy+4,sx-34-c*8,sy+26,11*B,9*B,3); limb(sx-34-c*8,sy+26,sx-8+c*10,sy+34+s*8,9*B,8*B,1);
		limb(hx,hy,sx,sy,20*B,26*B,1); limb(hx-2,hy-2,hx+12,hy-2,18*B,17*B,2); limb(sx-6,sy+6,sx+12,sy+20,13*B,10*B,3);
		limb(sx+8,sy-34,sx+10,sy-28,17*B,15*B,0); limb(sx-2,sy-44,sx+20,sy-42,10*B,8*B,3); limb(sx+6,sy-46,sx-26-c*10,sy-34+s*14,7*B,3*B,3); big[(int)(sy-32)*FW+(int)(sx+18)]=1;
		limb(hx+6,hy,hx+34+q*30,hy+38-q*34,15*B,12*B,2); limb(hx+34+q*30,hy+38-q*34,hx+40+q*78,hy+88-q*70,12*B,9*B,1); limb(hx+40+q*78,hy+93-q*72,hx+60+q*76,hy+95-q*80,9*B,7*B,3);
		limb(sx+8,sy+4,sx+34+p*22,sy+20-p*12,12*B,10*B,3); limb(sx+34+p*22,sy+20-p*12,sx+48+p*52,sy-4-p*4,10*B,8*B,1); limb(sx+50+p*54,sy-6-p*4,sx+56+p*54,sy-6-p*4,12*B,11*B,0);
		u8* o=pack[k][f]; int n=0; for (int i=0;i<FW*FH;) { u8 v=big[i]; int r=1; while (r<255&&i+r<FW*FH&&big[i+r]==v) r++; if (n>29996) break; o[n++]=r; o[n++]=v; i+=r; } o[n++]=0; } }
static void palettes(void) { P(0x108)=2; static const u8 base[2][4][3]={{{15,11,8},{3,7,15},{14,13,12},{15,3,3}},{{12,15,9},{15,9,2},{7,3,12},{3,13,9}}};
	for (int k=0;k<2;k++) for (int i=0;i<256;i++) { int c=(i-1)>>4&3,s=(i-1)&15; u32 v=0; if (i) { if (s==0) v=0xE112; else { int l=s*17+20; int q[3]; for (int j=0;j<3;j++) { q[j]=base[k][c][j]*l>>7; if (s>12) q[j]+=(s-12)*2; if (q[j]>15) q[j]=15; } v=0xF000|(q[0]<<8)|(q[1]<<4)|q[2]; } } R(0xA05F9000+(k*256+i)*4)=v; } }
static void unpack(int k,int f,u32 t) { /* unpack, then twiddle into texture memory */
	const u8* s=pack[k][f]; u8* d=un; int r; while ((r=*s++)) { u8 v=*s++; do *d++=v; while (--r); }
	volatile u16* o=(volatile u16*)(VR+t); for (int y=0;y<FH;y+=2) for (int x=0;x<FW;x++) { u32 i=(tw[y]|(tw[x]<<1))>>1; o[i]=un[y*FW+x]|(un[y*FW+FW+x]<<8); } }

/* ---- 3D stage ---- */
typedef struct { float x,y,z,u,v,nx,ny,nz; } V;
typedef struct { float x,y,z,u,v; u32 c; int ok; } O;
static V gv[33*25]; static V cv[14][9*13]; static V sv[17*9]; static V rv[5][13*9]; static O out[33*25];
static float M[12];
static void view(float cx,float cy,float cz,float yaw,float pitch) { float s=fsin(yaw),c=fcos(yaw),sp=fsin(pitch),cp=fcos(pitch);
	float r[3][3]={{c,0,-s},{s*sp,cp,c*sp},{s*cp,-sp,c*cp}}; for (int i=0;i<3;i++) { for (int j=0;j<3;j++) M[i*4+j]=r[i][j]; M[i*4+3]=-(r[i][0]*cx+r[i][1]*cy+r[i][2]*cz); } }
static void grid(const V* v,int w,int h,float px,float py,float pz,float rs_,float rc,u32 tcw,float bright,int lit) {
	O* o=out; for (int i=0;i<w*h;i++,v++,o++) { float X=v->x*rc+v->z*rs_+px,Y=v->y+py,Z=-v->x*rs_+v->z*rc+pz; float x=M[0]*X+M[1]*Y+M[2]*Z+M[3],y=M[4]*X+M[5]*Y+M[6]*Z+M[7],z=M[8]*X+M[9]*Y+M[10]*Z+M[11];
		o->ok=z>.3f; if (!o->ok) continue; float iz=1/z; o->x=320+x*iz*560; o->y=240-y*iz*560; o->z=iz; o->u=v->u; o->v=v->v; float l=bright;
		if (lit) { float nx=v->nx*rc+v->nz*rs_,nz=-v->nx*rs_+v->nz*rc; float d=nx*.5f+v->ny*.7f-nz*.5f; d=d<0?0:d; float e=nx*-.8f+v->ny*.2f-nz*.55f; e=e<0?0:e; l=bright*(.35f+.6f*d+.2f*e*e); if (l>1) l=1; } int k=l*255; o->c=0xff000000|(k<<16)|(k<<8)|k; }
	hdr(OPAQUE,1,0,6,1,tcw,5,5,0);
	for (int y=0;y<h-1;y++) { const O* a=out+y*w,*b=a+w; int run=0; for (int x=0;x<w;x++) { int ok=a[x].ok&&b[x].ok; if (!ok) { run=0; continue; } int next=x<w-1&&a[x+1].ok&&b[x+1].ok; if (!run&&!next) continue; vtx(b[x].x,b[x].y,b[x].z,b[x].u,b[x].v,b[x].c,0); vtx(a[x].x,a[x].y,a[x].z,a[x].u,a[x].v,a[x].c,!next); run++; npoly+=2; } } }
static void stage(void) {
	for (int y=0;y<25;y++) for (int x=0;x<33;x++) { V* v=&gv[y*33+x]; v->x=(x-16)*1.0f; v->z=y*1.0f-5.5f; v->y=(x>2&&x<30&&y<18)?0:noise(x*.4f+3,y*.4f+3,64)*1.6f-.3f; v->u=x*.5f; v->v=y*.5f; }
	for (int k=0;k<14;k++) for (int y=0;y<13;y++) for (int x=0;x<9;x++) { V* v=&cv[k][y*9+x]; float a=x/8.f,r=.55f-(y>1&&y<11)*.12f; if (y==12) r=.1f; v->nx=fcos(a); v->nz=fsin(a); v->ny=0; v->x=v->nx*r; v->z=v->nz*r; v->y=6-y*.5f; v->u=x*.25f; v->v=y*.25f; }
	for (int y=0;y<9;y++) for (int x=0;x<17;x++) { V* v=&sv[y*17+x]; float a=(x-8)/8.f*.32f+.25f; v->x=fcos(a)*40; v->z=fsin(a)*40; v->y=26-y*3.6f; v->u=x*.25f; v->v=y/8.f*.98f+.01f; }
	for (int k=0;k<5;k++) for (int y=0;y<9;y++) for (int x=0;x<13;x++) { V* v=&rv[k][y*13+x]; float a=x/12.f,b=y/8.f*.5f,r=.8f+hash(x%12+k*17,y)*.35f; v->nx=fsin(b)*fcos(a); v->nz=fsin(b)*fsin(a); v->ny=fcos(b); v->x=v->nx*r; v->y=v->ny*r; v->z=v->nz*r; v->u=x*.25f; v->v=y*.25f; } }

static void text(float x,float y,float s,u32 c,const char* t) { for (;*t;t++,x+=7*s) { int g=*t-32; if (g<=0||g>63) continue; float u=(g&7)/16.f,v=(g>>3)/8.f; quad(x,y,8*s,12*s,90,u,v,u+1/16.f,v+12/128.f,c,c); } }
static char* num(char* p,int v,int w) { p+=w; char* e=p; *p=0; do { *--p='0'+v%10; v/=10; w--; } while (v&&w>0); while (w-->0) *--p=' '; return e; }

/* ---- sound: music and hits made of two short waves ---- */
static void sound(int ch,u32 at,int len,int pitch,int vol,int decay,int on) { vu32* c=(vu32*)(0xA0700000+ch*0x80); c[0]=0x8000|(1<<9)|(at>>16); if (!on) return;
	c[1]=at&0xffff; c[2]=0; c[3]=len; c[4]=0x1f|(decay<<6); c[5]=0x1f|(0x1f<<5); int oct=0; while (pitch>=2048) { pitch>>=1; oct++; } while (pitch<1024) { pitch<<=1; oct--; } c[6]=((oct&15)<<11)|(pitch-1024); c[9]=0xF00; c[10]=((255-vol)<<8)|0x24; c[0]=0xC000|(1<<9)|(at>>16); }
static void music(u32 t) { static u32 last=~0u; t/=8; if (t==last) return; last=t; static const u8 bass[16]={0,0,12,0,3,3,15,3,5,5,17,5,7,7,10,7}, lead[16]={12,15,19,15,12,15,20,15,12,17,20,17,14,17,19,22};
	static const u16 semi[24]={1024,1085,1149,1218,1290,1367,1448,1534,1625,1722,1825,1933,2048,2170,2299,2435,2580,2734,2896,3068,3251,3444,3649,3866};
	sound(0,0x20000,100,semi[bass[t&15]]>>1,215,8,1); sound(1,0x20000,100,semi[lead[(t+(t>>4&1)*3)&15]]*2,185,10,1); if ((t&1)==0) sound(2,0x21000,8000,(t&3)?2048:700,(t&3)?170:215,(t&3)?16:12,1); }
static void sounds(void) { R(0xA0702800)=0xF; volatile u32* s=(vu32*)0xA0820000; for (int i=0;i<50;i++) s[i]=(i<25)?0x18001800:0xE800E800; s=(vu32*)0xA0821000; for (int i=0;i<4000;i++) s[i]=((rnd()&0x3fff)-0x2000&0xffff)|(((rnd()&0x3fff)-0x2000)<<16); }

/* waits the way most games do: a loop that calls a small function, which looks at memory set by the interrupt */
static u32 __attribute__((noinline)) happened(u32 bits) { return irqs&bits; }
static void await(u32 bits) { while (!happened(bits)); }

typedef struct { float x,y,vx,vy,life,size; u32 c; } Bit;
static Bit bits[96];
int main(void) {
	const u32 fb[2]={0,0x96000}, prm[2]={0x130000,0x1C0000}, opb[2]={0x250000,0x290000}, reg[2]={0x2D0000,0x2D4000}, bkg=0x8F000;
	P(8)=0xffffffff; P(8)=0;
	P(0xD0)=0x100; P(0xD8)=0x020C0359; P(0xD4)=0x007E0345; P(0xDC)=0x00280208; P(0xE0)=0x03F1933F; P(0xEC)=0xA8; P(0xF0)=0x00280028; P(0xCC)=0x00150208; P(0xC8)=0x03450000; P(0xE8)=0x00160000; P(0xF4)=0x400; P(0x40)=0;
	P(0x5C)=(1<<20)|(479<<10)|319; P(0x44)=0x00800005; P(0x48)=1; P(0x4C)=160; P(0x68)=639<<16; P(0x6C)=479<<16; P(0x80)=7; P(0x78)=0x3f800000; P(0x84)=0; P(0x98)=0; P(0xE4)=0; P(0x30)=0x101; P(0x7C)=0x0027DF77;
	for (int k=0;k<2;k++) { vu32* rg=(vu32*)(0xA5000000+reg[k]); for (int y=0;y<15;y++) for (int x=0;x<20;x++) { *rg++=(y<<8)|(x<<2)|((x==19&&y==14)?0x80000000:0); *rg++=opb[k]+(y*20+x)*64; *rg++=0x80000000; *rg++=opb[k]+0x4B00+(y*20+x)*64; *rg++=0x80000000; *rg++=0x80000000; }
		vu32* q=(vu32*)(0xA5000000+prm[k]+bkg); volatile float* qf=(volatile float*)q; q[0]=(7u<<29); q[1]=(1u<<29)|(2<<22); q[2]=0; static const float bx[3][2]={{0,0},{640,0},{0,480}}; for (int i=0;i<3;i++) { qf[3+i*4]=bx[i][0]; qf[4+i*4]=bx[i][1]; qf[5+i*4]=0.0001f; q[6+i*4]=0xff302860; } }
	R(0xFF000038)=0x10; R(0xFF00003C)=0x10;
	textures(); palettes(); fighters(); stage(); sounds();
	R(0xA05F6900)=0xffffffff; R(0xA05F6930)=0x200008|4; /* lists done, vertical blank, picture done: level 6 */
	__asm__ volatile("ldc %0,sr"::"r"(0x40000000));
	static const char* const name[4]={"STAGE","FIGHT","TEAM","SUPER"}; static const u8 men[4]={0,2,4,4};
	int part=0, done=0, b=0, drawn=0, kos=0; u32 start=ticks, fps[4]={0,0,0,0}, sec=ticks, secn=0, now10=0; int frame[4]={-1,-1,-1,-1}; u32 step=0; float shake=0; int rendering=0; u32 hp[2]={1000,1000};
	for (int i=0;i<96;i++) bits[i].life=0;
	for (;;step++) {
		/* the clock is the display's, so slow parts show up as fewer pictures */
		u32 t=ticks; if (t-start>=600) { fps[part]=drawn*60/(t-start); part=(part+1)&3; if (!part) done=1; start=t; drawn=0; hp[0]=hp[1]=1000; }
		if (t-sec>=60) { now10=secn*600/(t-sec); sec=t; secn=0; }
		music(t);
		/* game logic: positions, sparks that bounce and look for each other */
		float T=step/60.f; int n=men[part], super=part==3; float fx[4],fy[4]; for (int i=0;i<4;i++) { fx[i]=((i&1)?1:-1)*(1.5f+(i>>1)*1.5f+fsin(T*.31f+i*.4f)*.7f); float j=fsin(T*.45f+i*.27f); fy[i]=j>.3f?(j-.3f)*3.f:0; }
		int hit=n&&step%(super?9:26)==0; if (hit) { shake=super?1:.5f; sound(3,0x21000,8000,super?500:1100,235,9,1); hp[(step/26)&1]-=super?18:25; for (int i=0,m=super?14:7;i<96&&m;i++) if (bits[i].life<=0) { m--; Bit* p=&bits[i]; p->x=320+(rn()-.5f)*160; p->y=250+(rn()-.5f)*120; p->vx=(rn()-.5f)*16; p->vy=-rn()*12; p->life=1; p->size=24+rn()*(super?90:40); p->c=(rnd()&1)?0xffc040:0x60a0ff; } }
		for (int i=0;i<96;i++) { Bit* p=&bits[i]; if (p->life<=0) continue; p->x+=p->vx; p->y+=p->vy; p->vy+=.5f; if (p->y>430) { p->y=430; p->vy*=-.6f; } p->life-=.022f; for (int j=0;j<96;j++) if (j!=i&&bits[j].life>0) { float dx=bits[j].x-p->x,dy=bits[j].y-p->y,d=dx*dx+dy*dy+400; p->vx-=dx/d*2; p->vy-=dy/d*2; } }
		for (int i=0;i<n;i++) { int f=(((step+i)>>2)+i*3)%FR; if (f!=frame[i]) { frame[i]=f; unpack(i&1,f,TX_MAN+(i*2+(f&1))*0x10000u*0+(i*0x10000u)+((f&1)?0x40000u:0)); } }
		shake*=.88f; float cx=fsin(T*.11f)*1.6f; view(cx+shake*fsin(T*9)*.15f,2.2f+shake*fcos(T*11)*.12f,-7.5f,fsin(T*.11f)*-.02f,.012f);
		/* picture b is made while the last one is being drawn */
		P(0x13C)=(14<<16)|19; P(0x124)=opb[b]; P(0x12C)=opb[b]+0x40000-0x100; P(0x128)=prm[b]; P(0x130)=prm[b]+0x8E000; P(0x140)=0x00100202; P(0x164)=opb[b]+0x9600; irqs&=~0x280u; P(0x144)=0x80000000; (void)P(0x144); npoly=0;
		grid(sv,17,9,cx,0,-7.5f,0,1,T565(TX_SKY),1,0); grid(gv,33,25,0,0,0,0,1,T565(TX_ROCK),.9f,0);
		for (int i=0;i<14;i++) { float a=(i-6.5f)*1.9f; grid(cv[i],9,13,a,0,9+(i&1)*2.5f-fabsf_(a)*.35f,0,1,T565(TX_WALL),1,1); }
		for (int i=0;i<5;i++) { float a=T*(.05f+i*.013f); grid(rv[i],13,9,(i-2)*3.6f,4.6f+fsin(T*.13f+i*.2f)*.5f,7,fsin(a),fcos(a),T565(TX_ROCK),1,1); }
		eol();
		for (int i=n-1;i>=0;i--) { float iz=1/(7.5f+(i>>1)*.8f), X=320+(fx[i]-cx)*iz*560,G=240+2.2f*iz*560,S=3.4f*iz*560,Y=G-S*.96f-fy[i]*iz*560*.6f; float m=(i&1)?1:0;
			hdr(SEETHROUGH,4,5,6,0,T4444(TX_GLOW),4,4,0); quad(X-S*.35f,G-S*.09f,S*.7f,S*.16f,iz,0,0,1,1,0xb0000000,0xb0000000);
			hdr(SEETHROUGH,4,5,6,0,T8(TX_MAN+i*0x10000u+((frame[i]&1)?0x40000u:0),i&1),5,5,0);
			if (super) for (int g=3;g>0;g--) quad(X-S/2-(m?-1:1)*g*26,Y,S,S,iz*1.001f,m,0,1-m,1,0x30ffffff+g*0x080000,0x3080c0ff);
			quad(X-S/2,Y,S,S,iz*1.01f,m,0,1-m,1,0xffffffff,0xffffffff);
			if (super||i<2) { hdr(SEETHROUGH,4,1,6,0,T4444(TX_GLOW),4,4,0); float e=S*(.8f+.1f*fsin(T*2+i)); quad(X-e/2,Y+S*.5f-e/2,e,e,iz*1.02f,0,0,1,1,(i&1)?0x60ff8020:0x603080ff,(i&1)?0x60ff3010:0x6020c0ff); } }
		if (n) { hdr(SEETHROUGH,4,1,6,0,T4444(TX_GLOW),4,4,0); for (int i=0;i<96;i++) if (bits[i].life>0) { Bit* p=&bits[i]; float s=p->size*(1.6f-p->life*.6f); u32 c=((u32)(p->life*230)<<24)|p->c; quad(p->x-s,p->y-s,2*s,2*s,1,0,0,1,1,c,c); }
			if (super) for (int i=0;i<4;i++) { float h=120-i*24+fsin(T*5+i)*14; u32 c=i==3?0xa0ffffff:i&1?0x50ff60a0:0x5040a0ff; quad(-40,250-h/2,720,h,1.01f,.35f,0,.65f,1,c,c); float s=300+i*70+fsin(T*3+i*.3f)*30; quad(320-s/2+fsin(T*.7f)*120,250-s/2,s,s,1.02f,0,0,1,1,c&0x30ffffff,c&0x30ffffff); } }
		hdr(SEETHROUGH,4,5,6,0,0,0,0,0);
		if (n) for (int k=0;k<2;k++) { float w=hp[k]>1000?0:hp[k]*.24f; quad(k?340:60,28,240,18,80,0,0,0,0,0xc0101020,0xc0101020); quad(k?340:300-w,30,w,14,81,0,0,0,0,0xffffe060,0xffff5020); }
		for (int k=0;k<9;k++) quad(12+k*3,424,60,34,80,0,0,0,0,0x18000000,0x18204080);
		hdr(SEETHROUGH,4,5,6,0,T4444(TX_FONT),4,4,0); char s[40]; char* p; text(24,428,2,0xffffffff,name[part]); p=num(s,now10/10,2); memcpy(p," FPS",5); text(130,428,2,0xffffe060,s);
		if (n) { num(s,99-(t-start)/61,2); text(303,24,2.4f,0xffffffff,s); }
		{ int any=0; for (int i=0;i<4;i++) if (fps[i]) { char l[24]; int j=0; for (const char* q=name[i];*q;) l[j++]=*q++; while (j<6) l[j++]=' '; char* e=num(l+j,fps[i],2); text(500,392+i*20,1.5f,i==part?0xffa0ffa0:0xffffffff,l); } }
		eol(); await(0x200); /* the see-through list has arrived */
		if (rendering) await(4); await(8); irqs&=~12u; /* the last picture is done, and the display starts a new one */
		if (rendering) P(0x50)=fb[b];
		P(0x20)=prm[b]; P(0x2C)=reg[b]; P(0x88)=0x38D1B717; P(0x8C)=0x01000000|(bkg<<1); P(0x60)=fb[b]; P(0x64)=fb[b]; P(0x14)=0xffffffff; rendering=1; b^=1; drawn++; secn++;
	}
}
