import itertools,re,sys
ORDER={0:['pe','up','down','right','left'],1:['up','down','right','left','pe'],2:['down','right','left','pe','up'],
       3:['right','left','pe','up','down'],4:['left','pe','up','down','right']}
NXT={'pe':1,'up':2,'down':3,'right':4}  # else -> 0
def grant(prio,req):
    for n in ORDER.get(prio,ORDER[0]):
        if n in req: return n
def reach(cands):
    seen={0}; todo=[0]
    while todo:
        p=todo.pop()
        for k in range(2,len(cands)+1):       # contention only
            for req in itertools.combinations(cands,k):
                g=grant(p,set(req)); q=NXT.get(g,0)
                if q not in seen: seen.add(q); todo.append(q)
    return seen
def cands(out,x,y):
    c={'pe':['up','down','right','left'],'up':['pe','down','right','left'],'down':['pe','up','right','left'],
       'right':['pe','left'],'left':['pe','right']}[out]
    ok={'up':y>0,'down':y<3,'right':x<3,'left':x>0,'pe':True}
    return [i for i in c if ok[i]]
def constbits(out,x,y):
    c=cands(out,x,y)
    vals=reach(c)       # contention possible only if >=2 candidates
    bits=[]
    for b in range(3):   # bit b of 3-bit value (b=0 LSB)
        if all(((v>>b)&1)==0 for v in vals): bits.append(b)
    return bits
if __name__=='__main__':
    for out in ['pe','up','down','right','left']:
        for (x,y) in [(1,1),(0,0),(3,3),(0,1),(1,0)]:
            print(out,(x,y),cands(out,x,y),sorted(reach(cands(out,x,y))),constbits(out,x,y))
