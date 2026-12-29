/* emulator only: the same random drawing through the driver and through menu-picture.c, then compared */
#include "../source/menu-picture.c"
static unsigned seed=7; static unsigned rnd(unsigned n){seed=seed*1103515245u+12345u;return (seed>>8)%n;}
int main(void){
 wanted=0; if(REAL(SDL_InitSubSystem)(SDL_INIT_VIDEO)){printf("init %s\n",SDL_GetError());return 1;}
 SDL_Window*w=REAL(SDL_CreateWindow)("t",0,0,640,480,SDL_WINDOW_OPENGL|SDL_WINDOW_SHOWN);SDL_Renderer*r=w?REAL(SDL_CreateRenderer)(w,-1,SDL_RENDERER_ACCELERATED):0;
 if(!r){printf("renderer %s\n",SDL_GetError());return 1;}SDL_RendererInfo ri;REAL(SDL_GetRendererInfo)(r,&ri);printf("%s\n",ri.name);
 W=640;H=480;front=calloc(W*H,4);
 premult=REAL(SDL_ComposeCustomBlendMode)(SDL_BLENDFACTOR_ONE,SDL_BLENDFACTOR_ONE_MINUS_SRC_ALPHA,SDL_BLENDOPERATION_ADD,SDL_BLENDFACTOR_ONE,SDL_BLENDFACTOR_ONE_MINUS_SRC_ALPHA,SDL_BLENDOPERATION_ADD);
 static uint32_t px[640*480],got[640*480];
 const char*names[]={"1:1","moved","alpha, colour","scaled up","scaled down"};
 for(int kind=0;kind<5;kind++){long bad=0,all=0,big=0;int max=0;
  for(int run=0;run<10;run++){
   SDL_Texture*T=REAL(SDL_CreateTexture)(r,SDL_PIXELFORMAT_ARGB8888,SDL_TEXTUREACCESS_TARGET,640,480);
   phase=ASIDE;SDL_SetRenderTarget(r,T);SDL_SetRenderDrawColor(r,run*20,40,60,255);SDL_RenderClear(r);
   phase=OURS;SDL_RenderClear(r);
   for(int l=0;l<4;l++){int m=rnd(3),tw=kind<3?640:80+rnd(300),th=kind<3?480:60+rnd(200);SDL_BlendMode b=m==0?premult:m==1?SDL_BLENDMODE_BLEND:SDL_BLENDMODE_NONE;
    if(l&&m==2)b=premult;
    int cell=1+rnd(kind<3?6:20);for(int y=0;y<th;y++)for(int x=0;x<tw;x++){unsigned s=(x/cell*7919+y/cell*104729+l*31+run)*2654435761u;unsigned a=s>>30==0?0:s>>30==1?255:(s>>8&255),R=s>>16&255,G=s>>10&255,B=s>>20&255;if(b==premult){R=R*a/255;G=G*a/255;B=B*a/255;}px[y*tw+x]=a<<24|R<<16|G<<8|B;}
    SDL_Rect d={0,0,640,480};if(kind==1){d.x=(int)rnd(900)-450;d.y=(int)rnd(600)-300;}
    if(kind==3){d=(SDL_Rect){rnd(200),rnd(100),tw+rnd(200)+1,th+rnd(150)+1};}if(kind==4){d=(SDL_Rect){rnd(200),rnd(100),tw*2/3,th*2/3};}
    int al=kind==2?rnd(256):255,cr=kind==2?rnd(256):255;
    for(int side=0;side<2;side++){phase=side?OURS:ASIDE;SDL_Texture*t=SDL_CreateTexture(r,SDL_PIXELFORMAT_ARGB8888,SDL_TEXTUREACCESS_STREAMING,tw,th);if(!side)REAL(SDL_SetTextureScaleMode)(t,SDL_ScaleModeLinear);
     SDL_UpdateTexture(t,NULL,px,tw*4);SDL_SetTextureBlendMode(t,b);SDL_SetTextureAlphaMod(t,al);if(kind==2)SDL_SetTextureColorMod(t,cr,255,255);SDL_RenderCopy(r,t,NULL,&d);SDL_DestroyTexture(t);}}
   phase=ASIDE;SDL_RenderReadPixels(r,NULL,SDL_PIXELFORMAT_ARGB8888,got,640*4);SDL_SetRenderTarget(r,NULL);SDL_DestroyTexture(T);
   for(int i=0;i<640*480;i++){all++;int e=0;for(int c=0;c<24;c+=8){int q=abs((int)(got[i]>>c&255)-(int)(front[i]>>c&255));if(q>e)e=q;}bad+=e>0;big+=e>2;if(e>max)max=e;}
  }
  printf("%-14s differing %.2f%%, by more than 2: %.3f%%, most %d of 255\n",names[kind],100.0*bad/all,100.0*big/all,max);fflush(stdout);}
 return 0;}
