#!/usr/bin/env python3
"""
tools/fetch_audio_assets.py
Downloads studio-quality, CC0 1.0 Universal licensed sound effects
from wyzowl/sfx-kit (GitHub), converts 24-bit to 16-bit 48kHz mono PCM WAV,
and saves them directly into app/assets/audio/.
"""

import io
import os
import struct
import urllib.request
import wave

AUDIO_MAP = {
    'shot_fire.wav': 'digital/digital-blip-clear.wav',
    'tile_divide.wav': 'impacts/impact-deep-hard.wav',
    'crystal_pop_2.wav': 'tones/tone-step-1.wav',
    'crystal_pop_3.wav': 'tones/tone-step-2.wav',
    'crystal_pop_5.wav': 'tones/tone-step-3.wav',
    'crystal_pop_7.wav': 'tones/tone-step-4.wav',
    'crystal_pop_11.wav': 'tones/tone-step-5.wav',
    'chord_wave.wav': 'notifications/notification-success-chime.wav',
    'soft_thunk.wav': 'notifications/notification-failure-thud.wav',
    'victory.wav': 'notifications/notification-success-fanfare.wav',
    'game_over.wav': 'notifications/notification-failure-minor.wav',
    'ui_click.wav': 'interface/click-button-firm.wav',
    'fever_overdrive.wav': 'digital/digital-power-up.wav',
    'pity_assist.wav': 'notifications/notification-alert-clear.wav',
    'star_reward.wav': 'notifications/notification-success-sparkle.wav',
}

BASE_URL = 'https://raw.githubusercontent.com/wyzowl/sfx-kit/main/sounds/'

def convert_24_to_16_bit_wav(raw_bytes: bytes) -> bytes:
    r = wave.open(io.BytesIO(raw_bytes), 'rb')
    n_channels = r.getnchannels()
    sampwidth = r.getsampwidth()
    framerate = r.getframerate()
    n_frames = r.getnframes()
    frames = r.readframes(n_frames)
    r.close()

    out_samples = []
    step = sampwidth * n_channels
    for i in range(0, len(frames), step):
        # Read first channel
        channel_bytes = frames[i:i + sampwidth]
        if sampwidth == 3:
            s_val = int.from_bytes(channel_bytes, byteorder='little', signed=True)
            s_16 = max(-32768, min(32767, s_val >> 8))
        elif sampwidth == 2:
            s_16 = int.from_bytes(channel_bytes, byteorder='little', signed=True)
        elif sampwidth == 1:
            s_16 = (channel_bytes[0] - 128) << 8
        else:
            s_16 = 0
        out_samples.append(struct.pack('<h', s_16))

    out_io = io.BytesIO()
    w = wave.open(out_io, 'wb')
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(framerate)
    w.writeframes(b''.join(out_samples))
    w.close()
    return out_io.getvalue()

def main():
    target_dir = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), 'app', 'assets', 'audio')
    os.makedirs(target_dir, exist_ok=True)
    print(f"Target audio directory: {target_dir}")

    total_size = 0
    for target_name, src_path in AUDIO_MAP.items():
        url = BASE_URL + src_path
        print(f"Fetching {src_path} -> {target_name}...")
        req = urllib.request.Request(url, headers={'User-Agent': 'Primal-Asset-Fetcher/1.0'})
        with urllib.request.urlopen(req) as resp:
            raw_data = resp.read()

        converted_wav = convert_24_to_16_bit_wav(raw_data)
        out_file = os.path.join(target_dir, target_name)
        with open(out_file, 'wb') as f:
            f.write(converted_wav)
        size_kb = len(converted_wav) / 1024
        total_size += len(converted_wav)
        print(f"  ✓ Saved {target_name} ({size_kb:.1f} KB)")

    print(f"\nAll {len(AUDIO_MAP)} audio assets downloaded and processed successfully!")
    print(f"Total bundle size: {total_size / 1024:.1f} KB (~{total_size / (1024*1024):.2f} MB)")

if __name__ == '__main__':
    main()
