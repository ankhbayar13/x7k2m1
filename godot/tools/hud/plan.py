# plan.py edits.json : changes rows of the big list in GODOT-PLAN.md ([group, start of the row, status, new text]; start "+" adds a row) and counts everything again
import json,sys,re
P='/home/claude/gdt/GODOT-PLAN.md'; L=open(P).read().split('\n'); E=json.load(open(sys.argv[1])); ST=['бүрэн','өнгөцхөн','хийгээгүй']
def span(g):
    a=next(i for i,l in enumerate(L) if l.startswith(f'### {g}. ')); b=next((i for i in range(a+1,len(L)) if L[i].startswith('#')),len(L)); return a,b
for g,s,st,t in E:
    a,b=span(g); assert st in ST
    if s=='+': k=max(i for i in range(a,b) if L[i].startswith('- **')); L.insert(k+1,f'- **{st}** {t}'); continue
    m=[i for i in range(a,b) if re.match(r'- \*\*\w+\*\* '+re.escape(s),L[i])]; assert len(m)==1,(g,s,len(m)); L[m[0]]=f'- **{st}** {t or L[m[0]].split("** ",1)[1]}'
T=[0,0,0]
for g in range(1,27):
    a,b=span(g); n=[sum(L[i].startswith(f'- **{s}**') for i in range(a,b)) for s in ST]; T=[x+y for x,y in zip(T,n)]
    k=next(i for i in range(a,b) if re.match(r'\d+ бүрэн, ',L[i])); L[k]=f'{n[0]} бүрэн, {n[1]} өнгөцхөн, {n[2]} хийгээгүй'
    k=next(i for i,l in enumerate(L) if re.match(rf'{g}\. .*\(\d+ бүрэн, ',l)); L[k]=re.sub(r': \d+ \(.*',f': {sum(n)} ({n[0]} бүрэн, {n[1]} өнгөцхөн, {n[2]} хийгээгүй)',L[k])
k=next(i for i,l in enumerate(L) if l.startswith('**Нийт ')); L[k]=f'**Нийт {sum(T)} зүйл: {T[0]} бүрэн, {T[1]} өнгөцхөн, {T[2]} хийгээгүй**'; print(L[k]); open(P,'w').write('\n'.join(L))
