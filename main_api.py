import time
from fastapi import FastAPI, File, UploadFile, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from ultralytics import YOLO
import io
from PIL import Image
import torch
import uvicorn

app = FastAPI(title="Dog Emotion Detection API")

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

device = 'mps' if torch.backends.mps.is_available() else 'cpu'

model_path = '/Users/michaeldavidsin/Desktop/TA_Michael/runs/detect/Michael DS_TA_4.1.3_Dog Emotion Result Final Plan B/weights/best.pt'
model = YOLO(model_path).to(device)

@app.post("/predict")
async def predict(file: UploadFile = File(...)):
    start_server = time.time() 
    
    try:
        request_image = await file.read()
        
        img = Image.open(io.BytesIO(request_image)).convert("RGB")
        
        start_inference = time.time()
        results = model.predict(source=img, conf=0.435, imgsz=640, device=device)
        inference_ms = (time.time() - start_inference) * 1000

        total_server_ms = (time.time() - start_server) * 1000

        print("-" * 35)
        print(f"PENGUJIAN PERFORMA SERVER M5")
        print(f"Inference YOLO : {inference_ms:.2f} ms")
        print(f"Total Server   : {total_server_ms:.2f} ms")
        print("-" * 35)

        detections = []
        for r in results:
            for box in r.boxes:
                coords = box.xyxyn[0].tolist()
                detections.append({
                    "emotion": model.names[int(box.cls)],
                    "confidence": round(float(box.conf), 3),
                    "bbox": [round(c, 4) for c in coords] 
                })
        
        return {
            "status": "success",
            "results": detections,
            "latency": {
                "server_total": round(total_server_ms, 2),
                "inference": round(inference_ms, 2)
            }
        }

    except Exception as e:
        print(f"ERROR: {e}")
        raise HTTPException(status_code=500, detail=str(e))

if __name__ == "__main__":
    uvicorn.run(app, host="0.0.0.0", port=8000)