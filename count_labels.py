import os
from collections import Counter

# 1. Tentukan path ke folder labels hasil export kamu
label_folder = '/Users/michaeldavidsin/Desktop/Michael DS_TA_4.1.2_Annotation/labels'

# 2. Mapping ID ke nama emosi
class_map = {
    '0': 'Happy',
    '1': 'Alert',
    '2': 'Angry'
}

counts = Counter()

# 3. Baca semua file .txt
if not os.path.exists(label_folder):
    print("Folder tidak ditemukan! Pastikan path sudah benar.")
else:
    label_files = [f for f in os.listdir(label_folder) if f.endswith('.txt')]
    
    for file in label_files:
        with open(os.path.join(label_folder, file), 'r') as f:
            lines = f.readlines()
            for line in lines:
                parts = line.split()
                if len(parts) > 0:
                    class_id = parts[0]
                    counts[class_id] += 1




print("\n--- HASIL DISTRIBUSI DATA FINAL ---")
total_data = 0
for class_id, count in counts.items():
    class_name = class_map.get(class_id, f"Unknown({class_id})")
    print(f"{class_name}: {count}")
    total_data += count

print(f"-----------------------------------")
print(f"Total Annotated Data: {total_data}")