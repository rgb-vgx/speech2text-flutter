# Flutter Realtime Vietnamese Speech Recognition (Whisper)

Hệ thống nhận diện giọng nói tiếng Việt realtime sử dụng:

* Flutter (Mobile App)
* WebSocket
* FastAPI server
* faster-whisper

Kiến trúc:

```
Flutter App
     │
     │ stream audio (PCM chunks)
     ▼
WebSocket API (FastAPI)
     │
     ▼
faster-whisper
     │
     ▼
Vietnamese text
     │
     ▼
Flutter UI
```

---

# 1. Cấu trúc thư mục tổng thể

```
speech_realtime_project/
│
├── server/                 # Python Whisper server
├── speech_2_text_real_time/            # Flutter mobile app
├── docker/                 # docker deploy
├── scripts/                # script chạy nhanh
└── README.md
```

---

# 2. Server (Whisper + FastAPI)

```
server/
│
├── app/
│   │
│   ├── main.py
│   ├── config.py
│   │
│   ├── api/
│   │   └── websocket.py
│   │
│   ├── services/
│   │   ├── whisper_service.py
│   │   └── audio_buffer.py
│   │
│   ├── utils/
│   │   └── audio_utils.py
│   │
│   └── models/
│       └── response.py
│
├── requirements.txt
└── run.py
```

---

## run.py

```python
import uvicorn

if __name__ == "__main__":
    uvicorn.run(
        "app.main:app",
        host="0.0.0.0",
        port=8000,
        reload=True
    )
```

---

## app/main.py

```python
from fastapi import FastAPI
from app.api.websocket import router as ws_router

app = FastAPI()

app.include_router(ws_router)
```

---

## app/api/websocket.py

```python
from fastapi import APIRouter, WebSocket
from app.services.whisper_service import transcribe_audio
import numpy as np

router = APIRouter()

@router.websocket("/asr")
async def websocket_endpoint(ws: WebSocket):

    await ws.accept()

    buffer = b""

    while True:

        data = await ws.receive_bytes()

        buffer += data

        if len(buffer) > 32000 * 2:

            audio = np.frombuffer(
                buffer,
                np.int16
            ).astype("float32") / 32768.0

            text = transcribe_audio(audio)

            await ws.send_text(text)

            buffer = b""
```

---

## app/services/whisper_service.py

```python
from faster_whisper import WhisperModel

model = WhisperModel(
    "small",
    compute_type="int8"
)

def transcribe_audio(audio):

    segments, _ = model.transcribe(
        audio,
        language="vi"
    )

    text = ""

    for seg in segments:
        text += seg.text

    return text
```

---

## requirements.txt

```
fastapi
uvicorn
numpy
faster-whisper
```

---

# 3. Flutter App

```
flutter_app/
│
├── lib/
│   │
│   ├── main.dart
│   │
│   ├── core/
│   │   ├── constants.dart
│   │   └── websocket_client.dart
│   │
│   ├── services/
│   │   └── speech_service.dart
│   │
│   ├── models/
│   │   └── speech_result.dart
│   │
│   ├── screens/
│   │   └── speech_screen.dart
│   │
│   └── widgets/
│       └── transcript_view.dart
│
├── pubspec.yaml
└── android/
```

---

## constants.dart

```dart
const serverUrl = "ws://YOUR_SERVER_IP:8000/asr";
```

---

## speech_service.dart

```dart
import 'dart:typed_data';
import 'package:flutter_sound/flutter_sound.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../core/constants.dart';

class SpeechService {

  final recorder = FlutterSoundRecorder();
  late WebSocketChannel channel;

  Future init() async {

    await recorder.openRecorder();

    channel = WebSocketChannel.connect(
      Uri.parse(serverUrl),
    );

    channel.stream.listen((msg) {

      print("TEXT: $msg");

    });
  }

  Future start() async {

    await recorder.startRecorder(
      codec: Codec.pcm16,
      sampleRate: 16000,
      numChannels: 1,

      toStream: (buffer) {

        Uint8List data = Uint8List.fromList(buffer);

        channel.sink.add(data);

      },
    );
  }

  Future stop() async {

    await recorder.stopRecorder();

  }
}
```

---

# 4. Docker Deploy

```
docker/
│
├── Dockerfile
└── docker-compose.yml
```

---

## Dockerfile

```dockerfile
FROM python:3.10

WORKDIR /app

COPY server /app

RUN pip install -r requirements.txt

CMD ["python", "run.py"]
```

---

# 5. Scripts

```
scripts/
│
├── start_server.sh
└── start_flutter.sh
```

---

## start_server.sh

```bash
cd server
python run.py
```

---

# 6. Flow hoạt động

```
Flutter microphone
        ↓
PCM audio chunks
        ↓
WebSocket
        ↓
FastAPI Server
        ↓
faster-whisper
        ↓
Vietnamese text
        ↓
Flutter UI
```

---

# 7. Tối ưu cho production

Để chạy nhiều user realtime:

```
server/
 ├── streaming/
 ├── vad/            # voice activity detection
 ├── queue/
 ├── gpu_worker/
 └── redis/
```

Các tối ưu nên có:

* Voice Activity Detection (VAD)
* Streaming Whisper
* GPU inference
* Redis queue

Latency có thể đạt:

```
300ms - 700ms
```

---

# 8. Model gợi ý

| Model  | Tốc độ     | Độ chính xác |
| ------ | ---------- | ------------ |
| tiny   | rất nhanh  | thấp         |
| base   | nhanh      | khá          |
| small  | trung bình | tốt          |
| medium | chậm       | rất tốt      |

Realtime nên dùng:

```
small
```

---

# 9. Cài đặt server

```
cd server

pip install -r requirements.txt

python run.py
```

Server chạy tại:

```
ws://localhost:8020/asr
```

---

# 10. Cài đặt Flutter

```
cd flutter_app

flutter pub get

flutter run
```

---

# 11. Kết quả

Ứng dụng Flutter sẽ:

* ghi âm microphone
* gửi audio realtime
* server chạy Whisper
* trả text tiếng Việt về UI

Ví dụ output:

```
Xin chào bạn
Hôm nay thời tiết rất đẹp
Tôi đang thử nhận dạng giọng nói
```

---
