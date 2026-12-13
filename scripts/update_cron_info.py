import subprocess
out = "/home/debian13/automated-usd-pipeline-wosj/data/output/cron_schedule.txt"
cron = subprocess.getoutput("crontab -l")
line = next((l.strip() for l in cron.splitlines() if l.strip() and not l.strip().startswith("#") and "watch_cron" not in l), "")
if not line:
    res = "Jadwal otomasi belum diatur"
else:
    m, h, dom, mon, dow = line.split()[:5]
    if m == "*" and h == "*" and dom == "*" and mon == "*" and dow == "*": res = "Update setiap 1 menit"
    elif m.startswith("*/"): res = "Update setiap " + m[2:] + " menit"
    elif h == "*" and dom == "*" and mon == "*" and dow == "*": res = "Update setiap 1 jam"
    elif h.startswith("*/"): res = "Update setiap " + h[2:] + " jam"
    elif dom != "*" and mon == "*" and dow == "*": res = "Update setiap tanggal " + dom + " (Day of Month)"
    elif mon != "*": res = "Update setiap bulan ke-" + mon + " (Month)"
    elif dow != "*": res = "Update setiap hari ke-" + dow + " (Day of Week)"
    else: res = "Jadwal kustom"
open(out, "w").write(res + "\n")
