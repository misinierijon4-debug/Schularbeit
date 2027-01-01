import json, sys, requests, os
os.environ.setdefault("REQUESTS_CA_BUNDLE", "/root/.ccr/ca-bundle.crt")
D = sys.argv[1]
TXT = "Am 14. Mai 1948 ruft David Ben-Gurion in Tel Aviv den Staat Israel aus. Schon am nächsten Tag greifen fünf arabische Armeen an. Für Israel ist es der Unabhängigkeitskrieg, für die Palästinenser die Nakba, die Katastrophe."
INS = "Sprich Deutsch wie ein ruhiger, freundlicher Dokumentarfilm-Erzähler, der Schülern Geschichte erklärt. Natürliche Betonung, nicht zu schnell."
tests = {
 "1_elevenlabs_goetz": {"provider": "elevenlabs", "model": "eleven_multilingual_v2", "voice": "ieOJeyXoXR1MBO5OFAti"},
 "2_elevenlabs_emilia": {"provider": "elevenlabs", "model": "eleven_multilingual_v2", "voice": "N8RXoLEWQWUCCrT8uDK7"},
 "3_openai_onyx": {"provider": "openai", "model": "gpt-4o-mini-tts", "voice": "onyx", "instructions": INS},
 "4_gemini_charon": {"provider": "gemini", "model": "gemini-3.8-flash-tts", "voice": "Charon", "instructions": INS},
 "5_polly_daniel": {"provider": "aws-polly", "engine": "generative", "voice": "Daniel", "language": "de-DE"},
}
for name, opt in tests.items():
    r = requests.post("https://api.puter.com/drivers/call", timeout=120,
        headers={"Authorization": "Bearer proxy-injected", "Content-Type": "application/json"},
        json={"interface": "puter-tts", "driver": "ai-tts", "method": "synthesize", "args": {"text": TXT, **opt}})
    ct = r.headers.get("content-type", "")
    if r.ok and ("audio" in ct or "octet" in ct):
        open(f"{D}/{name}.mp3", "wb").write(r.content); print(name, "OK", len(r.content), ct)
    else:
        print(name, "FEHLER", r.status_code, ct, r.text[:300])
