import sys, re
import xml.parsers.expat as E
src, sw, mode = sys.argv[1], sys.argv[2], sys.argv[3]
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
sec={c['tag']:c for c in root['ch']}
def scan(pattern, maxline=10**9):
    out={}; inc=False
    for n,l in enumerate(open(sw, encoding='latin-1'), 1):
        if n>maxline: break
        code=l
        if inc:
            if '*/' in code: inc=False; code=code.split('*/',1)[1]
            else: continue
        if '/*' in code:
            pre,post=code.split('/*',1)
            if '*/' in post: code=pre+post.split('*/',1)[1]
            else: code=pre; inc=True
        code=code.split('//')[0]
        for m in re.finditer(pattern, code):
            out.setdefault(int(m.group(1)),[]).append((m.group(3),int(m.group(2)),n))
    return out
exp=scan(r'AppendTSL\(temp\.mid\((\d+), (\d+)\), "([^"]+)"\)')
allexp={}
for n,l in enumerate(open(sw, encoding='latin-1'), 1):
    for m in re.finditer(r'AppendTSL\(temp\.mid\((\d+), (\d+)\), "([^"]+)"\)', l):
        allexp.setdefault(int(m.group(1)),[]).append((m.group(3),int(m.group(2)),n))
comm={k:[t for t in v if t not in exp.get(k,[])] for k,v in allexp.items()}
comm={k:v for k,v in comm.items() if v}
imp=scan(r'GT100_default_replace\((\d+), (\d+), GetJsonHex\("([^"]+)"', 4495)
def esc(s): return s.replace('|','\\|').replace('\n',' ').strip()
def is_ascii(node):
    vals=[c['a'].get('value') for c in node['ch'] if c['tag']=='PARAM']
    return len(vals)>50 and vals[0]=='20'
def rng(a):
    mn,mx,dmn,dmx=a.get('name').split('/')
    u=a.get('desc','').strip()
    return f"{mn}..{mx} → {dmn}..{dmx}{(' '+u) if u else ''}"
def flat(node):
    parts=[]
    for c in node['ch']:
        a=c['a']
        if c['tag']=='PARAM':
            if a.get('value')=='range': parts.append(rng(a))
            else: parts.append(f"{a.get('value')}={a.get('name','').strip()}")
    return '; '.join(parts)
def vals(node, addr=None):
    subs=[c for c in node['ch'] if c['tag']=='DATA']
    if is_ascii(node): return 'ASCII 20..7D'
    if not subs: return flat(node)
    # multibyte
    if any(len([x for x in s['ch'] if x['tag']=='PARAM' and x['a'].get('value')!='range'])>40 for s in subs):
        return f"2 bytes (hi,lo); lista de alvos — ver Apêndice A (midi.xml linha {node['line']})"
    segs=[]; specials=[]
    for s in subs:
        h=int(s['a']['value'],16)
        for c in s['ch']:
            a=c['a']
            if a.get('value')=='range':
                mn,mx,dmn,dmx=a.get('name').split('/'); u=a.get('desc','').strip()
                segs.append((h,mn,mx,dmn,dmx,u))
            else:
                specials.append(f"{h:02X} {a.get('value')}={a.get('name','').strip()}")
    out="2 bytes (hi,lo), valor=hi·128+lo"
    if segs:
        f,l=segs[0],segs[-1]
        out+=f"; (hi,lo)=({f[0]:02X},{f[1]})..({l[0]:02X},{l[2]}) → {f[3]}..{l[4]}{(' '+f[5]) if f[5] else ''}"
    if specials: out+="; especiais: "+', '.join(specials)
    return out
def label(a):
    bits=[]
    for k in ('name','desc','customdesc'):
        b=a.get(k,'').strip()
        if b and b not in bits: bits.append(b)
    return ' / '.join(bits)
def fo(b,o): return b*141+11+o
def keys(d, f):
    return '; '.join(f"`{k}`{'[2B]' if sz>1 else ''}:{ln}" for k,sz,ln in d.get(f,[]))
if mode=='structure':
    for blk in sec['Structure']['ch']:
        b=int(blk['a']['value'],16)
        print(f"\n#### Bloco `60 00 {b:02X} 00`..`60 00 {b:02X} 7F` — rótulo no midi.xml: \"{blk['a'].get('name','').strip()}\" (linha {blk['line']})\n")
        print("| Endereço (temp) | Linha midi.xml | Rótulo midi.xml (name / desc / customdesc) | Valores: bruto → exibição | Chave TSL export (sysxWriter.cpp:linha) | Chave TSL import (linha) | Conf. |")
        print("|---|---|---|---|---|---|---|")
        rows=[]
        for sub in blk['ch']:
            for d in sub['ch']:
                rows.append(d)
        i=0
        while i<len(rows):
            d=rows[i]; o=int(d['a']['value'],16)
            v=vals(d); lb=label(d['a']); e=keys(exp,fo(b,o)); im=keys(imp,fo(b,o))
            cm=keys(comm,fo(b,o))
            if cm: e=(e+'; ' if e else '')+'(comentado) '+cm
            if (not v and not lb and not e and not im):
                j=i
                while j+1<len(rows):
                    d2=rows[j+1]; o2=int(d2['a']['value'],16)
                    if vals(d2) or label(d2['a']) or keys(exp,fo(b,o2)) or keys(imp,fo(b,o2)): break
                    j+=1
                o2=int(rows[j]['a']['value'],16)
                print(f"| `60 00 {b:02X} {o:02X}`{'..`'+format(o2,'02X')+'`' if j>i else ''} | {d['line']}{'–'+str(rows[j]['line']) if j>i else ''} | (sem definição) | — | — | — | NÃO ENCONTRADO |")
                i=j+1; continue
            if v=='ASCII 20..7D':
                j=i
                while j+1<len(rows) and vals(rows[j+1])=='ASCII 20..7D' and not keys(exp,fo(b,int(rows[j+1]['a']['value'],16))): j+=1
                if j>i and not e:
                    o2=int(rows[j]['a']['value'],16)
                    print(f"| `60 00 {b:02X} {o:02X}`..`{o2:02X}` | {d['line']}–{rows[j]['line']} | {esc(lb) or '(sem rótulo)'} ({j-i+1} bytes) | ASCII 20..7D | — | — | M |")
                    i=j+1; continue
            conf = 'M-A' if (v and e and '(comentado)' not in e) else ('M-A*' if (v and e) else ('M' if (v or e or im) else 'B'))
            print(f"| `60 00 {b:02X} {o:02X}` | {d['line']} | {esc(lb)} | {esc(v)} | {e} | {im} | {conf} |")
            i+=1
elif mode=='system':
    print("| Endereço | Linha midi.xml | Rótulo | Valores: bruto → exibição |")
    print("|---|---|---|---|")
    for l1 in sec['System']['ch']:
        for l2 in l1['ch']:
            for d in l2['ch']:
                v=vals(d); lb=label(d['a'])
                if not v and not lb: continue
                print(f"| `00 {l1['a']['value']} {l2['a']['value']} {d['a']['value']}` | {d['line']} | {esc(lb)} | {esc(v)} |")
elif mode=='targets':
    # Assign-1 target
    for blk in sec['Structure']['ch']:
        if blk['a']['value']!='08': continue
        for sub in blk['ch']:
            for d in sub['ch']:
                if d['a']['value']=='31':
                    print(f"Fonte: midi.xml linha {d['line']} (Assign-1 Target, 60 00 08 31–32).\n")
                    print("| hi | lo | valor (hi·128+lo) | alvo |"); print("|---|---|---|---|")
                    for s in d['ch']:
                        if s['tag']!='DATA': continue
                        h=int(s['a']['value'],16)
                        for c in s['ch']:
                            if c['a'].get('value')=='range': print(f"| {h:02X} | range | {rng(c['a'])} | |"); continue
                            lo=int(c['a']['value'],16)
                            print(f"| {h:02X} | {lo:02X} | {h*128+lo} | {esc(c['a'].get('name',''))} |")
elif mode=='cmp_targets':
    import hashlib
    for blk in sec['Structure']['ch']:
        for sub in blk['ch']:
            for d in sub['ch']:
                if 'Target' in d['a'].get('customdesc','')+d['a'].get('desc','') and any(c['tag']=='DATA' for c in d['ch']):
                    s=';'.join(c2['a'].get('value','')+c2['a'].get('name','') for c in d['ch'] for c2 in c['ch'])
                    print(blk['a']['value'], d['a']['value'], d['line'], hashlib.md5(s.encode()).hexdigest()[:8], sum(len(c['ch']) for c in d['ch']))
