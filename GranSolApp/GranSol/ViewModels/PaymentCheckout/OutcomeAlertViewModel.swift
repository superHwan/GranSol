//
//  OutcomeAlertViewModel.swift
// 提供 alert(_:isPresented:presenting:actions:message:) 中
// 文本信息：titleResource, Button text, message;
// 按钮操作：action

import Foundation

struct OutcomeAlertViewModel: Identifiable {
    let id = UUID()
    
    let title: String
    let messageText: String
    
    let dismissButtonText: String
    let dismissButtonAction: () -> Void
    
    let retryButtonText: String?
    let retryButtonAction: (() -> Void)?
    
    init(title: String,
         messageText: String,
         dismissButtonText: String,
         dismissButtonAction: @escaping () -> Void,
         retryButtonText: String? = .none,
         retryButtonAction: (() -> Void)? = .none
    ) {
        self.title = title
        self.messageText = messageText
        self.dismissButtonText = dismissButtonText
        self.dismissButtonAction = dismissButtonAction
        self.retryButtonText = retryButtonText
        self.retryButtonAction = retryButtonAction
    }
}
