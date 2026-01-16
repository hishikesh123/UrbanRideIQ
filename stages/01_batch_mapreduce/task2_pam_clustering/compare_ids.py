# compare_ids.py
import sys

def load(path):
    S=set()
    with open(path) as f:
        for ln in f:
            ln=ln.strip()
            if not ln: continue
            parts=ln.split()
            if len(parts)!=3: continue
            cid,x,y=parts
            S.add((int(cid), float(x), float(y)))
    return S

a=load(sys.argv[1]); b=load(sys.argv[2])
sys.exit(0 if a==b else 1)
