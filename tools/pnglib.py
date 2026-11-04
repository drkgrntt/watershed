"""Tiny dependency-free PNG helpers (8-bit RGBA only) for the art tools."""
import struct, zlib
def read_png(path):
    d=open(path,'rb').read(); i=8; idat=b''
    while i<len(d):
        n,t=struct.unpack('>I4s',d[i:i+8]); b=d[i+8:i+8+n]
        if t==b'IHDR': w,h,bd,ct=struct.unpack('>IIBB',b[:10]); assert bd==8 and ct==6,(bd,ct)
        if t==b'IDAT': idat+=b
        i+=12+n
    raw=zlib.decompress(idat); bpp=4; stride=w*bpp; rows=[]; prev=bytearray(stride); p=0
    for _ in range(h):
        f=raw[p]; line=bytearray(raw[p+1:p+1+stride]); p+=1+stride
        for k in range(stride):
            a=line[k-bpp] if k>=bpp else 0; b=prev[k]; c=prev[k-bpp] if k>=bpp else 0
            if f==1: line[k]=(line[k]+a)&255
            elif f==2: line[k]=(line[k]+b)&255
            elif f==3: line[k]=(line[k]+((a+b)>>1))&255
            elif f==4:
                pa=abs(b-c); pb=abs(a-c); pc=abs(a+b-2*c)
                pr=a if pa<=pb and pa<=pc else (b if pb<=pc else c)
                line[k]=(line[k]+pr)&255
        rows.append(line); prev=line
    return w,h,rows
def write_png(path,w,h,rows):
    raw=b''.join(b'\x00'+bytes(r) for r in rows)
    def ch(t,b): return struct.pack('>I',len(b))+t+b+struct.pack('>I',zlib.crc32(t+b)&0xffffffff)
    open(path,'wb').write(b'\x89PNG\r\n\x1a\n'+ch(b'IHDR',struct.pack('>IIBBBBB',w,h,8,6,0,0,0))+ch(b'IDAT',zlib.compress(raw,9))+ch(b'IEND',b''))
def crop_tiles(rows,col0,row0,cols,rows_n,tile=16,gap=1):
    """Cuts a block of tiles out of a spaced sheet and packs them with no gap."""
    out=[]
    for r in range(rows_n):
        y0=(row0+r)*(tile+gap)
        for ty in range(tile):
            line=bytearray()
            for c in range(cols):
                x0=(col0+c)*(tile+gap)
                line+=bytes(rows[y0+ty][x0*4:(x0+tile)*4])
            out.append(line)
    return cols*tile,rows_n*tile,out
def crop_scale(w,h,rows,x0,y0,x1,y1,s):
    out=[]
    for y in range(y0,y1):
        line=bytearray()
        for x in range(x0,x1): line+=bytes(rows[y][x*4:x*4+4])*s
        out+= [line]*s
    return (x1-x0)*s,(y1-y0)*s,out


def read_any(path):
    """Reads an 8-bit RGBA or indexed PNG and returns (w, h, rgba_rows)."""
    d = open(path, 'rb').read()
    i = 8
    idat = b''
    pal = b''
    trns = b''
    ct = 6
    while i < len(d):
        n, t = struct.unpack('>I4s', d[i:i + 8])
        b = d[i + 8:i + 8 + n]
        if t == b'IHDR':
            w, h, bd, ct = struct.unpack('>IIBB', b[:10])
        elif t == b'PLTE':
            pal = b
        elif t == b'tRNS':
            trns = b
        elif t == b'IDAT':
            idat += b
        i += 12 + n
    if ct == 6:
        return read_png(path)
    assert ct == 3 and bd == 8, (ct, bd)
    raw = zlib.decompress(idat)
    rows = []
    prev = bytearray(w)
    for y in range(h):
        f = raw[y * (w + 1)]
        line = bytearray(raw[y * (w + 1) + 1:(y + 1) * (w + 1)])
        for k in range(w):
            a = line[k - 1] if k else 0
            b = prev[k]
            c = prev[k - 1] if k else 0
            if f == 1:
                line[k] = (line[k] + a) & 255
            elif f == 2:
                line[k] = (line[k] + b) & 255
            elif f == 3:
                line[k] = (line[k] + ((a + b) >> 1)) & 255
            elif f == 4:
                pa, pb, pc = abs(b - c), abs(a - c), abs(a + b - 2 * c)
                line[k] = (line[k] + (a if pa <= pb and pa <= pc else (b if pb <= pc else c))) & 255
        rows.append(line)
        prev = line
    out = []
    for line in rows:
        o = bytearray()
        for idx in line:
            alpha = trns[idx] if idx < len(trns) else 255
            o += bytes(pal[idx * 3:idx * 3 + 3]) + bytes([alpha])
        out.append(o)
    return w, h, out
