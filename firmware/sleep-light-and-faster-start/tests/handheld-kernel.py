import subprocess,socket,time,struct
q=subprocess.Popen(['qemu-system-aarch64','-M','virt,gic-version=2','-cpu','cortex-a53','-smp','4','-m','512M','-display','none','-serial','unix:ser,server,nowait','-monitor','unix:mon,server,nowait','-gdb','tcp::12345','-kernel','../img/k.raw','-dtb','v2.dtb','-initrd','rd.gz','-append','rdinit=/init mem=384M'],stdout=subprocess.DEVNULL,stderr=open('q.err','w'))
import atexit; atexit.register(q.kill)
time.sleep(6)
g=socket.create_connection(('127.0.0.1',12345)); g.settimeout(6)
def rsp(c):
    g.sendall(b'$'+c.encode()+b'#%02x'%(sum(c.encode())&255)); b=b''
    while b.count(b'#')<1 or len(b.split(b'#',1)[1])<2:
        n=g.recv(65536)
        if not n: raise SystemExit('emulator gone')
        b+=n
    g.sendall(b'+'); return b.split(b'$',1)[1].split(b'#')[0].decode()
print(rsp('?'), rsp('Qqemu.PhyMemMode:1'))
def rd(a): return struct.unpack('<I',bytes.fromhex(rsp('m%x,4'%a)))[0]
def wr(a,v): return rsp('M%x,4:%s'%(a,struct.pack('<I',v).hex()))
def cont(t):
    g.sendall(b'$c#63'); time.sleep(t); g.sendall(b'\x03'); time.sleep(.2); g.recv(65536); g.sendall(b'+')
PWM,TMR,PIO=0x5f001000,0x5f000000,0x5f002000
show=lambda: print('PPR %08x PCR %08x PCCR %08x PER %x CFG1 %08x | INTV %d CTL %02x EN %x'%tuple(rd(x) for x in (PWM+0xa4,PWM+0xa0,PWM+0x24,PWM+0x40,PIO+0x124,TMR+0x24,TMR+0x20,TMR)))
show()
for th in ('1','2','3','4'):
    rsp('Hg'+th); r=rsp('g'); print('cpu',th,'pc',hex(struct.unpack('<Q',bytes.fromhex(r[32*16:33*16]))[0]))
u=socket.socket(socket.AF_UNIX); u.connect('ser'); wr(0x09000030,0x301); wr(0x09000038,0x10)
for i in range(4):
    g.sendall(b'$c#63'); u.sendall(b'x'); time.sleep(.1); g.sendall(b'\x03'); time.sleep(.15); g.recv(65536); g.sendall(b'+')
    x=[rd(0x0900003c),rd(0x09000040),rd(0x09000038),rd(0x09000018)]; rd(0x09000000)
    if i<2: print([hex(v) for v in x], 'STA', rd(TMR+4))
    show()
g.sendall(b'$c#63'); time.sleep(.3); g.sendall(b'\x03'); time.sleep(.15); g.recv(65536); g.sendall(b'+'); print('line down: nothing moves'); show()
m=socket.socket(socket.AF_UNIX); m.connect('mon'); time.sleep(.3); m.recv(9999); m.sendall(b'pmemsave 0x40000000 0x18000000 ram.bin\n'); time.sleep(2.5); m.recv(9999); m.sendall(b'quit\n'); q.wait(5)
