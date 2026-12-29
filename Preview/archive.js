/* Store-only ZIP for small collections of UTF-8 text files. No server or dependencies. */
(function (root) {
  "use strict";
  const utf8 = new TextEncoder();
  const crcTable = Uint32Array.from({ length: 256 }, (_, n) => {
    for (let i = 0; i < 8; i++) n = (n >>> 1) ^ ((n & 1) ? 0xedb88320 : 0);
    return n >>> 0;
  });
  function crc32(bytes) {
    let crc = 0xffffffff;
    for (const byte of bytes) crc = (crc >>> 8) ^ crcTable[(crc ^ byte) & 255];
    return (crc ^ 0xffffffff) >>> 0;
  }
  function zip(entries) {
    const files = [], records = [];
    let offset = 0, length = 0;
    for (const [filename, content] of Object.entries(entries)) {
      if (!/^[\w./-]+$/.test(filename) || filename.split("/").some(p => !p || p === "." || p === "..")) {
        throw new Error("Invalid archive path");
      }
      const name = utf8.encode("RoamIcons/" + filename);
      const data = utf8.encode(content);
      if (name.length > 65535 || data.length + offset > 0xffffffff) throw new Error("Archive too large");
      const header = new DataView(new ArrayBuffer(30));
      header.setUint32(0, 0x04034b50, true);
      header.setUint16(4, 20, true);
      header.setUint16(6, 0x800, true);
      header.setUint16(12, 0x21, true); // 1980-01-01
      header.setUint32(14, crc32(data), true);
      header.setUint32(18, data.length, true);
      header.setUint32(22, data.length, true);
      header.setUint16(26, name.length, true);
      const central = new DataView(new ArrayBuffer(46));
      central.setUint32(0, 0x02014b50, true);
      central.setUint16(4, 20, true);
      new Uint8Array(central.buffer, 6, 26).set(new Uint8Array(header.buffer, 4));
      central.setUint32(42, offset, true);
      files.push(header.buffer, name, data);
      records.push(central.buffer, name);
      offset += 30 + name.length + data.length;
      length += 46 + name.length;
    }
    const total = records.length / 2;
    if (total > 65535 || offset + length > 0xffffffff) throw new Error("Archive too large");
    const end = new DataView(new ArrayBuffer(22));
    end.setUint32(0, 0x06054b50, true);
    end.setUint16(8, total, true);
    end.setUint16(10, total, true);
    end.setUint32(12, length, true);
    end.setUint32(16, offset, true);
    return new Blob([...files, ...records, end.buffer], {type: "application/zip"});
  }

  function pack(format, saved = []) {
    if (format === "swift") return zip(RoamSource);
    const entries = {LICENSE: RoamSource.LICENSE};
    if (format === "web") {
      entries["roam-icons.js"] = RoamIcons.source();
      entries["example.html"] = RoamWebExample;
    } else {
      if (!["saved", "animated", "static"].includes(format)) throw new Error("Unsupported format");
      const animated = format !== "static";
      for (const {id} of RoamIcons.icons) {
        if (format === "saved" && !saved.includes(id)) continue;
        const dir = animated ? "Animated/" : "SVG/";
        entries[dir + id + ".svg"] = RoamIcons.svg(id, {animated}) + "\n";
      }
    }
    return zip(entries);
  }
  root.RoamArchive = Object.freeze({ pack });
})(globalThis);
