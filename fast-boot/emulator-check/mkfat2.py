# fills an empty FAT32 partition (offset 1 MiB in the image) with Roms/60 systems of empty files; folders spread over the card
import struct,random,sys
random.seed(3); f=open(sys.argv[1],'r+b'); P=1<<20
f.seek(P); b=f.read(512); bps,spc,rs,nf=struct.unpack_from('<HBHB',b,11); fs=struct.unpack_from('<I',b,36)[0]; root=struct.unpack_from('<I',b,44)[0]
D=P+(rs+nf*fs)*bps; C=spc*bps; tot=(6<<30)//C-200
def clus(n): return D+(n-2)*C
nxt=[3]; fat={}
def chain(n):
    c=[]
    for _ in range(n):
        nxt[0]+=random.choice((1,1,1,60,300)); c.append(nxt[0])
    for a,z in zip(c,c[1:]+[0x0fffffff]): fat[a]=z
    return c
def ents(name,i,attr,first):
    s=(b'F%07d'%i)[:8]+(b'ZIP' if attr==32 else b'   '); cs=0
    for x in s: cs=((cs&1)<<7)+(cs>>1)+x&255
    u=name.encode('utf-16le')+b'\0\0'; u+=b'\xff'*(-len(u)%26); parts=[u[k:k+26] for k in range(0,len(u),26)]; o=b''
    for k in range(len(parts),0,-1):
        p=parts[k-1]; o+=bytes([k|(64 if k==len(parts) else 0)])+p[:10]+b'\x0f\0'+bytes([cs])+p[10:22]+b'\0\0'+p[22:26]
    return o+s+bytes([attr])+b'\0'*8+struct.pack('<HHHHI',first>>16,0,0,first&65535,0)
def put(data,first=None):
    n=max(1,-(-len(data)//C)); c=chain(n) if first is None else first
    for k,x in enumerate(c): f.seek(clus(x)); f.write(data[k*C:(k+1)*C].ljust(C,b'\0'))
    return c[0]
roms=chain(1); d=b'.          \x10'+b'\0'*8+struct.pack('<HHHHI',roms[0]>>16,0,0,roms[0]&65535,0)+b'..         \x10'+b'\0'*20; total=0
for i in range(1,61):
    n=4000 if i in(7,23,41) else 80
    e=b'.          \x10'+b'\0'*20+b'..         \x10'+b'\0'*8+struct.pack('<HHHHI',roms[0]>>16,0,0,roms[0]&65535,0)
    e+=b''.join(ents('Some Game with a long name %d (USA) (En,Fr,De).zip'%j,j,32,0) for j in range(n)); total+=-(-len(e)//C)*C
    d+=ents('System number %d (GB)'%i,i,16,put(e))
put(d,roms); f.seek(clus(root)); f.write(ents('Roms',1,16,roms[0]).ljust(C,b'\0'))
fat[root]=0x0fffffff
for k in range(nf):
    for c,z in fat.items(): f.seek(P+(rs+k*fs)*bps+c*4); f.write(struct.pack('<I',z))
print('folders',total>>10,'KB')
