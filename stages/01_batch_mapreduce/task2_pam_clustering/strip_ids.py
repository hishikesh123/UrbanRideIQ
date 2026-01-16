# strip_ids.py
import sys
with open(sys.argv[1]) as f:
    for ln in f:
        ln=ln.strip()
        if not ln: continue
        parts=ln.split()
        if len(parts)!=3: continue
        _,x,y=parts
        print(f"{x}\t{y}")
