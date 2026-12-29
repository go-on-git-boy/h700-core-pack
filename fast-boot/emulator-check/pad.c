/* emulator only: a game pad; plays /data/pad-keys once the menu is up. Lines: "ms key", ms after the menu's first picture */
#include <fcntl.h>
#include <linux/uinput.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <time.h>
#include <unistd.h>
static double now(void){struct timespec t;clock_gettime(CLOCK_BOOTTIME,&t);return t.tv_sec+t.tv_nsec/1e9;}
static int fd;static void ev(int t,int c,int v){struct input_event e={.type=t,.code=c,.value=v};if(write(fd,&e,sizeof e)<0){}struct input_event s={.type=EV_SYN};if(write(fd,&s,sizeof s)<0){}}
int main(void){fd=open("/dev/uinput",O_WRONLY);ioctl(fd,UI_SET_EVBIT,EV_KEY);
 static const int k[]={103,108,105,106,310,311,304,305,307,306,308,309,314,315,312,115,114};
 for(unsigned i=0;i<sizeof k/sizeof*k;i++)ioctl(fd,UI_SET_KEYBIT,k[i]);
 struct uinput_setup u={.id={.bustype=BUS_HOST,.vendor=1,.product=1}};strcpy(u.name,"ANBERNIC-keys");ioctl(fd,UI_DEV_SETUP,&u);ioctl(fd,UI_DEV_CREATE);
 while(access("/run/menu-up",F_OK))usleep(2000);
 double t0=now();FILE*f=fopen("/data/pad-keys","r"),*l=fopen("/run/pad-log","w");int ms;char key[16];if(!f)pause();
 while(fscanf(f,"%d %15s",&ms,key)==2){while(now()<t0+ms/1e3)usleep(1000);
  static const char*n[]={"up","down","left","right","a","b","x","y","start","l1","r1"};static const int c[]={103,108,105,106,304,305,307,306,311,308,309};int q=-1;
  for(int i=0;i<11;i++)if(!strcmp(key,n[i]))q=c[i];
  fprintf(l,"%.3f %s\n",now(),key);fflush(l);ev(EV_KEY,q,1);usleep(120000);ev(EV_KEY,q,0);}
 pause();}
