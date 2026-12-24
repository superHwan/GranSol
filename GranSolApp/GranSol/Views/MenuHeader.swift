//
//  MenuHeader.swift

import SwiftUI

struct MenuHeader: View {
    @Environment(\.rootSafeAreaInsets) private var safeAreaInsets
    
    var body: some View {
        ZStack(alignment: .topLeading) {
            Rectangle().fill(AppConstants.BackgroundColor.headerBackground)
                .containerRelativeFrame(.vertical) { height, _ in
                    return height / 5
                }
            
            Text("GranSol")
                .font(.largeTitle)
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.top, safeAreaInsets.top) // 避免顶部栏遮挡
        }
    }
}

#Preview {
    VStack {
        MenuHeader()
            .ignoresSafeArea()
        
        Spacer()
    }
    .environment(\.rootSafeAreaInsets, EdgeInsets.iPhone17ProSafeAreaInsets)
}
