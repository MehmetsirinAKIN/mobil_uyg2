from gtts import gTTS

# Her abdest adımı için seslendirme metinleri
texts = {
    "niyet": "Abdest almaya niyet edilir.",
    "eller": "Eller bileklere kadar üç kere yıkanır.",
    "agiz": "Ağız ve burun üçer kez, yüz tamamen yıkanır.",
    "kol": "Kollar dirseklerle birlikte üç defa yıkanır.",
    "yuz": "Yüz tamamen üç defa yıkanır.",
    "bas": "Başın dörtte biri mesh edilir.",
    "kulak": "Kulakların içi işaret parmaklarıyla, arkası başparmakla mesh edilir.",
    "ayak": "Ayaklar topuklarla birlikte üç kez yıkanır.",
}

# Ses dosyalarını oluştur ve kaydet
for filename, text in texts.items():
    try:
        tts = gTTS(text=text, lang='tr')
        file_path = f"{filename}.mp3"
        tts.save(file_path)
        print(f"Oluşturuldu: {file_path}")
    except Exception as e:
        print(f"Hata ({filename}): {e}")

print("✅ Tüm ses dosyaları başarıyla işlendi.")
