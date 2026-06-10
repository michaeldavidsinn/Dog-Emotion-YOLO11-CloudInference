import os
import shutil
import random
import yaml
import torch
from ultralytics import YOLO

# 1. KONFIGURASI PATH (Arahkan ke hasil export Label Studio kamu)
dir_export = '/Users/michaeldavidsin/Desktop/Michael DS_TA_4.1.2_Annotation'
dir_final = os.path.abspath('TA_Dog_Dataset_Final')
path_yaml = os.path.abspath('data.yaml')

# 2. SETUP FOLDER (70:20:10)
if not os.path.exists(dir_final):
    print("📦 Menyiapkan folder dataset untuk Training...")
    for s in ['train', 'valid', 'test']:
        os.makedirs(os.path.join(dir_final, s, 'images'), exist_ok=True)
        os.makedirs(os.path.join(dir_final, s, 'labels'), exist_ok=True)

    # Ambil list semua gambar
    img_path = os.path.join(dir_export, 'images')
    all_imgs = [f for f in os.listdir(img_path) if f.lower().endswith(('.jpg', '.jpeg'))]
    
    random.seed(42)
    random.shuffle(all_imgs)
    
    # Hitung Split 70:20:10
    n = len(all_imgs)
    train_data = all_imgs[:int(n*0.7)]
    valid_data = all_imgs[int(n*0.7):int(n*0.9)]
    test_data = all_imgs[int(n*0.9):]

    def move_files(files, split_name):
        for f in files:
            # Copy Image
            shutil.copy(os.path.join(img_path, f), os.path.join(dir_final, split_name, 'images', f))
            # Copy Label (.txt)
            label_f = f.replace('.jpg', '.txt').replace('.jpeg', '.txt')
            src_label = os.path.join(dir_export, 'labels', label_f)
            if os.path.exists(src_label):
                shutil.copy(src_label, os.path.join(dir_final, split_name, 'labels', label_f))

    print("🚀 Memindahkan file...")
    move_files(train_data, 'train')
    move_files(valid_data, 'valid')
    move_files(test_data, 'test')

# 3. BUAT data.yaml (Hanya 3 Kelas Sesuai Skripsi)
config = {
    'path': dir_final,
    'train': 'train/images',
    'val': 'valid/images',
    'test': 'test/images',
    'names': {0: 'happy', 1: 'alert', 2: 'angry'}
}
with open(path_yaml, 'w') as f:
    yaml.dump(config, f, default_flow_style=False)

# 4. TRAINING FINAL PADA CHIP M5
device = 'mps' if torch.backends.mps.is_available() else 'cpu'
print(f"\n🔥 START TRAINING ON {device.upper()}...")

model = YOLO('yolo11n.pt') 
model.train(
    data=path_yaml,
    epochs=100,
    imgsz=640,
    batch=16, 
    device=device, # PENTING: Gunakan MPS untuk GPU Apple
    name='DogEmotion_YOLO11_Final',
    plots=True,
    patience=20 # Berhenti kalau 20 epoch gak ada kemajuan (hemat umur M5 kamu)
)