#!/usr/bin/env python3
"""Generates placeholder SFX + music (pure Python). Run from project root."""
import wave, struct, math, random, os
SR = 22050; random.seed(5)
ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "audio")
def write(sub, name, s):
    os.makedirs(os.path.join(ROOT, sub), exist_ok=True)
    with wave.open(os.path.join(ROOT, sub, name), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(SR)
        w.writeframes(b"".join(struct.pack("<h", max(-32767, min(32767, int(v*32767)))) for v in s))
def sine(f, t): return math.sin(2*math.pi*f*t)
def blip(f, dur, vol, dec): return [vol*sine(f, i/SR)*math.exp(-dec*i/SR) for i in range(int(dur*SR))]
write("sfx", "click.wav", blip(1400, 0.06, 0.4, 40)); write("sfx", "blip.wav", blip(620, 0.04, 0.25, 30))
write("sfx", "step.wav", [(random.random()*2-1)*0.18*math.exp(-60*i/SR) for i in range(int(0.07*SR))])
write("sfx", "zap.wav", [((random.random()*2-1)*0.5*math.exp(-12*i/SR) + 0.4*sine(1200*math.exp(-5*i/SR)+150, i/SR)*math.exp(-6*i/SR)) for i in range(int(0.45*SR))])
write("sfx", "powerdown.wav", [0.5*sine(500*math.exp(-3*i/SR), i/SR)*math.exp(-2.2*i/SR) for i in range(int(1.0*SR))])
a = []
for b in range(4): a += [0.35*(1 if sine(880, i/SR) > 0 else -1)*(1-i/(0.12*SR)*0.3) for i in range(int(0.12*SR))] + [0.0]*int(0.12*SR)
a += [0.0]*int(0.64*SR); write("sfx", "alarm.wav", a)
write("sfx", "hum.wav", [0.18*sine(60, i/SR)+0.10*sine(120, i/SR)+0.05*sine(180, i/SR) for i in range(2*SR)])
def melody(length, notes, step, decay, harm, vol):
    buf = [0.0]*int(SR*length)
    for i, f in enumerate(notes):
        if f is None: continue
        n0 = int(i*step*SR)
        for k in range(int(SR*step*3)):
            t = k/SR; v = vol*(sine(f, t)+harm*sine(f*2, t))*math.exp(-decay*t)
            buf[(n0+k) % len(buf)] += v
    return buf
sc = [261.63, 293.66, 329.63, 392.0, 440.0, 523.25]
pat = [0, 2, 4, 2, 1, 3, 5, 3, 0, 2, 4, 5, 4, 3, 2, 1]
m = melody(16, [sc[p]*(0.5 if (i//8) % 2 else 1) for i, p in enumerate(pat*2)], 0.5, 2.2, 0.25, 0.22)
for i in range(len(m)): t = i/SR; m[i] += 0.06*sine(130.8125, t)+0.05*sine(196.0, t)
write("music", "music_home.wav", m)
r = melody(8, [sc[p] for p in [0, 3, 2, 4, 1, 3, 2, 0]*2], 0.5, 1.5, 0.6, 0.18)
r = [v + (random.random()*2-1)*0.02 for v in r]
write("sfx", "radio.wav", r)

def glide(f0, f1, dur, vol):
    out = []
    for i in range(int(dur*SR)):
        t = i/SR; ph = 2*math.pi*(f0*t + (f1-f0)*t*t/(2*dur))
        out.append(vol*math.sin(ph)*math.sin(math.pi*i/(dur*SR)))
    return out
write("sfx", "chirp.wav", glide(2400, 3300, 0.08, 0.3) + [0.0]*int(0.03*SR) + glide(3200, 2500, 0.1, 0.3) + [0.0]*int(0.03*SR) + glide(2600, 3400, 0.07, 0.25))
write("sfx", "chime.wav", [0.25*sum(a*sine(f, i/SR)*math.exp(-dd*i/SR) for f, a, dd in [(880, 1.0, 2.2), (1318.5, 0.6, 3.0), (1760, 0.4, 4.0), (2217, 0.3, 5.0)]) for i in range(int(1.8*SR))])
y = 0.0; st = []
for i in range(4*SR):
    y = y*0.985 + (random.random()*2-1)*0.015; st.append(0.9*y + 0.01*sine(90, i/SR))
write("sfx", "street.wav", st)

ph = 0.0; mw = []
for i in range(int(0.55*SR)):
    t = i/SR; f = 480 + 420*math.sin(math.pi*t/0.55) + 14*math.sin(2*math.pi*30*t)
    ph += 2*math.pi*f/SR; mw.append(0.35*math.sin(ph)*math.sqrt(math.sin(math.pi*t/0.55)))
write("sfx", "meow.wav", mw)
write("sfx", "pop.wav", [0.4*sine(900, i/SR)*math.exp(-45*i/SR) + (random.random()*2-1)*0.2*math.exp(-80*i/SR) for i in range(int(0.1*SR))])
write("sfx", "bell.wav", [0.3*(sine(2200, i/SR)+0.5*sine(3300, i/SR))*math.exp(-6*i/SR) for i in range(int(0.9*SR))])

write("sfx", "gate.wav", [((random.random()*2-1)*0.18 + 0.3*sine(180-90*i/(0.7*SR), i/SR)) * math.sin(math.pi*i/(0.7*SR)) for i in range(int(0.7*SR))])
write("sfx", "plate.wav", [0.45*sine(260, i/SR)*math.exp(-22*i/SR) for i in range(int(0.15*SR))])

print("audio ok")
