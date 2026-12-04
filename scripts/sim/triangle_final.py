import random, statistics as st, sys
CLOCK=999
HP=100.0
CHIP=15
DEB=['exposed','bleed','blinded']
def new(): return {'hp':HP,'b':0,'m':0,'c':{},'look':0,'ward':0.0}
def cp(p): q=dict(p); q['c']=dict(p['c']); return q
COST={'S':('b',3),'G':('b',2),'E':('b',2),'P':('m',3),'W':('m',3)}
def exh(p,k): return p[k]>10
def sdmg(P,i,j):
    d=32.0*(0.4 if exh(P[i],'b') else 1)
    if P[i]['c'].pop('emp',None): d*=1.25
    if 'exposed' in P[j]['c']: d*=1.5
    return d
def resolve(S,A,B,a,b):
    P=[A,B]; m=[a,b]; dmg=[0.0,0.0]; spell=[x[0]=='P' for x in m]; cancel=[False,False]
    t=[x[0] for x in m]
    for i in (0,1):
        j=1-i
        if t[i]!='S': continue
        d=sdmg(P,i,j)
        if S=='c' and P[j]['ward']>0 or (S=='c' and t[j]=='W'):
            w=max(P[j]['ward'],0.75 if t[j]=='W' else 0); d*=1-w; P[j]['ward']=0
        elif t[j]=='G':
            if S=='b': d=0; dmg[i]+=10; P[j]['look']=0 if 'blinded' in P[j]['c'] else 1
            else: d*=0.25; dmg[i]+=10      # a: guard blocks most
        elif t[j]=='E':
            if exh(P[j],'b'): pass
            else: d=0; P[j]['look']=1
        if t[j]=='P': cancel[j]=True
        dmg[j]+=d
        if d>0: P[i]['c'].pop('blinded',None)
    # structure a: guard catches evade
    if S=='a':
        for i in (0,1):
            if t[i]=='G' and t[1-i]=='E': P[1-i]['c']['exposed']=1; P[i]['look']=1
    for i in (0,1):
        j=1-i
        if t[i]=='W': P[i]['ward']=0.75
        if spell[i] and not cancel[i]:
            if S=='a' and t[j]=='E' and not exh(P[j],'b'): continue  # evade dodges spells in a
            dur=1 if exh(P[i],'m') else 2
            eff=m[i][1:]
            if eff=='emp': P[i]['c']['emp']=1
            else: P[j]['c'][eff]=dur
            if t[j] in 'GEW' or (S=='c' and P[j]['ward']>0): dmg[j]+=CHIP*(1.5 if 'exposed' in P[j]['c'] else 1)
            P[i]['c'].pop('bleed',None)
        if t[i]=='G': P[i]['c'].pop('exposed',None)
        if t[i] in 'EW': P[i]['c'].pop('drained',None)
    for i in (0,1):
        if 'bleed' in P[i]['c']: dmg[i]+=5
        P[i]['hp']-=dmg[i]
        if dmg[i]>0 and not spell[i]: P[i]['c'].pop('emp',None)
        pool,c=COST[t[i]]; P[i][pool]+=c
        other='m' if pool=='b' else 'b'
        if 'drained' not in P[i]['c']: P[i][other]=max(0,P[i][other]-2)
        if t[i]=='G' and t[1-i]=='G': P[i]['b']=max(0,P[i]['b']-2)
        for k in list(P[i]['c']):
            if k=='emp': continue
            P[i]['c'][k]-=1
            if P[i]['c'][k]<=0: del P[i]['c'][k]
TYPES={'a':['S','G','E','P'],'b':['S','G','P'],'c':['S','P','W']}
def moves(S,p,o): 
    out=[]
    for t in TYPES[S]:
        if t=='P': out+=['P'+d for d in DEB if d not in o['c']]+(['Pemp'] if 'emp' not in p['c'] else [])
        else: out.append(t)
    return out
def ev(A,B):
    cv=lambda p:sum({'exposed':12,'bleed':8,'drained':6,'blinded':10}.get(k,0) for k in p['c'])-(8 if 'emp' in p['c'] else 0)-10*p['ward']
    st_=lambda p:2*(max(0,p['b']-10)+max(0,p['m']-10))
    return A['hp']-B['hp']+cv(B)-cv(A)+8*(A['look']-B['look'])-st_(A)+st_(B)
def step(S,A,B,x,y):
    A2,B2=cp(A),cp(B); resolve(S,A2,B2,x,y); return A2,B2
class Agent:
    def __init__(s,S,kind): s.S=S; s.kind=kind; s.seen={}
    def dist(s,B,A):
        ms=moves(s.S,B,A); tot=sum(s.seen.get(t[0],1) for t in ms)
        return [(mv,s.seen.get(mv[0],1)/tot/ sum(1 for z in ms if z[0]==mv[0])) for mv in ms]
    def pick(s,A,B,known=None):
        ms=moves(s.S,A,B)
        if s.kind=='random': return random.choice(ms)
        opp=[(known,1.0)] if known else s.dist(B,A)
        best=None
        for x in ms:
            v=0
            for y,p in opp:
                A2,B2=step(s.S,A,B,x,y); v1=ev(A2,B2)-ev(A,B)
                if s.kind=='look2' and A2['hp']>0 and B2['hp']>0:
                    o2=s.dist(B2,A2)
                    v1+=0.7*max(sum(q*(ev(*step(s.S,A2,B2,x2,y2))-ev(A2,B2)) for y2,q in o2) for x2 in moves(s.S,A2,B2))
                v+=p*v1
            v+=random.uniform(-1,1)
            if best is None or v>best[0]: best=(v,x)
        return best[1]
def fight(S,k1,k2):
    A,B=new(),new(); a,b=Agent(S,k1),Agent(S,k2); use=[]
    for r in range(1,40):
        for p,o in ((A,B),(B,A)):
            if 'blinded' in p['c']: p['look']=0; o['look']=1
        if A['look'] and not B['look']: y=b.pick(B,A); x=a.pick(A,B,known=y)
        elif B['look'] and not A['look']: x=a.pick(A,B); y=b.pick(B,A,known=x)
        else: x=a.pick(A,B); y=b.pick(B,A)
        A['look']=B['look']=0
        a.seen[y[0]]=a.seen.get(y[0],1)+1; b.seen[x[0]]=b.seen.get(x[0],1)+1
        use+=[x,y]; resolve(S,A,B,x,y)
        if r>=CLOCK: A['hp']-=5; B['hp']-=5
        if A['hp']<=0 or B['hp']<=0: return r,use
    return 40,use
def run(S,k1,k2,n):
    L=[];U=[]
    for _ in range(n): r,u=fight(S,k1,k2); L.append(r); U+=u
    ts=TYPES[S]; mix={t:f"{sum(1 for z in U if z[0]==t)/len(U):.0%}" for t in ts}
    sp=[z[1:] for z in U if z[0]=='P']; spm={d:f"{sp.count(d)/max(1,len(sp)):.0%}" for d in DEB+['emp']}
    print(f"  {k1} vs {k2}: rounds median {st.median(L)} (p10-p90 {sorted(L)[n//10]}-{sorted(L)[9*n//10]}) mix {mix} spells {spm}")
def fp(S,it=4000):
    A,B=new(),new(); ms=moves(S,A,B); cnt={m:1 for m in ms}
    for _ in range(it):
        tot=sum(cnt.values())
        bx=max(ms,key=lambda x:sum(cnt[y]/tot*(ev(*step(S,A,B,x,y))) for y in ms)); cnt[bx]+=1
    tot=sum(cnt.values()); agg={}
    for m,c in cnt.items(): agg[m[0]]=agg.get(m[0],0)+c/tot
    print('  fictitious play', {k:f'{v:.0%}' for k,v in agg.items()})

random.seed(11)
HP=100.0; CHIP=15
fp('b',3000); run('b','look2','random',150); run('b','look2','look2',int(sys.argv[1]))
