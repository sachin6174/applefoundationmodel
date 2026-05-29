//
//  ContentView.swift
//  applefoundationmodel
//
//  Created by sachin kumar on 29/05/26.
//

import SwiftUI
import CoreData

struct ContentView: View {
    @Environment(\.managedObjectContext) private var viewContext
    @StateObject private var viewModel: ChatViewModel
    
    init() {
        let context = PersistenceController.shared.container.viewContext
        _viewModel = StateObject(wrappedValue: ChatViewModel(viewContext: context))
    }

    var body: some View {
        HStack(spacing: 0) {
            // Chat list sidebar
            ChatListView(viewModel: viewModel)
                .frame(minWidth: 250, maxWidth: 300)
                .background(Color(nsColor: NSColor.controlBackgroundColor))
            
            // Main chat view
            if let _ = viewModel.currentChat {
                ChatView(viewModel: viewModel)
                    .environment(\.managedObjectContext, viewContext)
            } else {
                VStack {
                    Image(systemName: "bubble.right")
                        .font(.system(size: 64))
                        .foregroundColor(.gray)
                    Text("Start a New Chat")
                        .font(.title)
                    Text("Select a chat or create a new one to begin")
                        .foregroundColor(.gray)
                    Button(action: { viewModel.createNewChat() }) {
                        Text("New Chat")
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .cornerRadius(8)
                    }
                    .padding()
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity)
            }
        }
    }
}

#Preview {
    ContentView().environment(\.managedObjectContext, PersistenceController.preview.container.viewContext)
}
