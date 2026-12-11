import sys, zipfile, struct
with zipfile.ZipFile(sys.argv[1]) as z:
    assert z.testzip() is None, "Corrupt APK entry"
    names = z.namelist()
    assert len(names) == len(set(names)), "Duplicate ZIP entries"
    assert "AndroidManifest.xml" in names and "classes.dex" in names
    libs = [n for n in names if n.startswith("lib/arm64-v8a/") and n.endswith(".so")]
    assert libs, "Missing ARM64 libraries"
    for n in libs:
        b = z.read(n)
        assert b[:6] == b"\x7fELF\x02\x01", n
        assert struct.unpack_from("<H", b, 18)[0] == 183, n
        off = struct.unpack_from("<Q", b, 32)[0]
        size, count = struct.unpack_from("<HH", b, 54)
        for i in range(count):
            p = off + i * size
            if struct.unpack_from("<I", b, p)[0] == 1:
                align = struct.unpack_from("<Q", b, p + 48)[0]
                assert align >= 16384, (n, "ELF alignment", align)
    print("APK archive and ARM64 ELF alignment passed:", len(libs), "libraries")
