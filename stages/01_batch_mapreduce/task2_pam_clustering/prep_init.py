# prep_init.py
import sys
init = sys.argv[1]
with open(init) as f:
    lines = [ln.strip() for ln in f if ln.strip()]

V = int(lines[0].split()[0])
seeds = [tuple(map(float, ln.replace(",", " ").split())) for ln in lines[1:]]

with open("medoids.txt","w") as g:
    for x,y in seeds:
        g.write(f"{x}\t{y}\n")

with open("medoids_ids.txt","w") as g:
    for i,(x,y) in enumerate(seeds):
        g.write(f"{i}\t{x}\t{y}\n")

with open("prep_init_out.txt","w") as g:
    g.write(str(V))
