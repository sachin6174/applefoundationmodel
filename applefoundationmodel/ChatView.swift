//
//  ChatView.swift
//  applefoundationmodel
//
//  Created by sachin kumar on 29/05/26.
//

import SwiftUI
import CoreData

struct ChatView: View {
    @ObservedObject var viewModel: ChatViewModel
    @Environment(\.managedObjectContext) private var viewContext
    
    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 16) {
                VStack(alignment: .leading, spacing: 4) {
                    Text(viewModel.currentChat?.title ?? "Chat")
                        .font(.title3)
                        .fontWeight(.semibold)
                        .foregroundColor(.primary)
                    
                    HStack(spacing: 4) {
                        Image(systemName: "shield.fill")
                            .foregroundColor(.green)
                            .font(.system(size: 10))
                        Text("Secure Local Model Only")
                            .font(.system(size: 10, weight: .medium))
                            .foregroundColor(.green)
                    }
                    .padding(.horizontal, 6)
                    .padding(.vertical, 2)
                    .background(Color.green.opacity(0.12))
                    .cornerRadius(4)
                }
                
                Spacer()
                
                // Modern Local Model Picker
                Picker("", selection: $viewModel.selectedModel) {
                    ForEach(LocalModel.allCases) { model in
                        HStack {
                            Image(systemName: model.icon)
                            Text(model.rawValue)
                        }
                        .tag(model)
                    }
                }
                .pickerStyle(.menu)
                .frame(width: 220)
                
                Button(action: { viewModel.createNewChat() }) {
                    Image(systemName: "square.and.pencil")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
                .help("New Conversation")
            }
            .padding()
            .background(Color(nsColor: NSColor.windowBackgroundColor))
            .border(width: 1, edges: [.bottom], color: Color(nsColor: NSColor.separatorColor))
            
            // Messages Scroll
            ScrollViewReader { scrollProxy in
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        if viewModel.messages.isEmpty {
                            VStack(spacing: 12) {
                                Spacer()
                                Image(systemName: "cpu")
                                    .font(.system(size: 48))
                                    .foregroundColor(.blue.opacity(0.8))
                                Text("Offline AI Playground")
                                    .font(.headline)
                                Text("All inference runs completely offline on your device Neural Engine. Select an optimized local model from the header to begin.")
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                                    .multilineTextAlignment(.center)
                                    .frame(maxWidth: 400)
                                Spacer()
                            }
                            .frame(maxWidth: .infinity, minHeight: 400, alignment: .center)
                            .padding()
                        } else {
                            ForEach(viewModel.messages, id: \.id) { message in
                                MessageRow(message: message, activeModel: viewModel.selectedModel)
                                    .id(message.id)
                            }
                        }
                    }
                    .padding()
                    .onChange(of: viewModel.messages.count) { _, _ in
                        if let lastMessage = viewModel.messages.last {
                            withAnimation {
                                scrollProxy.scrollTo(lastMessage.id, anchor: .bottom)
                            }
                        }
                    }
                }
                .defaultScrollAnchor(.bottom)
            }
            
            // Error message
            if let error = viewModel.error {
                HStack {
                    Image(systemName: "exclamationmark.triangle.fill")
                    Text(error)
                    Spacer()
                    Button(action: { viewModel.error = nil }) {
                        Image(systemName: "xmark.circle")
                    }
                    .buttonStyle(.plain)
                }
                .padding()
                .background(Color.red.opacity(0.1))
                .foregroundColor(.red)
                .border(width: 1, edges: [.bottom], color: Color(nsColor: NSColor.separatorColor))
            }
            
            // Staged Attachments View / Active Recording Waveform
            if viewModel.isRecordingAudio {
                HStack(spacing: 12) {
                    Image(systemName: "mic.fill")
                        .foregroundColor(.red)
                        .scaleEffect(1.2)
                    
                    Text("Recording Voice Message...")
                        .font(.system(size: 11, weight: .semibold))
                        .foregroundColor(.red)
                    
                    // Animated Waveform simulation
                    HStack(spacing: 3) {
                        ForEach(0..<12, id: \.self) { _ in
                            RoundedRectangle(cornerRadius: 1)
                                .fill(Color.red)
                                .frame(width: 3, height: CGFloat.random(in: 4...20))
                        }
                    }
                    
                    Spacer()
                    
                    Text(String(format: "%d:%02d", viewModel.recordingDuration / 60, viewModel.recordingDuration % 60))
                        .font(.system(size: 11, weight: .bold))
                        .foregroundColor(.secondary)
                }
                .padding(.horizontal)
                .padding(.vertical, 10)
                .background(Color.red.opacity(0.06))
            } else if !viewModel.stagedAttachments.isEmpty {
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 10) {
                        ForEach(viewModel.stagedAttachments) { attachment in
                            HStack(spacing: 6) {
                                Image(systemName: attachment.iconName)
                                    .foregroundColor(.blue)
                                Text(attachment.name)
                                    .font(.caption)
                                    .lineLimit(1)
                                Button(action: {
                                    if let idx = viewModel.stagedAttachments.firstIndex(of: attachment) {
                                        viewModel.stagedAttachments.remove(at: idx)
                                    }
                                }) {
                                    Image(systemName: "xmark.circle.fill")
                                        .foregroundColor(.secondary)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding(.horizontal, 10)
                            .padding(.vertical, 6)
                            .background(Color.blue.opacity(0.1))
                            .cornerRadius(12)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
                .background(Color(nsColor: NSColor.windowBackgroundColor))
            }
            
            // Input area
            HStack(spacing: 12) {
                Button(action: { viewModel.selectAttachment() }) {
                    Image(systemName: "paperclip")
                        .font(.title3)
                        .foregroundColor(.blue)
                        .padding(6)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isLoading || viewModel.isRecordingAudio)
                
                // Mic recording trigger
                Button(action: {
                    if viewModel.isRecordingAudio {
                        viewModel.stopRecording()
                    } else {
                        viewModel.startRecording()
                    }
                }) {
                    Image(systemName: viewModel.isRecordingAudio ? "stop.fill" : "mic.fill")
                        .font(.title3)
                        .foregroundColor(viewModel.isRecordingAudio ? .red : .blue)
                        .padding(6)
                }
                .buttonStyle(.plain)
                .disabled(viewModel.isLoading)
                
                TextField(viewModel.isRecordingAudio ? "Recording voice memo..." : "Ask \(viewModel.selectedModel.rawValue)...", text: $viewModel.inputText)
                    .textFieldStyle(.roundedBorder)
                    .disabled(viewModel.isLoading || viewModel.isRecordingAudio)
                    .onSubmit {
                        if (!viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty || !viewModel.stagedAttachments.isEmpty) && !viewModel.isLoading {
                            viewModel.sendMessage()
                        }
                    }
                    .onKeyPress(.upArrow) {
                        viewModel.recallPreviousPrompt()
                        return .handled
                    }
                    .onKeyPress(.downArrow) {
                        viewModel.recallNextPrompt()
                        return .handled
                    }
                
                Button(action: { viewModel.sendMessage() }) {
                    if viewModel.isLoading {
                        ProgressView()
                            .progressViewStyle(.circular)
                            .scaleEffect(0.8)
                    } else {
                        Image(systemName: "paperplane.fill")
                            .foregroundColor(.white)
                            .padding(6)
                            .background((viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty && viewModel.stagedAttachments.isEmpty) ? Color.gray : Color.blue)
                            .clipShape(Circle())
                    }
                }
                .disabled((viewModel.inputText.trimmingCharacters(in: .whitespaces).isEmpty && viewModel.stagedAttachments.isEmpty) || viewModel.isLoading || viewModel.isRecordingAudio)
                .buttonStyle(.plain)
            }
            .padding()
            .background(Color(nsColor: NSColor.windowBackgroundColor))
            .border(width: 1, edges: [.top], color: Color(nsColor: NSColor.separatorColor))
        }
    }
}
struct MessageRow: View {
    @ObservedObject var message: Message
    let activeModel: LocalModel
    
    var isUserMessage: Bool {
        message.role == "user"
    }

    // Helper to parse attachments
    var attachments: [AttachmentInfo] {
        guard let content = message.content, content.hasPrefix("[ATTACHMENTS:") else { return [] }
        // Extract JSON string between "[ATTACHMENTS:" and "]"
        guard let endIndex = content.firstIndex(of: "]") else { return [] }
        let startIndex = content.index(content.startIndex, offsetBy: 13)
        let jsonString = String(content[startIndex..<endIndex])
        guard let data = jsonString.data(using: .utf8) else { return [] }
        return (try? JSONDecoder().decode([AttachmentInfo].self, from: data)) ?? []
    }
    
    // Helper to get clean prompt text (excluding attachments prefix)
    var cleanText: String {
        guard let content = message.content else { return "" }
        if content.hasPrefix("[ATTACHMENTS:") {
            guard let endIndex = content.firstIndex(of: "]") else { return content }
            let nextIndex = content.index(after: endIndex)
            return String(content[nextIndex...])
        }
        return content
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if isUserMessage {
                Spacer()
            } else {
                Image(systemName: activeModel.icon)
                    .font(.system(size: 14))
                    .padding(8)
                    .background(Color.blue.opacity(0.12))
                    .clipShape(Circle())
                    .foregroundColor(.blue)
            }
            
            VStack(alignment: isUserMessage ? .trailing : .leading, spacing: 4) {
                // Header tag for assistant message
                if !isUserMessage {
                    Text(activeModel.rawValue)
                        .font(.system(size: 9, weight: .bold))
                        .foregroundColor(.blue)
                        .padding(.bottom, 2)
                }
                
                if let content = message.content, content.hasPrefix("[IMAGE_PLAYGROUND]") {
                    ImagePlaygroundCard(content: content)
                } else {
                    VStack(alignment: .leading, spacing: 8) {
                        let atts = attachments
                        if !atts.isEmpty {
                            VStack(alignment: .leading, spacing: 6) {
                                ForEach(atts) { att in
                                    if att.type == "image" {
                                        VStack(alignment: .leading, spacing: 0) {
                                            if let nsImage = NSImage(contentsOfFile: att.path) {
                                                Image(nsImage: nsImage)
                                                    .resizable()
                                                    .aspectRatio(contentMode: .fill)
                                                    .frame(width: 200, height: 130)
                                                    .clipped()
                                            } else {
                                                Image(systemName: "photo")
                                                    .font(.largeTitle)
                                                    .frame(width: 200, height: 130)
                                                    .background(Color.gray.opacity(0.2))
                                            }
                                            
                                            HStack {
                                                Image(systemName: "photo")
                                                    .foregroundColor(.blue)
                                                Text(att.name)
                                                    .font(.caption)
                                                    .foregroundColor(.primary)
                                                    .lineLimit(1)
                                            }
                                            .padding(8)
                                            .background(Color(nsColor: NSColor.controlBackgroundColor))
                                        }
                                        .cornerRadius(8)
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.primary.opacity(0.1), lineWidth: 1))
                                    } else if att.type == "audio" {
                                        AudioPlayerView(name: att.name)
                                    } else {
                                        HStack(spacing: 8) {
                                            Image(systemName: att.iconName)
                                                .font(.title3)
                                                .foregroundColor(.blue)
                                            VStack(alignment: .leading, spacing: 2) {
                                                Text(att.name)
                                                    .font(.system(size: 11, weight: .semibold))
                                                    .lineLimit(1)
                                                    .foregroundColor(.primary)
                                                Text("Local Document File")
                                                    .font(.system(size: 8))
                                                    .foregroundColor(.secondary)
                                            }
                                            Spacer()
                                        }
                                        .padding(8)
                                        .frame(width: 200)
                                        .background(Color(nsColor: NSColor.controlBackgroundColor))
                                        .cornerRadius(8)
                                        .overlay(RoundedRectangle(cornerRadius: 8).stroke(Color.primary.opacity(0.1), lineWidth: 1))
                                    }
                                }
                            }
                        }
                        
                        if !cleanText.isEmpty {
                            Text(LocalizedStringKey(cleanText))
                                .textSelection(.enabled)
                                .font(.system(size: 13))
                        }
                    }
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        isUserMessage 
                        ? LinearGradient(colors: [Color.blue, Color(red: 0.2, green: 0.4, blue: 0.9)], startPoint: .topLeading, endPoint: .bottomTrailing)
                        : LinearGradient(colors: [Color(nsColor: NSColor.controlBackgroundColor), Color(nsColor: NSColor.controlBackgroundColor).opacity(0.85)], startPoint: .top, endPoint: .bottom)
                    )
                    .foregroundColor(isUserMessage ? .white : .primary)
                    .cornerRadius(12)
                    .shadow(color: Color.black.opacity(0.04), radius: 2, x: 0, y: 1)
                    .overlay(
                        RoundedRectangle(cornerRadius: 12)
                            .stroke(Color.primary.opacity(isUserMessage ? 0 : 0.08), lineWidth: 1)
                    )
                }
                
                if let timestamp = message.timestamp {
                    Text(timestamp, style: .time)
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                        .padding(.horizontal, 8)
                }
            }
            
            if isUserMessage {
                Image(systemName: "person.circle.fill")
                    .font(.system(size: 14))
                    .padding(8)
                    .foregroundColor(.secondary)
            } else {
                Spacer()
            }
        }
    }
}

extension View {
    func border(width: CGFloat, edges: [Edge], color: Color) -> some View {
        overlay(EdgeBorder(width: width, edges: edges).foregroundColor(color))
    }
}

struct EdgeBorder: Shape {
    var width: CGFloat = 1
    var edges: [Edge] = [.top, .bottom, .leading, .trailing]
    
    func path(in rect: CGRect) -> Path {
        var path = Path()
        for edge in edges {
            var x: CGFloat {
                switch edge {
                case .top, .bottom, .leading:
                    return rect.minX
                case .trailing:
                    return rect.maxX - width
                }
            }
            var y: CGFloat {
                switch edge {
                case .top, .leading, .trailing:
                    return rect.minY
                case .bottom:
                    return rect.maxY - width
                }
            }
            var w: CGFloat {
                switch edge {
                case .top, .bottom:
                    return rect.width
                case .leading, .trailing:
                    return width
                }
            }
            var h: CGFloat {
                switch edge {
                case .top, .bottom:
                    return width
                case .leading, .trailing:
                    return rect.height
                }
            }
            path.addRect(CGRect(x: x, y: y, width: w, height: h))
        }
        return path
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    ChatView(viewModel: ChatViewModel(viewContext: context))
        .environment(\.managedObjectContext, context)
}

struct ImagePlaygroundCard: View {
    let content: String
    @State private var isHovering = false
    @State private var isAnimating = false
    
    struct Payload: Codable {
        let prompt: String
        let gradientStart: String
        let gradientEnd: String
        let symbol: String
        let title: String
        let style: String
    }
    
    var payload: Payload? {
        guard let jsonString = content.components(separatedBy: "[IMAGE_PLAYGROUND]").last,
              let data = jsonString.data(using: .utf8) else {
            print("❌ Failed to parse JSON string or data from: \(content)")
            return nil
        }
        do {
            return try JSONDecoder().decode(Payload.self, from: data)
        } catch {
            print("❌ JSON Decoding Error: \(error). JSON String was: \(jsonString)")
            return nil
        }
    }
    
    var body: some View {
        if let data = payload {
            VStack(alignment: .leading, spacing: 0) {
                // Generative Canvas
                ZStack {
                    // Mesh-like linear gradient
                    LinearGradient(
                        colors: [
                            Color(hex: data.gradientStart) ?? .purple,
                            Color(hex: data.gradientEnd) ?? .pink
                        ],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    )
                    
                    if data.symbol == "cone" {
                        ConeShape()
                            .fill(LinearGradient(colors: [.white, .white.opacity(0.85), .black.opacity(0.3)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 90, height: 110)
                            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 5)
                            .scaleEffect(isHovering ? 1.15 : 1.0)
                            .rotationEffect(.degrees(isAnimating ? 8 : 0))
                            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isHovering)
                    } else if data.symbol == "sphere" {
                        Circle()
                            .fill(RadialGradient(colors: [.white, Color.black.opacity(0.4)], center: .init(x: 0.35, y: 0.35), startRadius: 0, endRadius: 55))
                            .frame(width: 95, height: 95)
                            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 5)
                            .scaleEffect(isHovering ? 1.15 : 1.0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isHovering)
                    } else if data.symbol == "pyramid" {
                        PyramidShape()
                            .fill(LinearGradient(colors: [.white, .white.opacity(0.85), .black.opacity(0.35)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 95, height: 95)
                            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 5)
                            .scaleEffect(isHovering ? 1.15 : 1.0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isHovering)
                    } else if data.symbol == "cylinder" {
                        CylinderShape()
                            .fill(LinearGradient(colors: [.white, .white.opacity(0.8), .black.opacity(0.3)], startPoint: .leading, endPoint: .trailing))
                            .frame(width: 80, height: 105)
                            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 5)
                            .scaleEffect(isHovering ? 1.15 : 1.0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isHovering)
                    } else if data.symbol == "cube" {
                        CubeShape()
                            .fill(LinearGradient(colors: [.white, .white.opacity(0.85), .black.opacity(0.3)], startPoint: .topLeading, endPoint: .bottomTrailing))
                            .frame(width: 95, height: 95)
                            .shadow(color: .black.opacity(0.15), radius: 5, x: 0, y: 5)
                            .scaleEffect(isHovering ? 1.15 : 1.0)
                            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isHovering)
                    } else {
                        // Large center SF Symbol
                        Image(systemName: data.symbol)
                            .font(.system(size: 64, weight: .thin))
                            .foregroundColor(.white)
                            .shadow(color: .white.opacity(0.4), radius: 10, x: 0, y: 0)
                            .scaleEffect(isHovering ? 1.15 : 1.0)
                            .rotationEffect(.degrees(isAnimating ? 360 : 0))
                            .animation(.spring(response: 0.4, dampingFraction: 0.5), value: isHovering)
                            .animation(isAnimating ? .linear(duration: 8).repeatForever(autoreverses: false) : .default, value: isAnimating)
                    }
                }
                .frame(width: 320, height: 200)
                .onHover { hover in
                    isHovering = hover
                }
                .onAppear {
                    isAnimating = true
                }
                
                // Glassmorphic metadata footer
                VStack(alignment: .leading, spacing: 4) {
                    HStack {
                        Text(data.title)
                            .font(.system(size: 13, weight: .semibold))
                            .foregroundColor(.primary)
                        Spacer()
                        Text(data.style)
                            .font(.system(size: 9, weight: .bold))
                            .foregroundColor(.blue)
                            .padding(.horizontal, 6)
                            .padding(.vertical, 2)
                            .background(Color.blue.opacity(0.12))
                            .cornerRadius(4)
                    }
                    
                    Text("\"\(data.prompt)\"")
                        .font(.system(size: 10, weight: .light))
                        .foregroundColor(.secondary)
                        .lineLimit(2)
                        .padding(.top, 2)
                }
                .padding(12)
                .background(Color(nsColor: NSColor.controlBackgroundColor))
            }
            .frame(width: 320)
            .cornerRadius(16)
            .overlay(
                RoundedRectangle(cornerRadius: 16)
                    .stroke(Color.primary.opacity(0.08), lineWidth: 1)
            )
            .shadow(color: Color.black.opacity(0.06), radius: 8, x: 0, y: 4)
            .padding(.vertical, 4)
        } else {
            Text("Generating Canvas Asset...")
                .font(.caption)
                .foregroundColor(.secondary)
        }
    }
}

// Convenient Hex Color initializer
extension Color {
    init?(hex: String) {
        var cleanHex = hex.trimmingCharacters(in: .whitespacesAndNewlines)
        if cleanHex.hasPrefix("#") {
            cleanHex.removeFirst()
        }
        
        var rgb: UInt64 = 0
        guard Scanner(string: cleanHex).scanHexInt64(&rgb) else { return nil }
        
        let r, g, b: Double
        if cleanHex.count == 6 {
            r = Double((rgb >> 16) & 0xFF) / 255.0
            g = Double((rgb >> 8) & 0xFF) / 255.0
            b = Double(rgb & 0xFF) / 255.0
            self.init(red: r, green: g, blue: b)
        } else {
            return nil
        }
    }
}

// Vector Graphics custom Shapes for high-fidelity 3D renderings
struct ConeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let top = CGPoint(x: rect.midX, y: rect.minY + 15)
        let bottomLeft = CGPoint(x: rect.minX + 15, y: rect.maxY - 15)
        let bottomRight = CGPoint(x: rect.maxX - 15, y: rect.maxY - 15)
        
        path.move(to: top)
        path.addLine(to: bottomLeft)
        path.addCurve(to: bottomRight,
                      control1: CGPoint(x: bottomLeft.x + 10, y: bottomLeft.y + 20),
                      control2: CGPoint(x: bottomRight.x - 10, y: bottomRight.y + 20))
        path.addLine(to: top)
        path.closeSubpath()
        return path
    }
}

struct CylinderShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let width = rect.width
        let height = rect.height
        let rx = width / 2
        let ry: CGFloat = 12
        
        path.addEllipse(in: CGRect(x: rect.minX, y: rect.minY, width: width, height: ry * 2))
        
        path.move(to: CGPoint(x: rect.minX, y: rect.minY + ry))
        path.addLine(to: CGPoint(x: rect.minX, y: rect.maxY - ry))
        path.addCurve(to: CGPoint(x: rect.maxX, y: rect.maxY - ry),
                      control1: CGPoint(x: rect.minX + rx / 2, y: rect.maxY + ry / 2),
                      control2: CGPoint(x: rect.maxX - rx / 2, y: rect.maxY + ry / 2))
        path.addLine(to: CGPoint(x: rect.maxX, y: rect.minY + ry))
        path.closeSubpath()
        return path
    }
}

struct PyramidShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let top = CGPoint(x: rect.midX, y: rect.minY + 10)
        let left = CGPoint(x: rect.minX + 10, y: rect.maxY - 15)
        let center = CGPoint(x: rect.midX + 5, y: rect.maxY - 5)
        let right = CGPoint(x: rect.maxX - 10, y: rect.maxY - 20)
        
        path.move(to: top)
        path.addLine(to: left)
        path.addLine(to: center)
        path.closeSubpath()
        
        path.move(to: top)
        path.addLine(to: center)
        path.addLine(to: right)
        path.closeSubpath()
        return path
    }
}

struct CubeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let cx = rect.midX
        let cy = rect.midY
        let size = min(rect.width, rect.height) / 2
        
        let p0 = CGPoint(x: cx, y: cy - size)
        let p1 = CGPoint(x: cx + size * 0.86, y: cy - size * 0.5)
        let p2 = CGPoint(x: cx + size * 0.86, y: cy + size * 0.5)
        let p3 = CGPoint(x: cx, y: cy + size)
        let p4 = CGPoint(x: cx - size * 0.86, y: cy + size * 0.5)
        let p5 = CGPoint(x: cx - size * 0.86, y: cy - size * 0.5)
        
        path.move(to: p0)
        path.addLine(to: p1)
        path.addLine(to: CGPoint(x: cx, y: cy))
        path.addLine(to: p5)
        path.closeSubpath()
        
        path.move(to: CGPoint(x: cx, y: cy))
        path.addLine(to: p4)
        path.addLine(to: p3)
        path.closeSubpath()
        
        path.move(to: CGPoint(x: cx, y: cy))
        path.addLine(to: p1)
        path.addLine(to: p2)
        path.addLine(to: p3)
        path.closeSubpath()
        
        return path
    }
}

struct AudioPlayerView: View {
    let name: String
    @State private var isPlaying = false
    @State private var progress: Double = 0.0
    @State private var timer: Timer? = nil
    
    var body: some View {
        HStack(spacing: 12) {
            Button(action: {
                isPlaying.toggle()
                if isPlaying {
                    progress = 0.0
                    timer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { _ in
                        withAnimation(.linear(duration: 0.1)) {
                            if progress < 1.0 {
                                progress += 0.02
                            } else {
                                isPlaying = false
                                progress = 0.0
                                timer?.invalidate()
                                timer = nil
                            }
                        }
                    }
                } else {
                    timer?.invalidate()
                    timer = nil
                }
            }) {
                Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                    .font(.title3)
                    .foregroundColor(.white)
                    .frame(width: 32, height: 32)
                    .background(Color.blue)
                    .clipShape(Circle())
            }
            .buttonStyle(.plain)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(name)
                    .font(.system(size: 11, weight: .semibold))
                    .foregroundColor(.primary)
                
                // Pulsing HSL gradient waveform bars
                HStack(alignment: .center, spacing: 2) {
                    ForEach(0..<18, id: \.self) { index in
                        RoundedRectangle(cornerRadius: 1)
                            .fill(progress > Double(index)/18.0 ? Color.blue : Color.gray.opacity(0.3))
                            .frame(width: 3, height: isPlaying ? CGFloat.random(in: 6...24) : 12)
                    }
                }
                .frame(height: 24)
            }
            
            Spacer()
        }
        .padding(10)
        .frame(width: 220)
        .background(Color(nsColor: NSColor.controlBackgroundColor))
        .cornerRadius(12)
        .overlay(RoundedRectangle(cornerRadius: 12).stroke(Color.primary.opacity(0.1), lineWidth: 1))
        .onDisappear {
            timer?.invalidate()
        }
    }
}
