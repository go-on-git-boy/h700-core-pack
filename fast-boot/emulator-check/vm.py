#!/usr/bin/env python3
import subprocess,sys,socket,time,os,re
Q=os.environ.get('Q','/tmp/fb/emu/v0'); ROOT=os.environ.get('ROOTSQ','/tmp/fb/emu/root0.sqfs'); E='/tmp/fb/emu'
def start(card,*extra):
    os.makedirs(Q,exist_ok=True)
    for f in ('boot.log','con'):
        if os.path.exists(Q+'/'+f): os.remove(Q+'/'+f)
    if not os.path.exists(E+'/virt.dtb'):
        subprocess.run('qemu-system-aarch64 -M virt,gic-version=3,dumpdtb=%s/virt.dtb -cpu cortex-a53 -smp 4 -m 1024'%E,shell=True,check=True)
        subprocess.run(['fdtput','-t','s',E+'/virt.dtb','/','compatible','anbernic,rg35xxsp','linux,dummy-virt'],check=True)
    if '--keep' not in extra: subprocess.run(['qemu-img','create','-q','-f','qcow2','-b',os.path.abspath(card),'-F','raw',Q+'/card.qcow2'],check=True)
    extra=[x for x in extra if x!='--keep']
    open(Q+'/x.raw','wb').truncate(64<<20)
    thr=os.environ.get('THR'); t=(',throttling.bps-read=%s,throttling.iops-read=%s'%tuple(thr.split(','))) if thr else ''
    a=['qemu-system-aarch64','-M','virt,gic-version=3','-cpu','cortex-a53','-smp','4','-m','1024','-accel','tcg,thread=multi,tb-size=1024','-display','none','-nic','none','-dtb',E+'/virt.dtb','-kernel','/tmp/w/emu/Image','-append','console=ttyAMA0 root=/dev/vda ro rootfstype=squashfs init=/usr/share/qt/init vkms.enable_overlay=1 loglevel=4 '+' '.join(extra),
     '-drive','if=none,id=r,format=raw,readonly=on,file=%s%s'%(ROOT,t),'-device','virtio-blk-pci,drive=r','-drive','if=none,id=x,format=raw,file=%s/x.raw'%Q,'-device','virtio-blk-pci,drive=x',
     '-device','sdhci-pci','-drive','if=none,id=c,format=qcow2,file=%s/card.qcow2,cache=unsafe'%Q,'-device','sd-card,drive=c',*(['-device','sdhci-pci','-drive','if=none,id=c2,format=raw,file=%s,cache=unsafe%s'%(os.environ['CARD2'],os.environ.get('CARD2OPT',',snapshot=on')),'-device','sd-card,drive=c2'] if os.environ.get('CARD2') else []),'-chardev','socket,id=con,path=%s/con,server=on,wait=off,logfile=%s/boot.log'%(Q,Q),'-serial','chardev:con','-monitor','none']
    p=subprocess.Popen(a,stdout=open(Q+'/qemu.log','w'),stderr=subprocess.STDOUT,start_new_session=True); open(Q+'/pid','w').write(str(p.pid))
def sh(cmd,t=40):
    s=socket.socket(socket.AF_UNIX); s.connect(Q+'/con'); s.settimeout(1)
    tag='Q%d'%time.time_ns(); s.sendall(('\nstty -echo 2>/dev/null; { %s\n}; echo; echo B%s $?\n'%(cmd,tag)).encode()); b=b''; e=time.time()+t
    while time.time()<e and not re.search(b'\nB'+tag.encode()+rb' \d+',b):
        try: b+=s.recv(65536)
        except TimeoutError: pass
    r=b.decode(errors='replace').replace('\r',''); m=re.search('\nB'+tag,r); return r[:m.start()] if m else r+'\n(no answer)'
c=sys.argv[1]
if c=='start': start(*sys.argv[2:])
elif c=='sh': print(sh(sys.argv[2],float(sys.argv[3]) if len(sys.argv)>3 else 40))
elif c=='stop': os.kill(int(open(Q+'/pid').read()),15)
elif c=='pull': # guest file -> host
    print(sh('F=%s; { stat -c %%s $F; cat $F; } | dd of=/dev/vdb bs=64k conv=fsync 2>/dev/null; sync'%sys.argv[2])); d=open(Q+'/x.raw','rb').read(); n,_,r=d.partition(b'\n'); open(sys.argv[3],'wb').write(r[:int(n)])
if c=='push': # host dir contents -> guest dir
    tar=subprocess.run(['tar','c','-C',sys.argv[2],'.'],stdout=subprocess.PIPE,check=True).stdout; f=open(Q+'/x.raw','r+b'); f.write(tar+b'\0'*1024); f.close()
    print(sh('echo 3 > /proc/sys/vm/drop_caches; mkdir -p %s; tar xf /dev/vdb -C %s; ls -la %s'%((sys.argv[3],)*3)))
