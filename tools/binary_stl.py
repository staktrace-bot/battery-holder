import re, struct, sys

for path in sys.argv[1:]:
    data = open(path, "rb").read()
    if not data.startswith(b"solid") or b"facet" not in data[:200]:
        continue
    facets = re.findall(rb"facet normal (\S+) (\S+) (\S+)\s+outer loop\s+"
                        rb"vertex (\S+) (\S+) (\S+)\s+vertex (\S+) (\S+) (\S+)\s+"
                        rb"vertex (\S+) (\S+) (\S+)", data)
    with open(path, "wb") as f:
        f.write(b"\0" * 80)
        f.write(struct.pack("<I", len(facets)))
        for facet in facets:
            f.write(struct.pack("<12fH", *map(float, facet), 0))
