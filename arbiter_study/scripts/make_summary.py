import re, os, subprocess
R = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'results')
ROOT = os.path.join(R, '..', '..')
V = ["A_ours", "B_scan", "C_fixed", "D_rr_always"]
LBL = {"A_ours": "A ours (priority skip)", "B_scan": "B naive scan RR", "C_fixed": "C fixed priority", "D_rr_always": "D textbook RR"}
SC = ["S1 Left only, 10% load", "S2 Left only, 30% load", "S3 PE+Left, 30% each", "S4 Uniform light (10% total)",
      "S5 Uniform 50% total", "S6 Uniform 95% total", "S7 Hotspot PE 50%, others 10%",
      "S8 Uniform 50%, downstream ready 50%", "S9 Saturated (all always request)"]
out = []
# ---- unit level
rows = []
for l in open(os.path.join(R, 'unit_raw.txt')):
    if not l.startswith('RESULT'): continue
    d = {'v': l.split()[1]}
    for k in ('thr', 'lost', 'reqcyc'): d[k] = re.search(k + r'=([\d.]+)', l).group(1)
    d['g'] = re.search(r'grants_pe=(\d+) up=(\d+) dn=(\d+) rt=(\d+) lf=(\d+)', l).groups()
    d['mx'] = re.search(r'maxlat_pe=(\d+) up=(\d+) dn=(\d+) rt=(\d+) lf=(\d+)', l).groups()
    al = re.search(r'avglat_pe=(\S+) up=(\S+) dn=(\S+) rt=(\S+) lf=(\S+)', l).groups()
    d['al'] = [float(x) if re.fullmatch(r'\d+\.\d+', x) else float(x.split('.')[0]) for x in al]
    d['bk'] = re.search(r'backlog=([\d,-]+)', l).group(1)
    rows.append(d)
out.append("TABLE 1  UNIT-LEVEL ARBITER SWEEP (one output controller, 5 requesters, 20,000 cycles; saturated case 5,000)")
out.append("  thr = grants/cycle; lost = cycles with a request waiting, free output buffer, and NO grant; latency in cycles (1 = granted next cycle)")
for si, s in enumerate(SC):
    out.append(f"\n  {s}")
    out.append(f"  {'arbiter':24s} {'thr':>6s} {'lost':>6s} | avg latency PE/UP/DN/RT/LF | max latency PE/UP/DN/RT/LF | grants PE/UP/DN/RT/LF | final backlog")
    for v in V:
        r = [x for x in rows if x['v'] == v][si]
        out.append(f"  {LBL[v]:24s} {r['thr']:>6s} {r['lost']:>6s} | {'/'.join(f'{x:.1f}' for x in r['al']):26s} | {'/'.join(r['mx']):26s} | {'/'.join(r['g'])} | {r['bk']}")
# ---- synthesis
out.append("\n\nTABLE 2  HARDWARE COST (Design Compiler, FreePDK45 gscl45nm, whole router_output_ctrl incl. 2x64-bit buffers)")
sy = {}
for l in open(os.path.join(R, 'synth_raw.txt')).read().split('\n')[1:]:
    t = l.split()
    if len(t) >= 6: sy[(t[0], t[1])] = t
out.append(f"  {'arbiter':24s} {'area@11ns um^2':>15s} {'vs A':>7s} {'cells':>6s} | {'data arrival @1.2ns period (ns)':>32s} {'slack':>6s}")
a0 = float(sy[("A_ours", "11.0")][2])
for v in V:
    a = float(sy[(v, "11.0")][2]); f = sy[(v, "1.2")]
    out.append(f"  {LBL[v]:24s} {a:15.1f} {100*(a/a0-1):+6.1f}% {sy[(v,'11.0')][3]:>6s} | {f[5]:>32s} {f[4]:>6s}")
out.append(f"  chip impact of A vs C: (A-C) x 80 output controllers = {(a0-float(sy[('C_fixed','11.0')][2]))*80:,.0f} um^2 = {100*(a0-float(sy[('C_fixed','11.0')][2]))*80/8056181.068:.2f}% of the 8,056,181 um^2 synthesized chip")
# ---- chip level
out.append("\n\nTABLE 3  FULL 16-NODE CHIP, RTL SIMULATION WITH EACH ARBITER (cycles until every node fetched end-of-program: max / mean over 16 nodes)")
ch = {}
for l in open(os.path.join(R, 'chip_raw.txt')):
    p = l.rstrip('\n').split('|')
    if len(p) == 4: ch[(p[0], p[1])] = (p[2], list(map(int, p[3].split())))
T = ["cmp_test", "r2e_cpu", "r2f_comm", "r2g_addrmap", "r2h_blocking", "r2i_tight"]
out.append(f"  {'program':14s} " + ' '.join(f'{LBL[v][:22]:>26s}' for v in V))
for t in T:
    cells = []
    for v in V:
        p, c = ch[(v, t)]
        cells.append(f"{'PASS' if 'PASSED' in p else 'FAIL'} {max(c):4d}/{sum(c)/len(c):6.1f}")
    out.append(f"  {t:14s} " + ' '.join(f'{x:>26s}' for x in cells))
# ---- variant diffs
out.append("\n\nTABLE 4  WHAT EACH VARIANT CHANGES vs design/router_output_ctrl.v (lines differing)")
for v in V[1:]:
    n = subprocess.run(f"diff {ROOT}/design/router_output_ctrl.v {R}/../rtl/{v}.v | grep -c '^[<>]'", shell=True, capture_output=True, text=True).stdout.strip()
    out.append(f"  {LBL[v]:24s}: {n} differing lines")
open(os.path.join(R, 'summary.txt'), 'w').write('\n'.join(out) + '\n')
print('\n'.join(out))
