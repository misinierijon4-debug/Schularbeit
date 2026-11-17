import ssl, asyncio, os, sys
import edge_tts, edge_tts.communicate as c
from drehbuch import SCENES
c._SSL_CTX = ssl.create_default_context(cafile="/root/.ccr/ca-bundle.crt")
VOICES = {"n": "de-DE-FlorianMultilingualNeural", "t": "de-DE-SeraphinaMultilingualNeural"}
OUT = sys.argv[1]; os.makedirs(OUT, exist_ok=True)
sem = asyncio.Semaphore(4)
async def one(i, j, st):
    f = f"{OUT}/s{i:02d}_{j:02d}.mp3"
    if os.path.exists(f) and os.path.getsize(f) > 1000: return
    async with sem:
        for attempt in range(4):
            try:
                await edge_tts.Communicate(st["say"], VOICES[st.get("voice", "n")], rate="-4%").save(f); return
            except Exception as e:
                print("retry", f, e); await asyncio.sleep(2 + attempt * 3)
async def main():
    await asyncio.gather(*[one(i, j, st) for i, s in enumerate(SCENES) for j, st in enumerate(s["steps"])])
asyncio.run(main())
