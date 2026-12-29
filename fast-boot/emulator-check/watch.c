/* emulator only: "splash" puts up a grey picture as the RG's logo, then notes every change of the screen */
#include <drm.h>
#include <drm_mode.h>
#include <fcntl.h>
#include <stdint.h>
#include <stdio.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/mman.h>
#include <time.h>
#include <unistd.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_BOOTTIME,&t);return t.tv_sec+t.tv_nsec/1e9;}
int main(void){
 int fd=open("/dev/dri/card0",O_RDWR|O_CLOEXEC);uint32_t C[8],N[8],E[8];
 struct drm_mode_card_res r={.connector_id_ptr=(uintptr_t)N,.count_connectors=8,.crtc_id_ptr=(uintptr_t)C,.count_crtcs=8,.encoder_id_ptr=(uintptr_t)E,.count_encoders=8};
 if(ioctl(fd,DRM_IOCTL_MODE_GETRESOURCES,&r))return 1;
 struct drm_mode_modeinfo m[64];struct drm_mode_get_connector c={.connector_id=N[0]};ioctl(fd,DRM_IOCTL_MODE_GETCONNECTOR,&c);
 int cnt=c.count_modes>64?64:c.count_modes;c=(struct drm_mode_get_connector){.connector_id=N[0],.count_modes=cnt,.modes_ptr=(uintptr_t)m};ioctl(fd,DRM_IOCTL_MODE_GETCONNECTOR,&c);
 int k=-1;for(int i=0;i<cnt;i++)if(m[i].hdisplay==640&&m[i].vdisplay==480){k=i;break;}
 FILE*l=fopen("/run/screen-log","w");setvbuf(l,0,_IOLBF,0);if(k<0){fprintf(l,"no mode\n");return 1;}
 struct drm_mode_create_dumb d={.width=640,.height=480,.bpp=32};ioctl(fd,DRM_IOCTL_MODE_CREATE_DUMB,&d);struct drm_mode_map_dumb q={.handle=d.handle};ioctl(fd,DRM_IOCTL_MODE_MAP_DUMB,&q);
 uint8_t*p=mmap(0,d.size,3,MAP_SHARED,fd,q.offset);memset(p,0x60,d.size);
 struct drm_mode_fb_cmd f={.width=640,.height=480,.pitch=d.pitch,.bpp=32,.depth=24,.handle=d.handle};ioctl(fd,DRM_IOCTL_MODE_ADDFB,&f);
 struct drm_mode_crtc s={.crtc_id=C[0],.fb_id=f.fb_id,.set_connectors_ptr=(uintptr_t)N,.count_connectors=1,.mode=m[k],.mode_valid=1};
 fprintf(l,"%.3f logo %s\n",now(),ioctl(fd,DRM_IOCTL_MODE_SETCRTC,&s)?"FAILED":"on");ioctl(fd,DRM_IOCTL_DROP_MASTER,0);
 uint32_t last=f.fb_id;int saved=0,n=0;struct drm_mode_modeinfo mode=m[k];unsigned long lh=0;
 while(now()<240){struct drm_mode_crtc g={.crtc_id=C[0]};ioctl(fd,DRM_IOCTL_MODE_GETCRTC,&g);
  if(!g.mode_valid||memcmp(&g.mode,&mode,sizeof mode)){fprintf(l,"%.3f MODE %s %dx%d %d\n",now(),g.mode_valid?"changed":"OFF",g.mode.hdisplay,g.mode.vdisplay,g.mode.clock);mode=g.mode;}
  if(g.fb_id!=last){last=g.fb_id;n++;double t=now();struct drm_mode_fb_cmd b={.fb_id=g.fb_id};
   if(!g.fb_id)fprintf(l,"%.3f NO PICTURE\n",t);
   else if(!ioctl(fd,DRM_IOCTL_MODE_GETFB,&b)){struct drm_mode_map_dumb o={.handle=b.handle};
    if(!ioctl(fd,DRM_IOCTL_MODE_MAP_DUMB,&o)){uint8_t*a=mmap(0,(size_t)b.pitch*b.height,PROT_READ,MAP_SHARED,fd,o.offset);
     if(a!=MAP_FAILED){unsigned long sum=0,h=5381;int lit=0;static uint8_t cp[640*480*3];int w=0;
      for(unsigned y=0;y<480;y++)for(unsigned x=0;x<640;x++){uint8_t*z=a+y*b.pitch+x*4;for(int j=2;j>=0;j--){cp[w++]=z[j];sum+=z[j];if(!(y<50&&x>480))h=h*33+z[j];}lit+=(z[0]|z[1]|z[2])!=0;}
      munmap(a,(size_t)b.pitch*b.height);
      if(h!=lh){fprintf(l,"%.3f picture %d fb %u, lit %d%%, sum %lu, hash %lx%s\n",t,n,g.fb_id,lit*100/(640*480),sum,h,lit?"":" BLACK");
       if(saved<20){char nm[40];sprintf(nm,"/run/f%03d.ppm",saved++);FILE*z=fopen(nm,"w");fprintf(z,"P6 640 480 255\n");fwrite(cp,1,w,z);fclose(z);}}
      lh=h;}}
    struct drm_gem_close e={.handle=b.handle};ioctl(fd,DRM_IOCTL_GEM_CLOSE,&e);}
  }
  usleep(4000);}
 return 0;}
