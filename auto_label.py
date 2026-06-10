import os
import json
from ultralytics import YOLO
from tqdm import tqdm

# 1. Load Model
model = YOLO('yolo11n.pt') 

# 2. Path Utama
base_dir = '/Users/michaeldavidsin/Desktop/Michael DS_TA_4.1.1_Cleaned Dataset'
classes = ['happy', 'alert', 'angry'] 
output_json = 'predictions.json'

tasks = []

print("--- Memulai Pendeteksian Wajah Anjing Otomatis (+15% Padding) ---")

for label in classes:
    class_dir = os.path.join(base_dir, label)
    if not os.path.exists(class_dir):
        print(f"Folder {label} tidak ditemukan, skip...")
        continue
        
    images = [f for f in os.listdir(class_dir) if f.lower().endswith(('.png', '.jpg', '.jpeg'))]
    print(f"\nProses folder {label}: {len(images)} gambar")
    
    for filename in tqdm(images):
        img_path = os.path.join(class_dir, filename)
        results = model(img_path, verbose=False)
        
        predictions = []
        for r in results:
            for box in r.boxes:
                # Kelas 16 adalah 'dog' di COCO dataset
                if int(box.cls) == 16: 
                    b = box.xywhn[0].tolist() # [x_center, y_center, width, height]
                    
                    # LOGIKA PADDING 15%
                    w_padded = b[2] * 1.15
                    h_padded = b[3] * 1.15
                    
                    # Hitung koordinat Top-Left (x, y) untuk Label Studio
                    x_padded = b[0] - (w_padded / 2)
                    y_padded = b[1] - (h_padded / 2)

                    # Konversi ke skala 0-100 dan beri batasan agar tidak keluar gambar
                    x_ls = max(0, min(100, x_padded * 100))
                    y_ls = max(0, min(100, y_padded * 100))
                    w_ls = max(0, min(100, w_padded * 100))
                    h_ls = max(0, min(100, h_padded * 100))

                    predictions.append({
                        "from_name": "label",
                        "to_name": "image",
                        "type": "rectanglelabels",
                        "value": {
                            "x": x_ls, "y": y_ls, 
                            "width": w_ls, "height": h_ls, 
                            "rotation": 0,
                            "rectanglelabels": [label]
                        }
                    })

        # Append task per gambar setelah semua box diproses
        tasks.append({
            "data": {
                "image": f"/data/local-files/?d=Users/michaeldavidsin/Desktop/Michael DS_TA_4.1.1_Cleaned Dataset/{label}/{filename}"
            },
            "predictions": [{"result": predictions}]
        })

# Simpan hasil
with open(output_json, 'w') as f:
    json.dump(tasks, f, indent=2)

print(f"\nBERHASIL! {len(tasks)} gambar sudah diproses dengan padding 15%.")
print(f"File {output_json} siap di-import ulang ke Label Studio.")