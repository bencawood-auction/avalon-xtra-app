//
//  Avalon_Xtra_AppApp.swift
//  Avalon Xtra App
//
//  Created by Ben Cawood on 5/28/24.
//

import SwiftUI
import KeychainAccess
import Firebase
import FirebaseAuth

@main
struct AvalonXtraApp: App {
    init() {
        FirebaseApp.configure()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
