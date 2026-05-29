//
//  ChatListView.swift
//  applefoundationmodel
//
//  Created by sachin kumar on 29/05/26.
//

import SwiftUI
import CoreData

struct ChatListView: View {
    @ObservedObject var viewModel: ChatViewModel
    
    var body: some View {
        VStack(spacing: 0) {
            HStack(spacing: 10) {
                Image(systemName: "cpu.fill")
                    .font(.title3)
                    .foregroundColor(.blue)
                
                Text("Local Models")
                    .font(.headline)
                    .fontWeight(.bold)
                    .foregroundColor(.primary)
                
                Spacer()
                
                Button(action: { viewModel.createNewChat() }) {
                    Image(systemName: "plus.circle.fill")
                        .font(.title3)
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
                .help("New Chat")
            }
            .padding()
            .background(Color(nsColor: NSColor.windowBackgroundColor))
            .border(width: 1, edges: [.bottom], color: Color(nsColor: NSColor.separatorColor))
            
            if viewModel.chats.isEmpty {
                VStack(spacing: 12) {
                    Image(systemName: "bubble.left.and.bubble.right")
                        .font(.system(size: 36))
                        .foregroundColor(.secondary.opacity(0.6))
                    Text("No chats yet")
                        .font(.headline)
                    Text("Ready to start secure conversation.")
                        .font(.caption)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                    Button(action: { viewModel.createNewChat() }) {
                        Text("New Chat")
                            .fontWeight(.semibold)
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .buttonStyle(.plain)
                    .padding(.top, 8)
                }
                .padding()
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .center)
            } else {
                List {
                    ForEach(viewModel.chats, id: \.id) { chat in
                        ChatListRow(
                            chat: chat,
                            isSelected: viewModel.currentChat?.id == chat.id,
                            onSelect: { viewModel.selectChat(chat) },
                            onDelete: { viewModel.deleteChat(chat) }
                        )
                        .contentShape(Rectangle())
                        .onTapGesture {
                            viewModel.selectChat(chat)
                        }
                    }
                }
                .listStyle(.sidebar)
            }
        }
    }
}

struct ChatListRow: View {
    let chat: Chat
    let isSelected: Bool
    let onSelect: () -> Void
    let onDelete: () -> Void
    
    var body: some View {
        HStack(spacing: 10) {
            Image(systemName: "bubble.right.fill")
                .font(.system(size: 11))
                .foregroundColor(isSelected ? .blue : .secondary.opacity(0.8))
                .padding(6)
                .background(isSelected ? Color.blue.opacity(0.12) : Color.primary.opacity(0.04))
                .clipShape(RoundedRectangle(cornerRadius: 6))
            
            VStack(alignment: .leading, spacing: 3) {
                Text(chat.title ?? "Untitled Chat")
                    .font(.system(size: 12, weight: isSelected ? .semibold : .regular))
                    .foregroundColor(isSelected ? .blue : .primary)
                    .lineLimit(1)
                
                if let updatedAt = chat.updatedAt {
                    Text(updatedAt, style: .time)
                        .font(.system(size: 9))
                        .foregroundColor(.secondary)
                }
            }
            
            Spacer()
        }
        .padding(.vertical, 4)
        .padding(.horizontal, 8)
        .background(isSelected ? Color.blue.opacity(0.06) : Color.clear)
        .cornerRadius(8)
        .contextMenu {
            Button(role: .destructive, action: onDelete) {
                Label("Delete Chat", systemImage: "trash")
            }
        }
    }
}

#Preview {
    let context = PersistenceController.preview.container.viewContext
    ChatListView(viewModel: ChatViewModel(viewContext: context))
}
