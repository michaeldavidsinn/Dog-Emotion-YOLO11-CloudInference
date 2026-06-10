from ultralytics import YOLO
import torch

# Pakai power Chip M4 Pro
device = 'mps' if torch.backends.mps.is_available() else 'cpu'

# 1. Load model dasar YOLO11
model = YOLO('yolo11n.pt')

# 2. Train singkat pake 250 gambar lo
# Ganti 'path/to/data.yaml' sesuai lokasi hasil ekstrak ZIP tadi
model.train(
    data='/Users/michaeldavidsin/Desktop/TA_Michael/dog-emotion-v2/data.yaml',
    epochs=50, 
    imgsz=640, 
    device=device,
    name='guru_v1'
)