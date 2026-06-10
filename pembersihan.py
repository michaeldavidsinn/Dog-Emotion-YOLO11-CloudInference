import cv2
import os
import shutil
import numpy as np

# 1. Konfigurasi
base_dir = '/Users/michaeldavidsin/Desktop/TA_Michael/Michael DS_TA_4.1.2_Annotation'
img_dir = os.path.join(base_dir, 'images')
lbl_dir = os.path.join(base_dir, 'labels')

junk_dir = '/Users/michaeldavidsin/Desktop/TA_Michael/Junk_Color_Issue'
os.makedirs(os.path.join(junk_dir, 'images'), exist_ok=True)
os.makedirs(os.path.join(junk_dir, 'labels'), exist_ok=True)

# Threshold Saturation (0-255)
# Di bawah 20 biasanya sudah terlihat sangat abu-abu/pucat
sat_threshold = 25 

print(f"🎨 Menganalisis konsistensi warna di: {img_dir}")

count_color = 0
image_files = [f for f in os.listdir(img_dir) if f.lower().endswith(('.jpg', '.jpeg'))]

for img_name in image_files:
    img_path = os.path.join(img_dir, img_name)
    lbl_name = img_name.rsplit('.', 1)[0] + '.txt'
    lbl_path = os.path.join(lbl_dir, lbl_name)

    # Baca gambar dan ubah ke HSV
    image = cv2.imread(img_path)
    if image is None: continue
    
    hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    # Ambil channel S (Saturation)
    s_channel = hsv[:, :, 1]
    avg_saturation = np.mean(s_channel)

    if avg_saturation < sat_threshold:
        src_img = img_path
        src_lbl = lbl_path
        dst_img = os.path.join(junk_dir, 'images', img_name)
        dst_lbl = os.path.join(junk_dir, 'labels', lbl_name)

        try:
            shutil.move(src_img, dst_img)
            if os.path.exists(src_lbl):
                shutil.move(src_lbl, dst_lbl)
            print(f"🗑️ [COLOR] {img_name} | Avg Saturation: {avg_saturation:.2f}")
            count_color += 1
        except Exception as e:
            pass

print(f"\n✅ FILTER WARNA SELESAI!")
print(f"📊 Berhasil membuang {count_color} foto yang warnanya tidak normal/pucat.")