#include "nolibc.h"
#include <sys/mount.h>
#include <sys/syscall.h>
static int k;
static void say(const char *f,...){char b[200];va_list a;va_start(a,f);vsnprintf(b,200,f,a);va_end(a);write(k,b,strlen(b));}
static void put(const char *f,const char *s){int fd=open(f,O_WRONLY),r=-1;if(fd>=0){r=write(fd,s,strlen(s));close(fd);}say("init: %s > %s: %d\n",s,f,r);}
static void get(const char *f){char b[100];int fd=open(f,O_RDONLY),n=0;if(fd>=0){n=read(fd,b,99);close(fd);}b[n>0?n:0]=0;say("init: %s = %s\n",f,b);}
#define P "/sys/module/sleep_light/parameters/"
int main(void){mount("p","/proc","proc",0,0);mount("s","/sys","sysfs",0,0);mount("d","/dev","devtmpfs",0,0);k=open("/dev/kmsg",O_WRONLY);
 int fd=open("/i2c.ko",O_RDONLY);say("init: insmod their own i2c-dev %d\n",(int)syscall(__NR_finit_module,fd,"",0));
 fd=open("/sl.ko",O_RDONLY);say("init: insmod %d\n",(int)syscall(__NR_finit_module,fd,"",0));
 get(P "mode");get(P "level");put(P "level","100");put(P "mode","breathe");get(P "steps");put(P "mode","off");put(P "mode","wrong");get(P "mode");put(P "mode","breathe");get(P "steps");
 put("/sys/power/mem_sleep","s2idle");say("init: going to sleep\n");put("/sys/power/state","mem");say("init: awake\n");for(;;)sleep(1);}
