//
//  TutorialStep.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 23. 4. 2026..
//

enum TutorialStep: Int, CaseIterable {
    case welcome = 0
    case suggestions
    case chat
    case generateRoute
    case newConversation

    var title: String {
        switch self {
        case .welcome: return LocalizationManager.shared.localizeString(localizableString: "tutorialWelcomeTitle")
        case .suggestions: return LocalizationManager.shared.localizeString(localizableString: "tutorialSuggestionsTitle")
        case .chat: return LocalizationManager.shared.localizeString(localizableString: "tutorialChatTitle")
        case .generateRoute: return LocalizationManager.shared.localizeString(localizableString: "tutorialGenerateRouteTitle")
        case .newConversation: return LocalizationManager.shared.localizeString(localizableString: "tutorialNewConversationTitle")
        }
    }

    var description: String {
        switch self {
        case .welcome: return LocalizationManager.shared.localizeString(localizableString: "tutorialWelcomeDescription")
        case .suggestions: return LocalizationManager.shared.localizeString(localizableString: "tutorialSuggestionsDescription")
        case .chat: return LocalizationManager.shared.localizeString(localizableString: "tutorialChatDescription")
        case .generateRoute: return LocalizationManager.shared.localizeString(localizableString: "tutorialGenerateRouteDescription")
        case .newConversation: return LocalizationManager.shared.localizeString(localizableString: "tutorialNewConversationDescription")
        }
    }

    var icon: String {
        switch self {
        case .welcome: return "hand.wave.fill"
        case .suggestions: return "sparkles"
        case .chat: return "bubble.left.and.bubble.right.fill"
        case .generateRoute: return "map.fill"
        case .newConversation: return "plus.bubble"
        }
    }
}
