# Дүрүүдийн ярианы дуу (ElevenLabs): python3 tools/build_yaria_duu.py эх_хавтас гаралт   (ffmpeg)
# Эх: b1_01.mp3 ... (бүлэг_дугаар, нэр нь yaria.gd LINE-тэй ижил). Гаралт: төслийн duu_web/yaria/ (repo нийтэд нээлттэй тул дууг энд хадгалахгүй)
# Эхний, сүүлийн чимээгүйг тайрч, чангыг тэгшилнэ (-17 LUFS), моно 96 kbps
import sys, os, glob, json, subprocess
I, O = sys.argv[1:3]; os.makedirs(O, exist_ok=True)
CUT = 'silenceremove=start_periods=1:start_threshold=-45dB:start_silence=0.03'
EVEN = 'highpass=f=70,' + CUT + ',areverse,' + CUT.replace('0.03', '0.12') + ',areverse'
for f in sorted(glob.glob(f'{I}/b*_*.mp3')):
    r = subprocess.run(['ffmpeg', '-hide_banner', '-i', f, '-af', EVEN + ',apad=whole_dur=3.2,loudnorm=I=-17:TP=-1.5:print_format=json', '-f', 'null', '-'], capture_output=True, text=True, check=True).stderr
    m = json.loads(r[r.rindex('{'):r.rindex('}') + 1]); up = min(-17 - float(m['input_i']), 14)   # богино дуунд ч нэг л хэмжээгээр өсгөнө: шахаж гажуудуулахгүй, оргилыг alimiter барина
    o = f'{O}/{os.path.basename(f)}'; subprocess.run(['ffmpeg', '-v', 'error', '-y', '-i', f, '-af', f'{EVEN},volume={up:.2f}dB,alimiter=limit=0.84:level=0', '-ac', '1', '-ar', '44100', '-b:a', '96k', '-map_metadata', '-1', o], check=True)
    s = float(subprocess.run(['ffprobe', '-v', 'error', '-show_entries', 'format=duration', '-of', 'csv=p=0', o], capture_output=True, text=True).stdout); print(f'{os.path.basename(f)} {s:.2f} s  {up:+.1f} dB')
