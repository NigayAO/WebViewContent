// The Swift Programming Language
// https://docs.swift.org/swift-book

import SwiftUI

public struct GrayPartView: View {
    
    let url: URL
    let closeAction: () -> Void
    let keepOpenedAction: () -> Void
    
    init(_ url: URL, closeAction: @escaping () -> Void, keepOpenedAction: @escaping () -> Void) {
        self.url = url
        self.closeAction = closeAction
        self.keepOpenedAction = keepOpenedAction
    }
    
    
    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                GrayPartViewRepresentable(url, closeAction: closeAction, keepOpenAction: keepOpenedAction)
            }
        }
    }
}
