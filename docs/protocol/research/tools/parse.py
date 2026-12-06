import sys, re, json
import xml.etree.ElementTree as ET
src = sys.argv[1]  # utf-8 midi.xml
sw = sys.argv[2]   # sysxWriter.cpp
# line-number aware parse
class LP(ET.XMLParser):
    pass
parser = ET.XMLPullParser(events=('start','end'))
lines = open(src, encoding='utf-8').read().split('\n')
# Use expat directly for line numbers
import xml.parsers.expat as E
stack=[]; root=None
def st(name, attrs):
    global root
    node={'tag':name,'a':attrs,'line':p.CurrentLineNumber,'ch':[]}
    if stack: stack[-1]['ch'].append(node)
    else: root=node
    stack.append(node)
def en(name): stack.pop()
p=E.ParserCreate(); p.StartElementHandler=st; p.EndElementHandler=en
p.Parse(open(src,"rb").read().decode("utf-8-sig").replace("utf-16","utf-8",1).encode("utf-8"), True)
sec = {c['tag']:c for c in root['ch']}

# TSL maps
exp={}; imp={}
for n,l in enumerate(open(sw, encoding='latin-1'), 1):
    s=l.strip()
    if s.startswith('//') or s.startswith('/*'): continue
    m=re.match(r'\s*AppendTSL\(temp\.mid\((\d+), (\d+)\), "([^"]+)"\)', l)
    if m and '*/' not in l.split(';')[0]:
        exp.setdefault(int(m.group(1)),[]).append((m.group(3),int(m.group(2)),n))
    m=re.match(r'\s*GT100_default_replace\((\d+), (\d+), GetJsonHex\("([^"]+)"', l)
    if m:
        imp.setdefault(int(m.group(1)),[]).append((m.group(3),int(m.group(2)),n))
# handle /* ... */ blocks crudely: recompute excluding block-comment regions
def scan(pattern):
    out={}; inc=False
    for n,l in enumerate(open(sw, encoding='latin-1'), 1):
        code=l
        if inc:
            if '*/' in code: inc=False; code=code.split('*/',1)[1]
            else: continue
        if '/*' in code:
            pre,post=code.split('/*',1)
            if '*/' in post: code=pre+post.split('*/',1)[1]
            else: code=pre; inc=True
        code=code.split('//')[0]
        m=re.search(pattern, code)
        if m: out.setdefault(int(m.group(1)),[]).append((m.group(3),int(m.group(2)),n))
    return out
exp=scan(r'AppendTSL\(temp\.mid\((\d+), (\d+)\), "([^"]+)"\)')
imp=scan(r'GT100_default_replace\((\d+), (\d+), GetJsonHex\("([^"]+)"')

def esc(s): return s.replace('|','\\|').replace('\n',' ')
def vals(node):
    parts=[]
    for c in node['ch']:
        a=c['a']
        if c['tag']=='PARAM':
            if a.get('value')=='range':
                parts.append('range %s%s'%(a.get('name'), (' ['+a.get('desc','').strip()+']') if a.get('desc','').strip() else ''))
            else:
                nm=a.get('name','')
                parts.append('%s=%s'%(a.get('value'), nm))
        elif c['tag']=='DATA':
            sub=vals(c)
            parts.append('{byte%s: %s}'%(a.get('value'), sub))
    return '; '.join(parts)
def label(a):
    bits=[a.get(k,'').strip() for k in ('name','desc','customdesc')]
    return ' / '.join(b for b in bits if b)

mode=sys.argv[3]
def addr_of(b, o): return b*141+11+o
if mode=='structure':
    S=sec['Structure']
    for blk in S['ch']:
        b=int(blk['a']['value'],16)
        print(f"\n#### Bloco `60 00 {b:02X} xx` — rótulo XML \"{blk['a'].get('name','').strip()}\" (midi.xml linha {blk['line']})\n")
        print("| Endereço | Off | Linha XML | Rótulo (name / desc / customdesc) | Valores (bruto=exibição) | Chave TSL (export: linha sysxWriter.cpp) | Chave TSL (import) |")
        print("|---|---|---|---|---|---|---|")
        for sub in blk['ch']:
            for d in sub['ch']:
                o=int(d['a']['value'],16)
                v=vals(d)
                if o<16 and b==0 and v.count('=')>50: v='ASCII 20..7D (tabela de caracteres)'
                if b>=0x0B and b<=0x0F and v.count('=')>50: v='ASCII (tabela de caracteres)'
                fo=addr_of(b,o)
                e='; '.join(f"`{k}`{'('+str(sz)+'B)' if sz>1 else ''}:{ln}" for k,sz,ln in exp.get(fo,[]))
                i='; '.join(f"`{k}`:{ln}" for k,sz,ln in imp.get(fo,[]))
                print(f"| `60 00 {b:02X} {o:02X}` | {o:02X} | {d['line']} | {esc(label(d['a']))} | {esc(v)} | {e} | {i} |")
elif mode=='section':
    S=sec[sys.argv[4]]
    def walk(n, path):
        for c in n['ch']:
            if c['tag']=='LSB':
                walk(c, path+[c['a']['value']])
            else:
                print(f"| `{' '.join(path)} {c['a'].get('value')}` | {c['line']} | {esc(label(c['a']))} | {esc(vals(c))} |")
    walk(S, [])
elif mode=='tslonly':
    # TSL keys whose offset has no XML entry
    have=set()
    for blk in sec['Structure']['ch']:
        b=int(blk['a']['value'],16)
        for sub in blk['ch']:
            for d in sub['ch']: have.add(addr_of(b,int(d['a']['value'],16)))
    for fo in sorted(set(exp)|set(imp)):
        if fo not in have:
            print(fo, divmod(fo,141), exp.get(fo), imp.get(fo))
elif mode=='diff':
    for fo in sorted(set(exp)|set(imp)):
        ek={k for k,_,_ in exp.get(fo,[])}; ik={k for k,_,_ in imp.get(fo,[])}
        if ek!=ik: print(fo, divmod(fo,141), sorted(ek), sorted(ik))
