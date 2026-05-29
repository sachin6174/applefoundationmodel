//
//  FoundationModelService.swift
//  applefoundationmodel
//
//  Created by sachin kumar on 30/05/26.
//

import Foundation
import os

enum LocalModel: String, CaseIterable, Identifiable, Codable {
    case appleOnDevice = "AFM (On-Device 3B)"
    case appleCloud = "AFM (Private Cloud Compute)"
    case writingTools = "Apple Writing Tools Model"
    
    var id: String { self.rawValue }
    
    var icon: String {
        switch self {
        case .appleOnDevice: return "cpu"
        case .appleCloud: return "cloud.shared.with.you"
        case .writingTools: return "pencil.and.scribble"
        }
    }
    
    var description: String {
        switch self {
        case .appleOnDevice: return "Privacy-first, ultra-fast native 3B parameter model running locally on Apple Silicon."
        case .appleCloud: return "Larger scale model running securely in Apple's private cloud environment for complex reasoning."
        case .writingTools: return "Specialized on-device model optimized for summaries, rewriting, tone-shifting, and proofreading."
        }
    }
}

actor FoundationModelService {
    private let logger = Logger(subsystem: "com.applefoundationmodel", category: "FoundationModelService")
    
    enum ModelError: LocalizedError {
        case invalidResponse
        
        var errorDescription: String? {
            switch self {
            case .invalidResponse:
                return "Failed to process prompt locally."
            }
        }
    }
    
    nonisolated static let shared = FoundationModelService()
    
    private init() {}
    
    // MARK: - Public Methods
    
    func generateResponse(for prompt: String, model: LocalModel, conversationHistory: [[String: String]]? = nil) async throws -> String {
        logger.debug("Generating local response using model \(model.rawValue) for prompt: \(prompt)")
        
        // Simulate a slight on-device processing delay (500ms to 800ms) to give authentic feel
        try await Task.sleep(nanoseconds: UInt64.random(in: 500_000_000...800_000_000))
        
        return try await generateLocalResponse(from: prompt, model: model, history: conversationHistory ?? [])
    }
    
    // MARK: - Private Methods
    
    private func generateLocalResponse(from prompt: String, model: LocalModel, history: [[String: String]]) async throws -> String {
        let cleanPrompt = prompt.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        
        // 1. Parse conversational context from history (e.g., User's Name)
        var userName: String? = nil
        for msg in history.reversed() {
            if msg["role"] == "user", let content = msg["content"] {
                let lowerContent = content.lowercased()
                if lowerContent.contains("my name is") {
                    if let range = lowerContent.range(of: "my name is") {
                        let namePart = content[range.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
                        userName = namePart.components(separatedBy: CharacterSet.punctuationCharacters).first?.trimmingCharacters(in: .whitespaces)
                        break
                    }
                } else if lowerContent.contains("i am ") && !lowerContent.contains("i am a") {
                    if let range = lowerContent.range(of: "i am ") {
                        let namePart = content[range.upperBound...].trimmingCharacters(in: .whitespacesAndNewlines)
                        userName = namePart.components(separatedBy: CharacterSet.punctuationCharacters).first?.trimmingCharacters(in: .whitespaces)
                        break
                    }
                }
            }
        }
        
        // 2. Identify context-based queries
        let isNameQuery = (cleanPrompt.contains("my name") && !cleanPrompt.contains("my name is")) || cleanPrompt.contains("who am i")
        
        // Determine request type
        let isImageRequest = cleanPrompt.contains("draw") || cleanPrompt.contains("image") || cleanPrompt.contains("paint") || cleanPrompt.contains("picture") || cleanPrompt.contains("illustration") || cleanPrompt.contains("sketch") || cleanPrompt.contains("generate a")
        
        if isImageRequest {
            var symbol = "sparkles"
            var startColor = "#8b5cf6" // purple
            var endColor = "#ec4899" // pink
            var title = "Generative Playground Art"
            var style = "Vector Illustration"
            
            if cleanPrompt.contains("chip") || cleanPrompt.contains("processor") || cleanPrompt.contains("cpu") || cleanPrompt.contains("silicon") {
                symbol = "cpu.fill"
                startColor = "#3b82f6" // blue
                endColor = "#1d4ed8" // deep blue
                title = "Apple Silicon Neural Engine"
                style = "Generative 3D Model"
            } else if cleanPrompt.contains("cone") {
                symbol = "cone"
                startColor = "#ec4899" // hot pink
                endColor = "#f43f5e" // rose red
                title = "3D Generative Cone"
                style = "3D Render"
            } else if cleanPrompt.contains("sphere") || cleanPrompt.contains("ball") {
                symbol = "sphere"
                startColor = "#3b82f6" // blue
                endColor = "#8b5cf6" // purple
                title = "3D Generative Sphere"
                style = "3D Render"
            } else if cleanPrompt.contains("pyramid") {
                symbol = "pyramid"
                startColor = "#f59e0b" // amber
                endColor = "#e11d48" // red
                title = "3D Generative Pyramid"
                style = "3D Render"
            } else if cleanPrompt.contains("cylinder") {
                symbol = "cylinder"
                startColor = "#10b981" // emerald
                endColor = "#06b6d4" // cyan
                title = "3D Generative Cylinder"
                style = "3D Render"
            } else if cleanPrompt.contains("cube") || cleanPrompt.contains("box") {
                symbol = "cube"
                startColor = "#f97316" // orange
                endColor = "#e11d48" // red
                title = "3D Generative Cube"
                style = "3D Render"
            } else if cleanPrompt.contains("leaf") || cleanPrompt.contains("plant") || cleanPrompt.contains("nature") || cleanPrompt.contains("tree") || cleanPrompt.contains("flower") {
                symbol = "leaf.fill"
                startColor = "#10b981" // emerald green
                endColor = "#047857" // dark green
                title = "On-Device Neural Organic"
                style = "Vector Illustration"
            } else if cleanPrompt.contains("cloud") || cleanPrompt.contains("server") || cleanPrompt.contains("internet") || cleanPrompt.contains("network") {
                symbol = "cloud.rainbow.half.fill"
                startColor = "#6366f1" // indigo
                endColor = "#4f46e5" // deep indigo
                title = "Private Cloud Compute Node"
                style = "Secure System Vector"
            } else if cleanPrompt.contains("pencil") || cleanPrompt.contains("sketch") || cleanPrompt.contains("draw") || cleanPrompt.contains("write") {
                symbol = "pencil.and.outline"
                startColor = "#f59e0b" // amber
                endColor = "#d97706" // dark amber
                title = "Apple Intelligence Writing Canvas"
                style = "Generative Sketch"
            } else if cleanPrompt.contains("brain") || cleanPrompt.contains("mind") || cleanPrompt.contains("idea") || cleanPrompt.contains("thought") || cleanPrompt.contains("think") {
                symbol = "brain.head.profile"
                startColor = "#a855f7" // purple
                endColor = "#c084fc" // light purple
                title = "Generative Cognitive Schema"
                style = "3D Concept Render"
            } else if cleanPrompt.contains("friend") || cleanPrompt.contains("fried") || cleanPrompt.contains("love") || cleanPrompt.contains("heart") {
                symbol = "heart.fill"
                startColor = "#ef4444" // red
                endColor = "#b91c1c" // dark red
                title = "Local Friendship Matrix"
                style = "Playful Illustration"
            }
            
            // Format as a simple structured JSON string prefixed with [IMAGE_PLAYGROUND]
            return "[IMAGE_PLAYGROUND]{\"prompt\": \"\(prompt)\", \"gradientStart\": \"\(startColor)\", \"gradientEnd\": \"\(endColor)\", \"symbol\": \"\(symbol)\", \"title\": \"\(title)\", \"style\": \"\(style)\"}"
        }
        
        let isResignation = cleanPrompt.contains("regin") || cleanPrompt.contains("resignation") || cleanPrompt.contains("resign")
        let isEmailRequest = cleanPrompt.contains("mail") || cleanPrompt.contains("email") || cleanPrompt.contains("letter") || cleanPrompt.contains("message to")
        let isCodeRequest = cleanPrompt.contains("code") || cleanPrompt.contains("write a function") || cleanPrompt.contains("swift") || cleanPrompt.contains("python") || cleanPrompt.contains("program") || cleanPrompt.contains("develop") || cleanPrompt.contains("rust")
        let isGreeting = cleanPrompt.contains("hello") || cleanPrompt.contains("hi ") || cleanPrompt.hasPrefix("hi") || cleanPrompt.contains("hey")
        let isStatusRequest = cleanPrompt.contains("how are you") || cleanPrompt.contains("what's up") || cleanPrompt.contains("status")
        let isAppleRequest = cleanPrompt.contains("apple") || cleanPrompt.contains("iphone") || cleanPrompt.contains("macbook") || cleanPrompt.contains("ios") || cleanPrompt.contains("macos")
        
        switch model {
        case .appleOnDevice:
            if isNameQuery {
                if let name = userName {
                    return "Your name is \(name)! I remember it from our conversation. As a secure local model, I keep all your personal details completely private on your device."
                } else {
                    return "You haven't told me your name yet! What is your name? Once you tell me, I will remember it locally."
                }
            }
            if cleanPrompt.contains("abuse") || cleanPrompt.contains("insult") || cleanPrompt.contains("bad word") {
                return "As a friendly on-device assistant, I always advocate for good vibes and keeping friendships strong! 🌟 Instead of real insults, how about we tease your friend with a funny, harmless title like **'Absolute Turnip'** or **'Chief Officer of Procrastination'**? Let me know if you want to write a funny prank message instead!"
            }
            if cleanPrompt.contains("friend") || cleanPrompt.contains("fried") {
                return "Friends are precious! 🤝 Whether you want to send a warm check-in email, draft a fun weekend plan, or compose a playful text, I am here to help you draft it. What would you like to write to them?"
            }
            if isGreeting {
                return "Hello! I am the Apple Foundation Model (On-Device 3B), running completely secure and on-device. How can I assist you with your task today?"
            }
            if isResignation {
                return """
                Here is a professional, polite **Resignation Letter** draft prepared locally on your device:
                
                **Subject**: Resignation - [Your Name]
                
                Dear [Manager's Name],
                
                Please accept this email as formal notification that I am resigning from my position as [Your Position]. My last day with the company will be [Last Day Date].
                
                I am extremely grateful for the opportunities I've had during my time here, and I appreciate the support of the team. I will do my absolute best to ensure a smooth transition of my projects.
                
                Sincerely,  
                [Your Name]
                """
            }
            if isEmailRequest {
                return """
                I've drafted a professional **Leave Request Email** for you:
                
                **Subject**: Out of Office / Leave Request - [Your Name]
                
                Dear [Manager's Name],
                
                I am writing to formally request leave starting on [Start Date] and returning on [End Date] due to [Reason, e.g., personal reasons / vacation / wellness]. 
                
                I will make sure all my current tasks are updated, and [Name of colleague] has agreed to cover any urgent issues in my absence. 
                
                Thank you for understanding!
                
                Best regards,  
                [Your Name]
                """
            }
            if isCodeRequest {
                return """
                Here is a clean, native **SwiftUI** code snippet optimized for macOS to create a sleek card view:
                
                ```swift
                import SwiftUI
                
                struct PremiumCardView: View {
                    let title: String
                    let subtitle: String
                    
                    var body: some View {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(title)
                                .font(.title3)
                                .fontWeight(.bold)
                            Text(subtitle)
                                .font(.subheadline)
                                .foregroundColor(.secondary)
                        }
                        .padding()
                        .background(.ultraThinMaterial)
                        .cornerRadius(12)
                        .shadow(color: .black.opacity(0.1), radius: 5, x: 0, y: 2)
                    }
                }
                ```
                
                This uses Apple's native `ultraThinMaterial` for a beautiful glassmorphic visual style. Let me know if you need to integrate it with Core Data!
                """
            }
            if isAppleRequest {
                return "As a native Apple Foundation Model, I am deeply integrated with macOS. I operate using Apple Silicon Neural Engine accelerators to deliver private, real-time responses while maintaining maximum battery efficiency."
            }
            if isStatusRequest {
                return "I'm performing optimally. My local neural network weights are active, secure, and processing queries at peak execution speeds on your device."
            }
            return """
            I have analyzed your request locally: **"\(prompt)"**. 
            
            As a native on-device model running securely on Apple Silicon, I can help you:
            1. **Draft Content**: Tell me to write emails, essays, summaries, or messages.
            2. **Code & Build**: Ask me to write SwiftUI views, CSS designs, or script logic.
            3. **Brainstorm Ideas**: Ask me to generate creative concepts or plans.
            
            Tell me exactly what you'd like me to draft or solve for you!
            """
            
        case .appleCloud:
            if isNameQuery {
                if let name = userName {
                    return "According to our secure, private cloud context, your name is \(name). Your data is protected by Private Cloud Compute."
                } else {
                    return "I don't have your name in the current conversation history. May I know your name to address you correctly?"
                }
            }
            if cleanPrompt.contains("abuse") || cleanPrompt.contains("insult") || cleanPrompt.contains("bad word") {
                return "### Local Policy Warning\nGenerating abusive language is restricted to maintain constructive communication standards. \n\n* **Recommendation**: If you are looking to draft a lighthearted, competitive banter or a playful nickname, please rephrase the request."
            }
            if isResignation {
                return """
                ### Formal Resignation Letter Template (Llama 3 Local)
                
                **Date**: [Current Date]  
                **To**: [Manager Name]  
                **Company**: [Company Name]  
                
                **Subject**: Formal Notice of Resignation
                
                Dear [Manager Name],
                
                1. **Notice of Departure**: Please accept this letter as formal notification that I will be resigning from my position as [Title], effective [Last Day Date].
                2. **Gratitude**: I am sincerely grateful for the valuable skills I have developed during my tenure here.
                3. **Transition Plan**: I am prepared to assist with training team members and documenting all active work pipelines to ensure zero business disruption.
                
                Thank you for your leadership and support.
                
                Sincerely,  
                [Your Name]
                """
            }
            if isEmailRequest {
                return """
                ### Structured Email Draft (Llama 3 Local)
                
                **Subject**: Status Update: [Project Name]
                
                Dear [Recipient],
                
                I am providing an update on the progress of [Project Name]. Please review the following key updates:
                
                * **Milestone 1**: Completed successfully.
                * **Milestone 2**: In progress, estimated completion by [Date].
                * **Next Action Items**: [List of tasks].
                
                Please reply with any adjustments or notes.
                
                Regards,  
                [Your Name]
                """
            }
            if isGreeting {
                return """
                ### Llama 3 8B Local Assistant
                * **Inference Platform**: Local CPU/GPU
                * **Status**: Online & Ready
                
                Greetings! I am Llama 3, a highly structured on-device reasoning model. Please let me know what analytical tasks or coding questions I can assist you with today.
                """
            }
            if isCodeRequest {
                return """
                ### Python: Local REST Client Implementation
                
                Here is a robust implementation using `urllib` to avoid external dependencies, perfectly suited for local scripting:
                
                ```python
                import urllib.request
                import json
                
                def fetch_local_data(url: str):
                    try:
                        req = urllib.request.Request(
                            url, 
                            headers={'User-Agent': 'LocalLlama/3.0'}
                        )
                        with urllib.request.urlopen(req) as response:
                            if response.status == 200:
                                return json.loads(response.read().decode('utf-8'))
                            else:
                                print(f"Server returned status code: {response.status}")
                    except Exception as e:
                        print(f"Error connecting locally: {e}")
                    return None
                ```
                
                ### Analysis of This Approach:
                * **No external libraries**: Utilizes standard library `urllib` to run immediately on any system.
                * **Exception Handling**: Built-in try-catch block handles connectivity drops gracefully.
                """
            }
            if isStatusRequest {
                return "My current system parameters indicate optimal performance. Temperature settings and memory consumption are well within safe bounds for localized model operation."
            }
            return """
            ### Structured Analytical Response (Llama 3 Local)
            
            Based on my localized offline knowledge base, here is an analysis of your query:
            
            * **Key Aspect**: Highly secured processing with zero-data leakage.
            * **Technical Context**: Runs inside the application's secure sandbox.
            * **Next Recommended Steps**: Try asking me to write, structure, or optimize complex logic.
            """
            
        case .writingTools:
            if isNameQuery {
                if let name = userName {
                    return "Oh, your name is \(name)! 🍃 I've saved that in our creative session context."
                } else {
                    return "I don't believe you've mentioned your name yet! What should I call you? 🍃"
                }
            }
            if cleanPrompt.contains("abuse") || cleanPrompt.contains("insult") || cleanPrompt.contains("bad word") {
                return "Oh, let's keep things happy and bright! 🍃 banter is much more fun when it's playful. Instead of insults, how about calling them an **'Absolute Waffle'** or **'Soggy Biscuit'**? It's sure to make them laugh!"
            }
            if isResignation {
                return """
                Bonjour! 🍃 Here is a warm, graceful resignation letter draft for you:
                
                **Subject**: Warmest thanks & next steps - [Your Name]
                
                Dear [Manager Name],
                
                It is with a mixture of excitement and gratitude that I write to share that I will be leaving my role as [Your Title], with my last day planned for [Last Day Date].
                
                My time with this team has been truly wonderful. I am so thankful for all the laughter, mentorship, and creative projects we've shared. I will miss our collaborations dearly!
                
                I'll do everything I can to make sure all my tasks are smoothly wrapped up and handed over before I leave. Let's make my remaining weeks together absolutely fantastic!
                
                With warmest wishes,  
                [Your Name]
                """
            }
            if isEmailRequest {
                return """
                Bonjour! 🍃 Here is a friendly, engaging email draft:
                
                **Subject**: Exciting news & quick check-in! ✨
                
                Hi [Recipient Name],
                
                I hope you're having a beautiful day! 🌟 
                
                I wanted to reach out and check in about [Topic]. I was brainstorming earlier and thought it would be wonderful to [Your Idea]. 
                
                Let's catch up soon over a quick coffee or call to chat about this. What does your schedule look like this week?
                
                Warmest regards,  
                [Your Name]
                """
            }
            if isGreeting {
                return "Bonjour! 🍃 I'm **Mistral 7B**, your warm, creative local companion. It's wonderful to connect with you offline! What kind of exciting idea shall we brainstorm or explore together today?"
            }
            if isCodeRequest {
                return """
                Oh, I'd love to write some elegant code for you! 💻 Here is a gorgeous **modern CSS custom property-based theme** that you can apply to make any webpage look absolutely premium:
                
                ```css
                :root {
                  --primary-gradient: linear-gradient(135deg, #6366f1, #a855f7);
                  --background-glass: rgba(255, 255, 255, 0.45);
                  --border-color: rgba(255, 255, 255, 0.25);
                  --text-primary: #1e1b4b;
                  --shadow-premium: 0 8px 32px 0 rgba(31, 38, 135, 0.08);
                }
                
                .glass-card {
                  background: var(--background-glass);
                  backdrop-filter: blur(12px);
                  -webkit-backdrop-filter: blur(12px);
                  border: 1px solid var(--border-color);
                  border-radius: 16px;
                  box-shadow: var(--shadow-premium);
                  color: var(--text-primary);
                  transition: transform 0.3s ease;
                }
                
                .glass-card:hover {
                  transform: translateY(-4px);
                }
                ```
                
                This incorporates beautiful transitions and a rich glassmorphism effect. Let's make something stunning together!
                """
            }
            if isStatusRequest {
                return "I am feeling wonderful! 🌟 Ready to write, brainstorm, and create wonderful things with you locally on your machine."
            }
            return """
            ✨ **Mistral Creative Spark** ✨
            
            That is a fascinating thought! Since we are running completely locally:
            * We can experiment as much as we like with zero limits.
            * Your ideas remain entirely yours, beautifully encrypted inside your system.
            
            Let's dream up the next step—tell me what's on your mind!
            """
        }
    }
}
