import math
import struct
import wave
import random
import os

def write_wav(filename, samples, sample_rate=44100):
    with wave.open(filename, 'w') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(sample_rate)
        packed = bytearray()
        for s in samples:
            s_clamped = max(-1.0, min(1.0, s))
            val = int(s_clamped * 32767.0)
            packed.extend(struct.pack('<h', val))
        w.writeframes(packed)
    print(f"Generated {filename} ({len(samples)/sample_rate:.2f}s, {len(packed)/1024:.1f} KB)")

def generate_hazard_relay(filename):
    # Tactile 12V mechanical automotive flasher relay double-tick: 'tick-tock' loop
    sample_rate = 44100
    total_duration = 0.95 # ~63 blinks per minute
    total_samples = int(sample_rate * total_duration)
    samples = [0.0] * total_samples
    
    # Tick 1 at t=0.0s (ON click)
    # Tick 2 at t=0.45s (OFF clack)
    for tick_t, tone_freq, grit_dur in [(0.02, 1850.0, 0.018), (0.46, 1420.0, 0.022)]:
        start_i = int(tick_t * sample_rate)
        tick_samples = int(grit_dur * sample_rate)
        for i in range(tick_samples):
            t = i / float(sample_rate)
            # exponential snap envelope
            env = math.exp(-t * 260.0)
            tone = math.sin(t * 2.0 * math.pi * tone_freq) * 0.4
            noise = (random.random() * 2.0 - 1.0) * 0.6
            sub = math.sin(t * 2.0 * math.pi * 320.0) * 0.35
            samples[start_i + i] = (tone + noise + sub) * env * 0.65
            
    write_wav(filename, samples, sample_rate)

def generate_foghorn(filename):
    # Deep maritime foghorn blast: ~110Hz fundamental with warm 2nd & 3rd harmonics and slow coastal reverb tail
    sample_rate = 44100
    blast_duration = 3.5
    tail_duration = 3.5
    total_duration = blast_duration + tail_duration
    total_samples = int(sample_rate * total_duration)
    samples = [0.0] * total_samples
    
    f0 = 104.0 # Low G# / A
    for i in range(total_samples):
        t = i / float(sample_rate)
        if t < blast_duration:
            # Attack and sustain
            attack = min(1.0, t / 0.4)
            decay = 1.0 - 0.15 * (t / blast_duration)
            env = attack * decay
        else:
            # Reverb echo tail
            tail_t = t - blast_duration
            env = math.exp(-tail_t * 1.2) * 0.85
            
        # Rich multi-harmonic brassy horn
        h1 = math.sin(t * 2.0 * math.pi * f0) * 0.55
        h2 = math.sin(t * 2.0 * math.pi * f0 * 2.0) * 0.28
        h3 = math.sin(t * 2.0 * math.pi * f0 * 3.01) * 0.15
        h4 = math.sin(t * 2.0 * math.pi * f0 * 4.0) * 0.08
        air = (random.random() * 2.0 - 1.0) * 0.04
        
        # Sub-bass warmth
        sub = math.sin(t * 2.0 * math.pi * (f0 * 0.5)) * 0.22
        
        # Fluctuation / wind flutter
        flutter = 1.0 + 0.04 * math.sin(t * 7.5)
        
        val = (h1 + h2 + h3 + h4 + sub + air) * env * flutter * 0.7
        samples[i] = val
        
    write_wav(filename, samples, sample_rate)

def generate_wire_wind(filename):
    # Eerie whistling resonance of coastal wind through telephone & power lines
    sample_rate = 44100
    duration = 8.0
    total_samples = int(sample_rate * duration)
    samples = [0.0] * total_samples
    
    for i in range(total_samples):
        t = i / float(sample_rate)
        # Slow pitch modulation
        f1 = 440.0 + math.sin(t * 0.8) * 35.0 + math.sin(t * 1.9) * 15.0
        f2 = 660.0 + math.sin(t * 0.65 + 1.0) * 45.0
        f3 = 880.0 + math.sin(t * 0.45 + 2.0) * 30.0
        
        s1 = math.sin(t * 2.0 * math.pi * f1) * 0.35
        s2 = math.sin(t * 2.0 * math.pi * f2) * 0.22
        s3 = math.sin(t * 2.0 * math.pi * f3) * 0.12
        noise = (random.random() * 2.0 - 1.0) * 0.06
        
        # Smooth fade in and out for seamless looping
        loop_env = math.sin(t / duration * math.pi)
        samples[i] = (s1 + s2 + s3 + noise) * loop_env * 0.4
        
    write_wav(filename, samples, sample_rate)

def generate_engine_tick(filename):
    # Metallic thermal contraction tick of hot exhaust / engine manifold
    sample_rate = 44100
    duration = 0.08
    total_samples = int(sample_rate * duration)
    samples = [0.0] * total_samples
    
    for i in range(total_samples):
        t = i / float(sample_rate)
        env = math.exp(-t * 140.0)
        ping = math.sin(t * 2.0 * math.pi * 3150.0) * 0.6 + math.sin(t * 2.0 * math.pi * 5420.0) * 0.3
        grit = (random.random() * 2.0 - 1.0) * 0.25
        samples[i] = (ping + grit) * env * 0.5
        
    write_wav(filename, samples, sample_rate)

def generate_creepy_drone(filename):
    # Non-monotone creepy drone pad with evolving overtones
    sample_rate = 22050
    duration = 16.0
    total_samples = int(sample_rate * duration)
    samples = [0.0] * total_samples
    
    for i in range(total_samples):
        t = i / float(sample_rate)
        # Low evolving bass frequency
        f_base = 55.0 + math.sin(t * 0.2) * 2.5
        # Layered dissonant harmonics
        h1 = math.sin(t * 2.0 * math.pi * f_base) * 0.4
        h2 = math.sin(t * 2.0 * math.pi * (f_base * 2.01 + math.sin(t*0.5)*1.5)) * 0.2
        h3 = math.sin(t * 2.0 * math.pi * (f_base * 3.14 + math.sin(t*0.3)*3.0)) * 0.15
        h4 = math.sin(t * 2.0 * math.pi * (f_base * 4.47)) * 0.08
        
        # Amplitude modulation for eerie pulsing
        pulse = 0.7 + 0.3 * math.sin(t * 0.8) * math.cos(t * 0.15)
        
        # Smooth fade in and out for looping
        loop_env = math.sin(t / duration * math.pi)
        
        samples[i] = (h1 + h2 + h3 + h4) * pulse * loop_env * 0.6
        
    write_wav(filename, samples, sample_rate)

def generate_abyss_wind(filename):
    # Colossal, multi-layered megalophobic abyss wind with infrasonic sub-bass and cavernous void resonance
    sample_rate = 44100
    duration = 16.0
    total_samples = int(sample_rate * duration)
    samples = [0.0] * total_samples
    
    for i in range(total_samples):
        t = i / float(sample_rate)
        
        # Layer 1: Infrasonic deep void rumble (18Hz - 36Hz undulating sub-bass)
        sub1 = math.sin(t * 2.0 * math.pi * (22.0 + math.sin(t * 0.35) * 4.0)) * 0.45
        sub2 = math.sin(t * 2.0 * math.pi * (34.0 + math.cos(t * 0.22) * 6.0)) * 0.30
        sub_infra = math.sin(t * 2.0 * math.pi * 16.5) * 0.25
        
        # Layer 2: Cyclopean cavernous pressure wave (0.12Hz slow colossal breathing)
        breathing_cycle = 0.65 + 0.35 * math.sin(t * 2.0 * math.pi / 8.0) * math.cos(t * 2.0 * math.pi / 16.0)
        
        # Layer 3: Hollow abyss draft & howling vortex
        howl_base = 110.0 + math.sin(t * 0.4) * 35.0 + math.sin(t * 0.9 + 1.2) * 20.0
        howl1 = math.sin(t * 2.0 * math.pi * howl_base) * 0.22
        howl2 = math.sin(t * 2.0 * math.pi * (howl_base * 1.49 + math.sin(t * 0.6) * 12.0)) * 0.14
        howl3 = math.sin(t * 2.0 * math.pi * (howl_base * 2.04)) * 0.08
        
        # Layer 4: Distant turbulent void air noise
        noise = (random.random() * 2.0 - 1.0) * 0.18 * (0.6 + 0.4 * math.sin(t * 1.5))
        
        # Smooth seamless looping window
        loop_env = math.sin(t / duration * math.pi)
        
        # Composite layers
        total_val = (sub1 + sub2 + sub_infra + (howl1 + howl2 + howl3 + noise) * breathing_cycle) * loop_env * 0.95
        samples[i] = total_val
        
    write_wav(filename, samples, sample_rate)

def generate_earth_groan(filename):
    # Tectonic colossal earth groan: immense continental plate friction and deep abyssal chasm reverberation
    sample_rate = 44100
    duration = 8.0
    total_samples = int(sample_rate * duration)
    samples = [0.0] * total_samples
    
    for i in range(total_samples):
        t = i / float(sample_rate)
        
        # Infrasonic tectonic core (16Hz - 28Hz)
        f_core = 20.0 + math.sin(t * 1.8) * 4.5
        sub_core = math.sin(t * 2.0 * math.pi * f_core) * 0.55
        sub_infra = math.sin(t * 2.0 * math.pi * 14.0) * 0.40
        
        # Grinding rock friction harmonics (38Hz, 54Hz, 76Hz)
        f_grind1 = 38.0 + math.cos(t * 2.2) * 6.0
        f_grind2 = 62.0 + math.sin(t * 3.1) * 9.0
        grind = (math.sin(t * 2.0 * math.pi * f_grind1) * 0.35 + math.sin(t * 2.0 * math.pi * f_grind2) * 0.20)
        
        # Earth crust texture & friction rattle
        friction_mod = max(0.0, math.sin(t * 6.5) * math.cos(t * 2.3))
        texture = (random.random() * 2.0 - 1.0) * 0.22 * friction_mod
        
        # Colossal swell and deep reverberant decay envelope
        env = (math.sin(t / duration * math.pi) ** 1.6)
        
        val = (sub_core + sub_infra + grind + texture) * env * 0.95
        samples[i] = val
        
    write_wav(filename, samples, sample_rate)

if __name__ == '__main__':
    os.makedirs('assets/audio', exist_ok=True)
    generate_hazard_relay('assets/audio/hazard_relay.wav')
    generate_foghorn('assets/audio/foghorn_echo.wav')
    generate_wire_wind('assets/audio/wire_wind.wav')
    generate_engine_tick('assets/audio/engine_tick.wav')
    generate_creepy_drone('assets/audio/creepy_drone.wav')
    generate_abyss_wind('assets/audio/abyss_wind.wav')
    generate_earth_groan('assets/audio/earth_groan.wav')
    print("All audio generated successfully!")
