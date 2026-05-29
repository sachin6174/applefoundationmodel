# Apple Foundation Model Chat App

A beautiful macOS chat application that integrates with Foundation Models for intelligent conversations with persistent storage using Core Data.

## 🚀 Features

- **Clean Chat Interface**: Split-view layout with chat list and message window
- **Message Persistence**: All chats and messages are saved in Core Data
- **Foundation Model Integration**: Supports multiple AI model providers
- **Conversation History**: Maintains context for multi-turn conversations
- **Cross-Platform Ready**: Built with SwiftUI for macOS and iOS

## 📋 Architecture

### Core Components

1. **ChatView**: Main chat interface with message display and input
2. **ChatListView**: Sidebar showing all conversations
3. **ChatViewModel**: Manages chat state and Core Data operations
4. **FoundationModelService**: Handles all AI model API interactions
5. **Core Data**: Persistent storage for chats and messages

### Data Model

```
Chat (Entity)
├── id: UUID
├── title: String
├── createdAt: Date
├── updatedAt: Date
└── messages: [Message]

Message (Entity)
├── id: UUID
├── content: String
├── role: String (user/assistant)
├── timestamp: Date
└── chat: Chat (relationship)
```

## 🔧 Configuration

### Quick Start (Local Mode - No Setup Required!)

Run the app as-is. It will use built-in fallback responses.

```bash
./run_macos.sh
```

### Setup with Foundation Models

Use the interactive setup script:

```bash
chmod +x setup_models.sh
./setup_models.sh
```

### Manual Configuration

#### Option 1: OpenAI API

1. Get API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. In Xcode: Product → Scheme → Edit Scheme → Run → Arguments
3. Add Environment Variables:
   ```
   FOUNDATION_MODEL_API_KEY=sk-your-api-key-here
   FOUNDATION_MODEL_URL=https://api.openai.com
   FOUNDATION_MODEL_NAME=gpt-4
   ```

#### Option 2: Azure OpenAI

1. Get endpoint and key from Azure portal
2. Add Environment Variables:
   ```
   FOUNDATION_MODEL_API_KEY=your-azure-key
   FOUNDATION_MODEL_URL=https://your-instance.openai.azure.com
   FOUNDATION_MODEL_NAME=your-deployment-name
   ```

#### Option 3: Custom Backend

1. Update `FoundationModelService.swift` with your API format
2. Modify the `callFoundationModelAPI()` method
3. Configure environment variables as needed

## 🏃 Running the App

### Build & Run

```bash
# Quick run (fastest)
./quick_run.sh

# Full setup with Xcode open
./run_app.sh

# macOS specific build
./run_macos.sh

# Clean rebuild
./clean_build.sh
```

### Building from Xcode

1. Open in Xcode:
   ```bash
   ./open_xcode.sh
   ```

2. Set environment variables:
   - Product → Scheme → Edit Scheme
   - Run tab → Arguments → Environment Variables

3. Build and Run (⌘R)

## 📁 Project Structure

```
applefoundationmodel/
├── ChatView.swift              # Main chat UI
├── ChatListView.swift          # Chat list sidebar
├── ChatViewModel.swift         # Business logic & state
├── ContentView.swift           # Root view
├── FoundationModelService.swift # AI model integration
├── FoundationModelConfig.swift  # Configuration helpers
├── Persistence.swift           # Core Data setup
└── applefoundationmodelApp.swift # App entry point
```

## 🛠️ API Integration

### Adding a New Model Provider

1. Open `FoundationModelService.swift`
2. Update the `callFoundationModelAPI()` method:

```swift
private func callFoundationModelAPI(messages: [[String: String]]) async throws -> String {
    // Your API-specific implementation
    // - Modify URL construction
    // - Update request headers
    // - Parse response format
    // - Handle errors
}
```

3. Add configuration to `FoundationModelConfig.swift`

### Example: Adding Claude Support

```swift
// Modify the request in callFoundationModelAPI():
let payload: [String: Any] = [
    "model": "claude-3-sonnet",
    "max_tokens": 1000,
    "messages": messages
]
```

## 💾 Core Data

### Models

- **Chat**: Conversation container
  - Stores title, timestamps, and message relationships
  - Cascade delete of messages when chat is deleted

- **Message**: Individual messages
  - Stores content, role (user/assistant), and timestamp
  - Links back to parent chat

### Persistence

- Automatic saving after each message
- Fetch requests with sorting
- Supports deletion and updates

## 🔐 Security Best Practices

1. **Never commit API keys** to version control
2. **Use environment variables** for sensitive data
3. **Validate** all API responses
4. **Handle errors** gracefully
5. **Implement rate limiting** for API calls
6. **Sanitize** user input before sending to APIs

## 📊 Testing

### Local Testing (No API Required)

The app works without any API configuration! It includes fallback responses for testing the UI and Core Data persistence.

### API Testing

Once configured with an API key, test by:

1. Create a new chat
2. Send a message
3. Verify response appears
4. Close and reopen app
5. Verify message history persists

## 🐛 Troubleshooting

### "Foundation Model service is not configured"
- Leave it blank to use local responses, OR
- Set the environment variables and restart the app

### API errors
- Verify API key is valid
- Check endpoint URL is correct
- Ensure internet connection
- Check API rate limits

### Messages not saving
- Check Core Data stack in Persistence.swift
- Verify managed object context is injected
- Check for Core Data migration issues

### Build failures
- Clean build: `./clean_build.sh`
- Delete derived data: `rm -rf ~/Library/Developer/Xcode/DerivedData`
- Rebuild: `xcodebuild -project applefoundationmodel.xcodeproj -scheme applefoundationmodel clean build`

## 📝 License

This project is available for personal and commercial use.

## 🎯 Future Enhancements

- [ ] Voice input/output
- [ ] Image support
- [ ] Custom model fine-tuning
- [ ] Export chat history
- [ ] Dark mode enhancements
- [ ] Multi-window support
- [ ] Cloud sync with iCloud
- [ ] iOS app target

## 📧 Support

For issues or questions, check the FoundationModelConfig.swift file for detailed setup instructions.

---

**Created**: May 30, 2026  
**Status**: Ready for Production ✅
