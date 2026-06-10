import os
import random
import shutil

# Path folder kamu
base_path = '/Users/michaeldavidsin/Desktop/TA_Michael/dog-emotion-v2'
train_img = os.path.join(base_path, 'train/images')
train_lab = os.path.join(base_path, 'train/labels')
valid_img = os.path.join(base_path, 'valid/images')
valid_lab = os.path.join(base_path, 'valid/labels')

# Buat folder valid
os.makedirs(valid_img, exist_ok=True)
os.makedirs(valid_lab, exist_ok=True)

# Ambil list semua gambar
images = [f for f in os.listdir(train_img) if f.endswith(('.jpg', '.png', '.jpeg'))]

# Ambil 50 gambar secara acak buat pindah ke valid
random.seed(42)
valid_samples = random.sample(images, 50)

print(f"🚚 Memindahkan 50 gambar dari train ke valid...")

for img_name in valid_samples:
    # Pindah Gambarnya
    shutil.move(os.path.join(train_img, img_name), os.path.join(valid_img, img_name))
    
    # Pindah Labelnya (.txt)
    label_name = os.path.splitext(img_name)[0] + '.txt'
    if os.path.exists(os.path.join(train_lab, label_name)):
        shutil.move(os.path.join(train_lab, label_name), os.path.join(valid_lab, label_name))

print("✅ Selesai! Sekarang folder 'valid' sudah ada isinya.")