import re,sys
L=open(sys.argv[1]).read().split('\n')
for i,l in enumerate(L,1):
    if l.startswith('define'): fn=l.split('@')[1].split('(')[0]; blk=0; call=None
    elif re.match(r'^[A-Za-z0-9_.$-]+:',l): blk+=1
    elif re.search(r'\bcall\b',l):
        if call is None: call=i
    elif ' alloca ' in l and blk==1 and call:
        print(f'{fn}: entry-block alloca at line {i} after call at line {call}')
