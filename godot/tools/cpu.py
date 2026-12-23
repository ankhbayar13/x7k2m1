# cpu.py project [args]: processor time per frame, panning and zooming (headless; start-up cost taken off)
import subprocess,resource,os,sys
def run(n,z):
    e={**os.environ,'BN':str(n)}; 
    if z: e['ZM']='1'
    a=resource.getrusage(resource.RUSAGE_CHILDREN); r=subprocess.run(['/tmp/gd/Godot_v4.5.1-stable_linux.x86_64','--headless','--path',sys.argv[1],'--','--bench','--season=1',*sys.argv[2:]],env=e,capture_output=True,text=True,timeout=25)
    b=resource.getrusage(resource.RUSAGE_CHILDREN); return b.ru_utime+b.ru_stime-a.ru_utime-a.ru_stime
for z in (0,1): print('zoom' if z else 'pan','%.2f ms'%((run(1300,z)-run(300,z))/1000*1000),flush=True)
