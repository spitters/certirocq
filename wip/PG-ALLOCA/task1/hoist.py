import re,sys
# hoist.py MODE IN OUT ; MODE=entry (entry-block allocas to the top) | all (every alloca to the top of the entry block)
mode,src,dst=sys.argv[1:4]
L=open(src).read().split('\n'); out=[]; i=0
lab=lambda s: re.match(r'^[A-Za-z0-9_.$-]+:',s)
while i<len(L):
    l=L[i]; out.append(l); i+=1
    if l.startswith('define '):
        body=[]
        while L[i]!='}': body.append(L[i]); i+=1
        head=[body[0]]; rest=body[1:]
        al=[]; keep=[]; inentry=True
        for b in rest:
            if lab(b): inentry=False
            if re.match(r'^\s*%\S+ = alloca ',b) and (inentry or mode=='all'): al.append(b)
            else: keep.append(b)
        out+=head+al+keep
open(dst,'w').write('\n'.join(out))
