# Apple Foundation Model Offline Playground 🚀

A robust, premium macOS application that operates as a secure, offline-first sandbox playground for official **Apple Foundation Models (AFM)**. All intelligence and inference run completely offline on Apple Silicon accelerators (Neural Engine and GPU) with zero data leakage.

---

## 🎨 Premium Visual Elements & Interface

The application incorporates macOS native glassmorphism, hardware-accelerated mesh gradients, fluid animations, and high-fidelity interaction design to deliver a premium user experience:

```
+-------------------------------------------------------------+
| [Side Panel]   |  AFM (On-Device 3B)                     v  |
|                | +----------------------------------------+ |
| +------------+ | |   Apple Foundation Model (On-Device 3B)| |
| | New Chat   | | |   Your offline local companion...      | |
| +------------+ | +----------------------------------------+ |
|                |                                            |
| * Chat 1       |   [Staged Attachment Preview: Chip 1 x ]   |
| * Chat 2       | +----------------------------------------+ |
|                | | [clip] [mic] Type prompt here...   [>] | |
|                | +----------------------------------------+ |
+-------------------------------------------------------------+
```

---

## ✨ Features

### 1. 🤖 Off-Line AFM On-Device Variants
* **AFM On-Device 3B**: Privacy-first, ultra-fast local inference running on the Apple Silicon Neural Engine.
* **AFM Private Cloud Compute**: Secure, larger-scale reasoning simulation for complex tasks.
* **Apple Writing Tools Model**: Specialized local model optimized for rewrites, summaries, and tone-shifts.

### 2. 🌌 Image Playground
* Mapped directly inside chat bubbles when users request drawing or illustration.
* **Geometric Path Drawing**: Beautiful 3D vector-shaded geometric visual shapes (Cone, Sphere, Pyramid, Cylinder, Cube) rendered in real-time.
* **Micro-Animations**: Features bouncy hover interactions and dynamic 3D rotational triggers.

### 3. 🎙️ Voice Messaging & Interactive Waveform Player
* **Amplitude Waveform Visualizer**: Active audio recording area displays live microphone simulation scales in real-time.
* **Pulsing Playback Slider**: Custom iOS-style audio player bubble. Playing the voice memo animates HSL waveform bars sequentially based on playback progress.
* **Speech Transcription**: Auto-generates simulated transcription text in the prompt field.

### 4. 📎 File & Image Attachments
* **NSOpenPanel Integration**: Seamless integration with the macOS system file picker.
* **Staged Preview Container**: Allows users to preview and manage staged attachments before sending.
* **Hidelity Bubble Cards**: Renders full-aspect image previews and document cards directly inside the bubble view.

### 5. 💬 Context Memory & Keyboard Recalls
* **Conversational Context Memory**: Scans message history to capture introductions (e.g., *"my name is Sachin"*) and replies accurately to name queries (*"who am i?"*).
* **Terminal-like Recall History**: Pressing `Up Arrow` and `Down Arrow` in the input field traverses previously sent prompts in the active chat.

---

## 🛠️ Getting Started

### Prerequisites
- macOS 14.0 or later
- Xcode 15.0 or later
- Apple Silicon Mac (M1, M2, M3, M4 series)

### Build & Run
Run the native build script to clean local DerivedData, compile, sign, and launch the application bundle instantly on your desktop:

```bash
./run_macos.sh
```

---

## 🔒 100% Secure & Sandboxed
All features, databases (Core Data persistence), attachments, and audio visualization libraries run strictly on-device. Zero requests are sent to external networks, conforming to Apple's highest privacy standards.
