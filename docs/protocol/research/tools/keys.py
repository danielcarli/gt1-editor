import json,sys,re
tsl=json.load(open(sys.argv[1],encoding='utf-8'))['patchList'][0]['params']
src=open(sys.argv[2],encoding='latin-1').read().split('\n')
allm={}
for n,l in enumerate(src,1):
    for m in re.finditer(r'AppendTSL\(temp\.mid\((\d+), (\d+)\), "([^"]+)"\)',l):
        allm.setdefault(m.group(3),[]).append(('exp',int(m.group(1)),n,'//' in l.split('AppendTSL')[0] or '/*' in l))
    for m in re.finditer(r'GT100_default_replace\((\d+), (\d+), GetJsonHex\("([^"]+)"',l):
        allm.setdefault(m.group(3),[]).append(('imp',int(m.group(1)),n,'//' in l.split('GT100_default_replace')[0]))
missing=[k for k in tsl if k not in allm]
print("TSL keys without any mapping:", missing)
# offsets conflicts
conf=[]
for k,v in allm.items():
    offs={o for _,o,_,_ in v}
    if len(offs)>1: conf.append((k,v))
print("keys with >1 offset:", len(conf))
for k,v in conf[:40]: print(k,v)
