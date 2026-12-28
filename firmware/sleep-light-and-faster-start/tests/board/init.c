#include "nolibc.h"
#include <sys/mount.h>
#include <sys/syscall.h>
static void put(const char *f, const char *s){int fd=open(f,O_WRONLY);int r=-1;if(fd>=0){r=write(fd,s,strlen(s));close(fd);}printf("init: %s > %s: %d\n",s,f,r);}
static void get(const char *f){char b[100];int fd=open(f,O_RDONLY),n=0;if(fd>=0){n=read(fd,b,99);close(fd);}b[n>0?n:0]=0;printf("init: %s = %s\n",f,b);}
#define P "/sys/module/sleep_light/parameters/"
int main(void){
 mount("p","/proc","proc",0,0);mount("s","/sys","sysfs",0,0);mount("d","/dev","devtmpfs",0,0);
 int fd=open("/sl.ko",O_RDONLY);printf("init: insmod %d\n",(int)syscall(__NR_finit_module,fd,"",0));
 get(P "mode");put(P "mode","breathe");sleep(5);get(P "steps");put(P "mode","off");get(P "steps");sleep(1);get(P "steps");
 put(P "mode","nonsense");put(P "mode","flash");sleep(9);get(P "steps");put(P "mode","steady");sleep(1);get(P "steps");
 put("/sys/class/tty/ttyS0/power/wakeup","enabled");put(P "mode","breathe");get(P "steps");
 printf("init: going to s2idle\n");put("/sys/power/mem_sleep","s2idle");put("/sys/power/state","mem");
 printf("init: awake again\n");get(P "steps");put(P "mode","off");
 get("/proc/interrupts");printf("init: done\n");reboot(RB_POWER_OFF);for(;;)sleep(1);}
