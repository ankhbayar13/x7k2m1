import subprocess,resource,os,sys
def run(p,n):
    a=resource.getrusage(resource.RUSAGE_CHILDREN); r=subprocess.run(['/tmp/gd/Godot_v4.5.1-stable_linux.x86_64','--headless','--path','/tmp/god/'+p,'--','--bench','--season=1'],env={**os.environ,'BN':str(n)},capture_output=True,text=True,timeout=60)
    b=resource.getrusage(resource.RUSAGE_CHILDREN); return b.ru_utime+b.ru_stime-a.ru_utime-a.ru_stime
for i in range(2):
    for p in ('p_old','project'): print(p,'cpu ms per frame %.2f'%((run(p,2400)-run(p,400))/2000*1000),flush=True)
