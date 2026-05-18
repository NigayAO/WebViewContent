// The Swift Programming Language
// https://docs.swift.org/swift-book

import SwiftUI

public struct GrayPartView: View {
    
    private let url: URL
    private let closeAction: () -> Void
    private let keepOpenedAction: () -> Void
    
    public init(url: URL, closeAction: @escaping () -> Void, keepOpenedAction: @escaping () -> Void) {
        self.url = url
        self.closeAction = closeAction
        self.keepOpenedAction = keepOpenedAction
    }
    
    public var body: some View {
        ZStack {
            Color.black.ignoresSafeArea()
            
            VStack(spacing: 0) {
                GrayPartViewRepresentable(grayURL: url, closeAction: closeAction, keepOpenAction: keepOpenedAction)
            }
        }
    }
}
