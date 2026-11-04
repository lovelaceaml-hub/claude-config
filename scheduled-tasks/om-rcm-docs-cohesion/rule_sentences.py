"""Rule sentences of AGENTS.md "Rules by workflow" that are not word for word in their docs/workflows page.
Run from the project (or a worktree) root. Prints each differing sentence and the page text near it; last line "bad N".
Written by the docs cohesion sweep of 2026-10-28."""
import re,pathlib,difflib,sys
root=pathlib.Path('.')
a=(root/'AGENTS.md').read_text()
sec=a[a.index('## Rules by workflow'):a.index('## Daily worklist (chat)')]
norm=lambda s:re.sub(r'\s+',' ',s).strip()
def pagetext(pg): return norm(re.sub(r'\n\s*(- )?',' ',(root/f'docs/workflows/{pg}.md').read_text()))
blocks=re.split(r'\n### ',sec)[1:]
bad=0
for b in blocks:
    head,_,body=b.partition('\n')
    pages=re.findall(r'\(docs/workflows/([\w-]+)\.md\)',head)
    pg=pages[0] if pages else None
    bullets=[];buf=None
    for ln in body.split('\n'):
        m=re.match(r'From \[[\w-]+\]\(docs/workflows/([\w-]+)\.md\)',ln)
        if m:
            if buf: bullets.append((pg,buf))
            buf=None;pg=m.group(1);continue
        if ln.startswith('- '):
            if buf: bullets.append((pg,buf))
            buf=ln[2:]
        elif ln.startswith('  ') and buf is not None: buf+=' '+ln.strip()
        else:
            if buf: bullets.append((pg,buf)); buf=None
    if buf: bullets.append((pg,buf))
    for pg,t in bullets:
        P=pagetext(pg); t=norm(t)
        m=re.match(r'^([A-Z][\w ()]*?\)?): (.*)$',t)
        if m and len(m.group(1))<70 and t not in P: t=m.group(2)
        sents=re.split(r'(?<=[.)])\s+(?=[A-Z`"(])',t)
        for s in sents:
            if len(s)<15 or s in P: continue
            # tolerate trailing/leading punctuation
            if s.rstrip('.') in P: continue
            t2=re.sub(r'^[^:]{0,120}?\): |^[A-Z][\w ]{0,40}\([^)]*\): |^[A-Z][\w ]{0,40}: ','',s)
            if t2 in P: continue
            bad+=1
            key=s[:30]; idx=P.find(key)
            if idx<0:
                sm=difflib.SequenceMatcher(None,s,P,autojunk=False);mm=sm.find_longest_match(0,len(s),0,len(P)); idx=max(0,mm.b-mm.a)
            win=P[idx:idx+len(s)+40]
            print(f'--- [{pg}] AG: {s}\n    PG: {win}\n')
print('bad',bad)
