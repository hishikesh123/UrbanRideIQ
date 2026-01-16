# print_iter_medoids.py
import sys
rows=[]
with open(sys.argv[1]) as f:
    for ln in f:
        ln=ln.strip()
        if not ln: continue
        parts=ln.split()
        if len(parts)!=3: continue
        cid,x,y=parts
        rows.append((int(cid), x, y))
for _,x,y in sorted(rows):
    print(f"{x}\t{y}")
