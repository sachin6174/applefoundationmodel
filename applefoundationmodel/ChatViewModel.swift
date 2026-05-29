//
//  ChatViewModel.swift
//  applefoundationmodel
//
//  Created by sachin kumar on 29/05/26.
//

import Foundation
import CoreData
import Combine
import os
import UniformTypeIdentifiers
import AppKit

struct AttachmentInfo: Codable, Identifiable, Hashable {
    var id = UUID()
    let name: String
    let path: String
    let type: String // "image" or "document"
    let iconName: String
}

@MainActor
class ChatViewModel: NSObject, ObservableObject {
    @Published var chats: [Chat] = []
    @Published var currentChat: Chat?
    @Published var messages: [Message] = []
    @Published var inputText: String = ""
    @Published var isLoading: Bool = false
    @Published var error: String?
    @Published var stagedAttachments: [AttachmentInfo] = []
    @Published var isRecordingAudio: Bool = false
    @Published var recordingDuration: Int = 0
    private var recordingTimer: Timer?
    @Published var selectedModel: LocalModel = .appleOnDevice {
        didSet {
            UserDefaults.standard.set(selectedModel.rawValue, forKey: "lastSelectedModel")
        }
    }
    
    private var viewContext: NSManagedObjectContext
    private var fetchedResultsController: NSFetchedResultsController<Chat>?
    
    private let logger = Logger(subsystem: "com.applefoundationmodel", category: "ChatViewModel")
    
    init(viewContext: NSManagedObjectContext) {
        self.viewContext = viewContext
        if let savedModel = UserDefaults.standard.string(forKey: "lastSelectedModel"),
           let model = LocalModel(rawValue: savedModel) {
            self.selectedModel = model
        }
        super.init()
        setupFetchedResultsController()
        fetchChats()
    }
    
    private func setupFetchedResultsController() {
        let fetchRequest: NSFetchRequest<Chat> = Chat.fetchRequest()
        fetchRequest.sortDescriptors = [NSSortDescriptor(keyPath: \Chat.updatedAt, ascending: false)]
        
        fetchedResultsController = NSFetchedResultsController(
            fetchRequest: fetchRequest,
            managedObjectContext: viewContext,
            sectionNameKeyPath: nil,
            cacheName: nil
        )
        
        do {
            try fetchedResultsController?.performFetch()
            chats = fetchedResultsController?.fetchedObjects ?? []
        } catch {
            logger.error("Failed to fetch chats: \(error)")
        }
    }
    
    func fetchChats() {
        let request = Chat.fetchRequest()
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Chat.updatedAt, ascending: false)]
        
        do {
            chats = try viewContext.fetch(request)
        } catch {
            self.error = "Failed to fetch chats: \(error.localizedDescription)"
            logger.error("Failed to fetch chats: \(error)")
        }
    }
    
    func createNewChat() {
        let newChat = Chat(context: viewContext)
        newChat.id = UUID()
        newChat.title = "New Chat"
        newChat.createdAt = Date()
        newChat.updatedAt = Date()
        
        saveContext()
        fetchChats()
        currentChat = newChat
        messages = []
    }
    
    func selectChat(_ chat: Chat) {
        currentChat = chat
        historyIndex = -1
        fetchMessagesForCurrentChat()
    }
    
    func fetchMessagesForCurrentChat() {
        guard let chat = currentChat else { return }
        
        let request = Message.fetchRequest()
        request.predicate = NSPredicate(format: "chat == %@", chat)
        request.sortDescriptors = [NSSortDescriptor(keyPath: \Message.timestamp, ascending: true)]
        
        do {
            messages = try viewContext.fetch(request)
        } catch {
            self.error = "Failed to fetch messages: \(error.localizedDescription)"
            logger.error("Failed to fetch messages: \(error)")
        }
    }
    
    func selectAttachment() {
        let panel = NSOpenPanel()
        panel.allowsMultipleSelection = true
        panel.canChooseDirectories = false
        panel.canChooseFiles = true
        panel.allowedContentTypes = [.image, .pdf, .text, .data]
        
        if panel.runModal() == .OK {
            for url in panel.urls {
                let name = url.lastPathComponent
                let path = url.path
                let ext = url.pathExtension.lowercased()
                
                let isImage = ["png", "jpg", "jpeg", "gif", "heic", "webp", "tiff"].contains(ext)
                let type = isImage ? "image" : "document"
                
                let iconName: String
                if isImage {
                    iconName = "photo"
                } else if ext == "pdf" {
                    iconName = "doc.richtext"
                } else if ["txt", "md", "swift", "py", "json", "css", "html"].contains(ext) {
                    iconName = "doc.text"
                } else {
                    iconName = "doc"
                }
                
                let attachment = AttachmentInfo(name: name, path: path, type: type, iconName: iconName)
                stagedAttachments.append(attachment)
            }
        }
    }
    func startRecording() {
        isRecordingAudio = true
        recordingDuration = 0
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            Task { @MainActor in
                self.recordingDuration += 1
            }
        }
    }
    
    func stopRecording() {
        recordingTimer?.invalidate()
        recordingTimer = nil
        isRecordingAudio = false
        
        let durationStr = String(format: "%d:%02d", recordingDuration / 60, recordingDuration % 60)
        let simulatedAttachment = AttachmentInfo(
            name: "Voice Memo (\(durationStr))",
            path: "simulated_audio_\(UUID().uuidString)",
            type: "audio",
            iconName: "waveform"
        )
        stagedAttachments.append(simulatedAttachment)
        
        if inputText.isEmpty {
            inputText = "Voice memo transcribed: Please analyze offline status."
        }
    }
    func sendMessage() {
        guard !inputText.trimmingCharacters(in: .whitespaces).isEmpty || !stagedAttachments.isEmpty else { return }
        guard let chat = currentChat else { return }
        
        isLoading = true
        error = nil
        
        var promptToSend = inputText
        var finalContent = inputText
        
        if !stagedAttachments.isEmpty {
            if let data = try? JSONEncoder().encode(stagedAttachments),
               let jsonString = String(data: data, encoding: .utf8) {
                finalContent = "[ATTACHMENTS:\(jsonString)]\(inputText)"
            }
            stagedAttachments = []
        }
        
        // Add user message
        let userMessage = Message(context: viewContext)
        userMessage.id = UUID()
        userMessage.content = finalContent
        userMessage.role = "user"
        userMessage.timestamp = Date()
        userMessage.chat = chat
        
        inputText = ""
        historyIndex = -1
        saveContext()
        fetchMessagesForCurrentChat()
        
        // Simulate API call to Foundation Model
        Task {
            do {
                // First retrieve complete response from local service
                let response = try await callFoundationModel(with: promptToSend)
                
                // Add assistant message shell
                let assistantMessage = Message(context: self.viewContext)
                assistantMessage.id = UUID()
                assistantMessage.content = ""
                assistantMessage.role = "assistant"
                assistantMessage.timestamp = Date()
                assistantMessage.chat = chat
                self.saveContext()
                self.fetchMessagesForCurrentChat()
                
                if response.hasPrefix("[IMAGE_PLAYGROUND]") {
                    // Render image playgrounds instantly to prevent broken JSON intermediate states and persistent loading indicators
                    assistantMessage.content = response
                } else {
                    // Stream normal text responses in UI by updating word-by-word
                    let words = response.components(separatedBy: " ")
                    var currentText = ""
                    
                    for (index, word) in words.enumerated() {
                        try await Task.sleep(nanoseconds: 20_000_000) // 20ms per word simulation
                        currentText += (index == 0 ? "" : " ") + word
                        
                        // Mutate managed object property in memory (triggers automatic subview redraw)
                        assistantMessage.content = currentText
                    }
                }
                
                // Save final state once to Core Data disk
                self.saveContext()
                
                // Update chat title if it's still "New Chat"
                if chat.title == "New Chat" {
                    chat.title = String(promptToSend.prefix(30))
                    chat.updatedAt = Date()
                    self.saveContext()
                    self.fetchChats()
                }
                
                self.isLoading = false
            } catch {
                self.error = "Failed to get response: \(error.localizedDescription)"
                self.logger.error("Failed to call foundation model: \(error)")
                self.isLoading = false
            }
        }
    }
    
    private func callFoundationModel(with prompt: String) async throws -> String {
        // Create a copy of messages for sending to the service (avoids Main Actor isolation issues)
        let messageHistory = messages.map { message -> [String: String] in
            return [
                "role": message.role ?? "user",
                "content": message.content ?? ""
            ]
        }
        
        // Use the FoundationModelService to get a response
        let response = try await FoundationModelService.shared.generateResponse(
            for: prompt,
            model: selectedModel,
            conversationHistory: messageHistory
        )
        return response
    }
    
    @Published var historyIndex: Int = -1
    
    var promptHistory: [String] {
        messages.filter { $0.role == "user" }.compactMap { $0.content }
    }
    
    func recallPreviousPrompt() {
        let history = promptHistory
        guard !history.isEmpty else { return }
        
        if historyIndex == -1 {
            historyIndex = history.count - 1
        } else if historyIndex > 0 {
            historyIndex -= 1
        }
        
        inputText = history[historyIndex]
    }
    
    func recallNextPrompt() {
        let history = promptHistory
        guard !history.isEmpty, historyIndex != -1 else { return }
        
        if historyIndex < history.count - 1 {
            historyIndex += 1
            inputText = history[historyIndex]
        } else {
            historyIndex = -1
            inputText = ""
        }
    }
    
    func deleteChat(_ chat: Chat) {
        viewContext.delete(chat)
        saveContext()
        if currentChat == chat {
            currentChat = nil
            messages = []
        }
        fetchChats()
    }
    
    func deleteMessage(_ message: Message) {
        viewContext.delete(message)
        saveContext()
        fetchMessagesForCurrentChat()
    }
    
    private func saveContext() {
        if viewContext.hasChanges {
            do {
                try viewContext.save()
            } catch {
                let nsError = error as NSError
                logger.error("Failed to save context: \(nsError), \(nsError.userInfo)")
            }
        }
    }
}
