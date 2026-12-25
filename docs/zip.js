// Writes one ZIP from many files. Files that are ZIPs themselves can be opened:
// their contents are copied over as they are, still packed.

const table = new Uint32Array(256).map((_, n) => {
  for (let k = 0; k < 8; k++) n = n & 1 ? 0xEDB88320 ^ (n >>> 1) : n >>> 1;
  return n;
});
function crc32(bytes) {
  let c = ~0;
  for (let i = 0; i < bytes.length; i++) c = table[(c ^ bytes[i]) & 255] ^ (c >>> 8);
  return ~c >>> 0;
}

async function deflate(bytes) {
  try {
    const packed = new Blob([bytes]).stream().pipeThrough(new CompressionStream('deflate-raw'));
    return new Uint8Array(await new Response(packed).arrayBuffer());
  } catch { return null; } // older browsers: store the file unpacked
}

function dosTime(d) {
  return ((d.getFullYear() - 1980) << 25 | (d.getMonth() + 1) << 21 | d.getDate() << 16 |
    d.getHours() << 11 | d.getMinutes() << 5 | d.getSeconds() >> 1) >>> 0;
}

export function openZip(bytes) {
  const v = new DataView(bytes.buffer, bytes.byteOffset, bytes.byteLength);
  let end = bytes.length - 22;
  while (end >= 0 && v.getUint32(end, true) !== 0x06054b50) end--;
  if (end < 0) throw new Error('not a ZIP');
  const out = [];
  let p = v.getUint32(end + 16, true);
  for (let n = v.getUint16(end + 10, true); n > 0; n--) {
    if (v.getUint32(p, true) !== 0x02014b50) throw new Error('damaged ZIP');
    const nameLen = v.getUint16(p + 28, true), size = v.getUint32(p + 20, true), at = v.getUint32(p + 42, true);
    const name = new TextDecoder().decode(bytes.subarray(p + 46, p + 46 + nameLen));
    const data = at + 30 + v.getUint16(at + 26, true) + v.getUint16(at + 28, true);
    if (!name.endsWith('/')) out.push({
      name, method: v.getUint16(p + 10, true), time: v.getUint32(p + 12, true),
      crc: v.getUint32(p + 16, true), rawSize: v.getUint32(p + 24, true),
      data: bytes.subarray(data, data + size),
    });
    p += 46 + nameLen + v.getUint16(p + 30, true) + v.getUint16(p + 32, true);
  }
  return out;
}

export class ZipWriter {
  parts = []; central = []; offset = 0; count = 0; names = new Set();
  now = dosTime(new Date());

  async add(name, bytes) {
    const crc = crc32(bytes);
    const packed = /\.(zip|xz|png|jar|apk)$/i.test(name) ? null : await deflate(bytes);
    const smaller = packed && packed.length < bytes.length;
    this.entry({ name, method: smaller ? 8 : 0, time: this.now, crc, rawSize: bytes.length, data: smaller ? packed : bytes });
  }

  addZip(folder, bytes) {
    for (const e of openZip(bytes)) this.entry({ ...e, name: folder + e.name });
  }

  entry({ name, method, time, crc, rawSize, data }) {
    if (this.names.has(name)) throw new Error('two files are called ' + name);
    this.names.add(name);
    const n = new TextEncoder().encode(name);
    const common = new DataView(new ArrayBuffer(26));
    common.setUint16(0, 20, true);      // needs ZIP 2.0
    common.setUint16(2, 0x0800, true);  // names are UTF-8
    common.setUint16(4, method, true);
    common.setUint32(6, time, true);
    common.setUint32(10, crc, true);
    common.setUint32(14, data.length, true);
    common.setUint32(18, rawSize, true);
    common.setUint16(22, n.length, true);
    const head = new Uint8Array([0x50, 0x4b, 3, 4]);
    // A Blob lets the browser keep the pieces out of memory
    this.parts.push(new Blob([head, common, n, data]));
    const tail = new DataView(new ArrayBuffer(14));
    tail.setUint32(10, this.offset, true);
    this.central.push(new Blob([new Uint8Array([0x50, 0x4b, 1, 2, 20, 0]), common, tail, n]));
    this.offset += 30 + n.length + data.length;
    this.count++;
  }

  finish() {
    const central = new Blob(this.central), end = new DataView(new ArrayBuffer(22));
    if (this.count > 0xffff || this.offset + central.size > 0xffffffff) throw new Error('too much for one ZIP');
    end.setUint32(0, 0x06054b50, true);
    end.setUint16(8, this.count, true);
    end.setUint16(10, this.count, true);
    end.setUint32(12, central.size, true);
    end.setUint32(16, this.offset, true);
    return new Blob([...this.parts, central, end], { type: 'application/zip' });
  }
}
