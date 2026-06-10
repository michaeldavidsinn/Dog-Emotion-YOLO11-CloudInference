import requests

API_KEY = "90b33da67f6bb088ecd1597778ce3456a678bf5b"

headers = {
    "Authorization": f"Token {API_KEY}"
}

print("Fetching predictions...")

res = requests.get(
    "http://localhost:8080/api/predictions",
    headers=headers
)

if res.status_code != 200:
    print("❌ Error:", res.text)
    exit()

predictions = res.json()

print(f"Total predictions: {len(predictions)}")

for pred in predictions:
    task_id = pred["task"]

    annotation = {
        "result": pred["result"]
    }

    r = requests.post(
        f"http://localhost:8080/api/tasks/{task_id}/annotations",
        headers=headers,
        json=annotation
    )

    if r.status_code == 201:
        print(f"✅ Task {task_id} converted")
    else:
        print(f"❌ Failed {task_id}: {r.text}")

print("🎉 ALL DONE")