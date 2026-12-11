"""Resize embedded textures in CC0 environment models, preserving mesh data."""
import hashlib
import io
import json
import struct
import sys
from pathlib import Path
from PIL import Image

source, dest = map(Path, sys.argv[1:3])
dest.mkdir(parents=True, exist_ok=True)
for path in sorted(source.glob("*.glb")):
    data = path.read_bytes()
    magic, version, length = struct.unpack_from("<4sII", data)
    assert (magic, version, length) == (b"glTF", 2, len(data)), path
    json_length, json_type = struct.unpack_from("<I4s", data, 12)
    bin_start = 20 + json_length + 8
    assert json_type == b"JSON" and data[bin_start-4:bin_start] == b"BIN\x00", path
    gltf = json.loads(data[20:bin_start-8])
    assert len(gltf["buffers"]) == 1 and "uri" not in gltf["buffers"][0], path
    images = {im["bufferView"]: im for im in gltf.get("images", [])}
    new = bytearray()
    for i, view in enumerate(gltf["bufferViews"]):
        start = bin_start + view.get("byteOffset", 0)
        chunk = data[start:start + view["byteLength"]]
        if i in images:
            image = Image.open(io.BytesIO(chunk))
            image.thumbnail((768, 768), Image.Resampling.LANCZOS)
            out = io.BytesIO()
            if "A" in image.getbands() and image.getchannel("A").getextrema()[0] < 255:
                image.save(out, "PNG", optimize=True)
                images[i]["mimeType"] = "image/png"
            else:
                image.convert("RGB").save(out, "JPEG", quality=84, subsampling=0, optimize=True)
                images[i]["mimeType"] = "image/jpeg"
            chunk = out.getvalue()
        new.extend(b"\x00" * (-len(new) % 4))
        view["byteOffset"], view["byteLength"] = len(new), len(chunk)
        new.extend(chunk)
    new.extend(b"\x00" * (-len(new) % 4))
    gltf["buffers"][0]["byteLength"] = len(new)
    rendered = json.dumps(gltf, separators=(",", ":")).encode()
    rendered += b" " * (-len(rendered) % 4)
    blob = b"glTF" + struct.pack("<II", 2, 28+len(rendered)+len(new))
    blob += struct.pack("<I4s", len(rendered), b"JSON") + rendered
    blob += struct.pack("<I4s", len(new), b"BIN\x00") + new
    (dest/path.name).write_bytes(blob)
    print(f"{path.name} {len(data)} -> {len(blob)} {hashlib.sha256(data).hexdigest()}")
