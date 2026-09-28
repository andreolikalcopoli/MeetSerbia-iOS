//
//  ChatScreen.swift
//  mts Meet Serbia
//
//  Created by Andrija Randjelovic on 11. 2. 2026..
//
import SwiftUI

private enum ChatTutorialDefaults {
    static let shownCountKey = "chatTutorialShownCount"
    static let maxShowCount = 5
}

// MARK: - Screen

struct ChatScreen: View {
    @StateObject private var viewModel = ChatViewModel()
    @State private var showTutorial = UserDefaults.standard.integer(forKey: ChatTutorialDefaults.shownCountKey) < ChatTutorialDefaults.maxShowCount
    @State private var languageRefreshId = UserDefaultsManager.language

    private var suggestions: [String] {
        [
            LocalizationManager.shared.localizeString(localizableString: "chatSuggestionMountains"),
            LocalizationManager.shared.localizeString(localizableString: "chatSuggestionBelgradeHeritage"),
            LocalizationManager.shared.localizeString(localizableString: "chatSuggestionMonasteries"),
            LocalizationManager.shared.localizeString(localizableString: "chatSuggestionWeekendDestinations")
        ]
    }

    var body: some View {
        ZStack {
            VStack(spacing: 0) {
                VStack(spacing: 18) {
                    header
                        .padding(.top, 24)

                    if viewModel.chatItems.isEmpty && !viewModel.showIntro {
                        avatar
                            .padding(.top, 10)
                        
                        helperText
                            .padding(.top, 6)
                    }
                }
                .padding(.horizontal, 16)
                .background(Color.white)

                ScrollViewReader { proxy in
                    ScrollView {
                        VStack(spacing: 18) {
                            if viewModel.chatItems.isEmpty {
                                if viewModel.showIntro {
                                    introCard
                                        .padding(.top, 10)
                                } else {
                                    suggestionsHeader
                                        .padding(.top, 10)

                                    suggestionsList
                                        .padding(.top, 2)
                                }
                            } else {
                                VStack(spacing: 10) {
                                    ForEach(Array(viewModel.chatItems.enumerated()), id: \.element.id) { _, item in
                                        chatItemView(item)
                                            .id(item.id)
                                    }

                                    if viewModel.isAwaitingResponse {
                                        TypingBubbleRow()
                                            .id("typing-indicator")
                                    }
                                }
                                .padding(.top, 14)
                            }
                        }
                        .padding(.horizontal, 16)
                        .padding(.bottom, 12)
                    }
                    .onChangeCompat(of: viewModel.chatItems) { newValue in
                        guard let last = newValue.last else { return }
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                    .onChangeCompat(of: viewModel.isAwaitingResponse) { isLoading in
                        withAnimation(.easeOut(duration: 0.25)) {
                            if isLoading {
                                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                                    withAnimation(.easeOut(duration: 0.25)) {
                                        proxy.scrollTo("typing-indicator", anchor: .bottom)
                                    }
                                }
                            } else if let last = viewModel.chatItems.last {
                                proxy.scrollTo(last.id, anchor: .bottom)
                            }
                        }
                    }
                }

                chatInput
                    .padding(.horizontal, 16)
                    .padding(.top, 10)
                    .padding(.bottom, 10)
                    .background(Color.white)
            }
            .background(Color.white)
            .onChange(of: viewModel.routeToStart) { route in
                guard let route = route else { return }
                navigateToTravel(with: route)
                viewModel.routeToStart = nil
            }
            .onChange(of: viewModel.shouldOpenMapPicker) { shouldOpen in
                guard shouldOpen else { return }
                viewModel.shouldOpenMapPicker = false
                openMapPicker()
            }

            if showTutorial {
                ChatTutorialOverlay(isShowing: $showTutorial)
                    .transition(.opacity)
            }
        }
        .id(languageRefreshId)
        .onAppear {
            languageRefreshId = UserDefaultsManager.language
        }
    }

    private func navigateToTravel(with route: MeetSerbiaRoute) {
        let storyboard = UIStoryboard(name: "Main", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TravelVC") as? TravelViewController else {
            print("failed to instantiate TravelViewController")
            return
        }

        vc.routeFromDetails = route
        if let nav = NavigationHelper.getTopNavigationController() {
            nav.pushViewController(vc, animated: true)
        }
    }

    private func openMapPicker() {
        NavigationHelper.push(
            FilteredMapView(
                selectedCategories: [],
                isAccessibilityEnabled: false,
                onSelectLocality: { locality in
                    NavigationHelper.push(
                        storyboard: "Main",
                        identifier: "locationDescVC",
                        type: LocationDescriptionViewController.self
                    ) { vc in
                        vc.id = locality.id
                        vc.long = locality.lon
                        vc.lat = locality.lat
                    }
                }
            )
        )
    }

    // MARK: - Chat Item

    @ViewBuilder
    private func chatItemView(_ item: ChatItem) -> some View {
        switch item {
        case .message(let msg):
            ChatBubbleRow(
                    message: msg,
                    onGenerateRoute: {
                        viewModel.summarize(from: msg)
                    },
                    onUseCurrentLocation: msg.askingForOrigin ? {
                        viewModel.sendCurrentLocationAsOrigin()
                    } : nil
                )

        case .summarization(let summary):
            SummarizationBubbleRow(
                summary: summary,
                onConfirm: {
                    viewModel.startRouteFromSummary(summary)
                },
                onUpdateOrigin: { origin in
                    viewModel.updateSummarization(origin: origin)
                },
                onUpdateDestination: { destination in
                    viewModel.updateSummarization(destination: destination)
                }
            )
        }
    }

    // MARK: - Top UI (empty state)

    private var header: some View {
        HStack {
            VStack(alignment: .leading, spacing: 6) {
                Text("mts Meet Serbia")
                    .font(.system(size: 24, weight: .bold))
                    .foregroundColor(.black)

                Text(LocalizationManager.shared.localizeString(localizableString: "chatSubtitle"))
                    .font(.system(size: 16))
                    .foregroundColor(.gray)
            }

            Spacer()

            if !viewModel.chatItems.isEmpty {
                Button {
                    viewModel.resetConversation()
                } label: {
                    Image(systemName: "plus.bubble")
                        .font(.system(size: 18, weight: .semibold))
                        .foregroundColor(.blue)
                        .frame(width: 36, height: 36)
                        .background(
                            Circle()
                                .fill(Color.blue.opacity(0.1))
                        )
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var avatar: some View {
        Image("new_logo")
            .resizable()
            .scaledToFill()
            .frame(width: 92, height: 92)
            .clipShape(Circle())
            .overlay(Circle().stroke(Color.white, lineWidth: 3))
            .shadow(color: .black.opacity(0.12), radius: 10, x: 0, y: 6)
    }

    private var helperText: some View {
        Text(LocalizationManager.shared.localizeString(localizableString: "chatHelperText"))
            .multilineTextAlignment(.center)
            .font(.system(size: 16))
            .foregroundColor(.gray)
            .frame(maxWidth: .infinity)
    }

    // MARK: - Intro

    private var introCard: some View {
        VStack(alignment: .leading, spacing: 14) {
            Text(LocalizationManager.shared.localizeString(localizableString: "chatIntroTitle"))
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
                .frame(maxWidth: .infinity, alignment: .leading)

            introOption(
                title: LocalizationManager.shared.localizeString(localizableString: "chatIntroMapTitle"),
                description: LocalizationManager.shared.localizeString(localizableString: "chatIntroMapDesc"),
                icon: "map.fill",
                action: { viewModel.introPickOnMap() }
            )

            introOption(
                title: LocalizationManager.shared.localizeString(localizableString: "chatIntroAiTitle"),
                description: LocalizationManager.shared.localizeString(localizableString: "chatIntroAiDesc"),
                icon: "sparkles",
                action: { viewModel.introWantSuggestions() }
            )
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private func introOption(
        title: String,
        description: String,
        icon: String,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: icon)
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(width: 28, height: 28)

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.leading)
                        .frame(maxWidth: .infinity, alignment: .leading)

                    Text(description)
                        .font(.system(size: 13))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.leading)
                        .fixedSize(horizontal: false, vertical: true)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .padding(16)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.gray.opacity(0.10))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.gray.opacity(0.15), lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Suggestions

    private var suggestionsHeader: some View {
        HStack(spacing: 10) {
            Image(systemName: "sparkles")
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.blue)
            Text(LocalizationManager.shared.localizeString(localizableString: "suggestions"))
                .font(.system(size: 18, weight: .semibold))
                .foregroundColor(.black)
        }
    }

    private var suggestionsList: some View {
        VStack(spacing: 12) {
            ForEach(suggestions, id: \.self) { text in
                Button {
                    viewModel.sendMessage(text: text)
                } label: {
                    HStack {
                        Text(text)
                            .font(.system(size: 16, weight: .semibold))
                            .foregroundColor(.black)
                        Spacer()
                    }
                    .padding(.vertical, 16)
                    .padding(.horizontal, 18)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(Color.gray.opacity(0.10))
                    )
                }
                .buttonStyle(.plain)
            }
        }
    }

    // MARK: - Input

    private var chatInput: some View {
        let isLocked = viewModel.isAwaitingResponse || viewModel.showIntro
        let isEmptyInput = viewModel.input.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        return HStack(spacing: 12) {
            TextField(
                LocalizationManager.shared.localizeString(
                    localizableString: viewModel.showIntro ? "chatPlaceholderLocked" : "chatPlaceholder"
                ),
                text: $viewModel.input
            )
                .textFieldStyle(.plain)
                .padding(.horizontal, 16)
                .padding(.vertical, 14)
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(Color.gray.opacity(0.10))
                )
                .autocorrectionDisabled(true)
                .disabled(isLocked)

            Button {
                viewModel.sendMessage(text: viewModel.input)
            } label: {
                Image(systemName: "paperplane.fill")
                    .font(.system(size: 18, weight: .semibold))
                    .foregroundColor(.blue)
                    .frame(width: 44, height: 44)
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .disabled(isLocked || isEmptyInput)
            .opacity(isLocked || isEmptyInput ? 0.5 : 1)
        }
    }
}

// MARK: - Bubble Row

struct ChatBubbleRow: View {
    let message: ChatMessage
    let onGenerateRoute: () -> Void
    let onUseCurrentLocation: (() -> Void)?

    var isUser: Bool { message.role == .user }

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            if isUser { Spacer(minLength: 30) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 8) {
                Text(message.text)
                    .font(.system(size: 16))
                    .foregroundColor(isUser ? .white : .black)
                    .padding(.vertical, 10)
                    .padding(.horizontal, 14)
                    .background(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .fill(isUser ? Color.blue : Color.gray.opacity(0.12))
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                            .stroke(isUser ? Color.clear : Color.gray.opacity(0.15), lineWidth: 1)
                    )

                if !isUser && message.askingForOrigin, let onUseCurrentLocation {
                    Button(action: onUseCurrentLocation) {
                        HStack(spacing: 6) {
                            Image(systemName: "location.fill")
                            Text(LocalizationManager.shared.localizeString(localizableString: "useCurrentLocation"))
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.blue)
                        .padding(.vertical, 10)
                        .padding(.horizontal, 16)
                        .background(
                            Capsule()
                                .fill(Color.blue.opacity(0.12))
                        )
                    }
                    .buttonStyle(.plain)
                }

                if !isUser && message.hasTravelIntent {
                    Button(action: onGenerateRoute) {
                        HStack(spacing: 6) {
                            Image(systemName: "map.fill")
                            Text(LocalizationManager.shared.localizeString(localizableString: "generateRoute"))
                        }
                        .font(.system(size: 14, weight: .semibold))
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 10)
                        .background(
                            Capsule()
                                .fill(Color.blue)
                        )
                    }
                    .buttonStyle(.plain)
                }
            }
            .frame(width: 280, alignment: isUser ? .trailing : .leading)

            if !isUser { Spacer(minLength: 30) }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 2)
    }
}

// MARK: - Typing Row

struct TypingBubbleRow: View {
    @State private var animate = false

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            HStack(spacing: 6) {
                Circle()
                    .frame(width: 8, height: 8)
                    .scaleEffect(animate ? 1 : 0.6)
                    .opacity(animate ? 1 : 0.4)
                    .animation(.easeInOut(duration: 0.6).repeatForever().delay(0.0), value: animate)

                Circle()
                    .frame(width: 8, height: 8)
                    .scaleEffect(animate ? 1 : 0.6)
                    .opacity(animate ? 1 : 0.4)
                    .animation(.easeInOut(duration: 0.6).repeatForever().delay(0.2), value: animate)

                Circle()
                    .frame(width: 8, height: 8)
                    .scaleEffect(animate ? 1 : 0.6)
                    .opacity(animate ? 1 : 0.4)
                    .animation(.easeInOut(duration: 0.6).repeatForever().delay(0.4), value: animate)
            }
            .foregroundColor(.gray)
            .padding(.vertical, 12)
            .padding(.horizontal, 14)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.gray.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.gray.opacity(0.15), lineWidth: 1)
            )

            Spacer(minLength: 30)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 2)
        .onAppear {
            animate = true
        }
    }
}

// MARK: Suggested Route

struct SuggestedRouteWaypointRow: View {
    let waypoint: SuggestedRouteWaypoint

    var body: some View {
        HStack(spacing: 10) {
            ZStack {
                Circle()
                    .fill(Color.blue.opacity(0.12))
                    .frame(width: 28, height: 28)

                Text("\(waypoint.order)")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundColor(.blue)
            }

            Text(waypoint.name)
                .font(.system(size: 14, weight: .medium))
                .foregroundColor(.black)

            Spacer()
        }
        .padding(.vertical, 4)
    }
}

// MARK: - SummarizationBubbleRow

struct SummarizationBubbleRow: View {
    let summary: SummarizationMessage
    let onConfirm: () -> Void
    let onUpdateOrigin: (String) -> Void
    let onUpdateDestination: (String) -> Void

    @State private var originInput: String = ""
    @State private var destinationInput: String = ""

    var body: some View {
        HStack(alignment: .bottom, spacing: 10) {
            VStack(alignment: .leading, spacing: 12) {
                Text(summary.reply)
                    .font(.system(size: 15))
                    .foregroundColor(.black)

                if summary.isMissingOrigin {
                    missingFieldInput(
                        label: LocalizationManager.shared.localizeString(localizableString: "enterOrigin"),
                        placeholder: LocalizationManager.shared.localizeString(localizableString: "originPlaceholder"),
                        text: $originInput,
                        onSubmit: { onUpdateOrigin(originInput) }
                    )
                }

                if summary.isMissingDestination {
                    missingFieldInput(
                        label: LocalizationManager.shared.localizeString(localizableString: "enterDestination"),
                        placeholder: LocalizationManager.shared.localizeString(localizableString: "destinationPlaceholder"),
                        text: $destinationInput,
                        onSubmit: { onUpdateDestination(destinationInput) }
                    )
                }

                if summary.isComplete {
                    HStack(spacing: 6) {
                        Label(summary.origin, systemImage: "mappin.circle.fill")
                        Image(systemName: "arrow.right")
                        Label(summary.destination, systemImage: "flag.fill")
                    }
                    .font(.system(size: 13))
                    .foregroundColor(.blue)

                    if !summary.waypoints.isEmpty {
                        VStack(alignment: .leading, spacing: 8) {
                            Text(LocalizationManager.shared.localizeString(localizableString: "stops"))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.black)

                            ForEach(summary.waypoints.sorted { $0.order < $1.order }) { waypoint in
                                SuggestedRouteWaypointRow(waypoint: waypoint)
                            }
                        }
                    }
                }

                actionButtons
            }
            .padding(12)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(Color.gray.opacity(0.12))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .stroke(Color.gray.opacity(0.15), lineWidth: 1)
            )

            Spacer(minLength: 30)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 2)
    }

    private func missingFieldInput(label: String, placeholder: String, text: Binding<String>, onSubmit: @escaping () -> Void) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(label)
                .font(.system(size: 13, weight: .semibold))
                .foregroundColor(.black)

            HStack(spacing: 8) {
                TextField(placeholder, text: text)
                    .textFieldStyle(.plain)
                    .padding(.horizontal, 12)
                    .padding(.vertical, 10)
                    .background(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .fill(Color.white)
                    )
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .stroke(Color.blue.opacity(0.3), lineWidth: 1)
                    )

                Button(action: onSubmit) {
                    Image(systemName: "checkmark.circle.fill")
                        .font(.system(size: 24))
                        .foregroundColor(.blue)
                }
                .buttonStyle(.plain)
                .disabled(text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
                .opacity(text.wrappedValue.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? 0.4 : 1)
            }
        }
    }

    private var actionButtons: some View {
        VStack(spacing: 8) {
            if summary.isComplete {
                Text(LocalizationManager.shared.localizeString(localizableString: "startRouteHint"))
                    .font(.system(size: 11))
                    .foregroundColor(.gray)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
                    .frame(maxWidth: .infinity)
            }

            Button(action: onConfirm) {
                HStack {
                    Spacer()
                    Label(LocalizationManager.shared.localizeString(localizableString: "startRoute"), systemImage: "map.fill")
                        .font(.system(size: 14, weight: .semibold))
                    Spacer()
                }
                .padding(.vertical, 12)
                .background(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .fill(summary.isComplete ? Color.blue : Color.gray.opacity(0.3))
                )
                .foregroundColor(.white)
            }
            .buttonStyle(.plain)
            .disabled(!summary.isComplete)
        }
        .padding(.top, 4)
    }
}

// MARK: - Chat Tutorial

struct ChatTutorialOverlay: View {
    @Binding var isShowing: Bool
    @State private var currentStep: TutorialStep = .welcome
    @State private var appear = false

    var body: some View {
        ZStack {
            // Dimmed background
            Color.black.opacity(appear ? 0.6 : 0)
                .ignoresSafeArea()
                .onTapGesture { advance() }

            VStack(spacing: 0) {
                Spacer()

                // Card
                VStack(spacing: 20) {
                    // Step indicator
                    HStack(spacing: 6) {
                        ForEach(TutorialStep.allCases, id: \.rawValue) { step in
                            Capsule()
                                .fill(step == currentStep ? Color.blue : Color.gray.opacity(0.3))
                                .frame(width: step == currentStep ? 24 : 8, height: 8)
                                .animation(.easeInOut(duration: 0.3), value: currentStep)
                        }
                    }

                    // Icon
                    ZStack {
                        Circle()
                            .fill(Color.blue.opacity(0.12))
                            .frame(width: 64, height: 64)

                        Image(systemName: currentStep.icon)
                            .font(.system(size: 28, weight: .semibold))
                            .foregroundColor(.blue)
                    }
                    .scaleEffect(appear ? 1 : 0.5)
                    .animation(.spring(response: 0.4, dampingFraction: 0.7), value: appear)

                    // Title
                    Text(currentStep.title)
                        .font(.system(size: 20, weight: .bold))
                        .foregroundColor(.black)
                        .multilineTextAlignment(.center)

                    // Description
                    Text(currentStep.description)
                        .font(.system(size: 15))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .fixedSize(horizontal: false, vertical: true)
                        .padding(.horizontal, 8)

                    // Buttons
                    HStack(spacing: 12) {
                        if currentStep != .welcome {
                            Button {
                                withAnimation(.easeInOut(duration: 0.3)) {
                                    if let prev = TutorialStep(rawValue: currentStep.rawValue - 1) {
                                        currentStep = prev
                                    }
                                }
                            } label: {
                                Text(LocalizationManager.shared.localizeString(localizableString: "tutorialBack"))
                                    .font(.system(size: 15, weight: .semibold))
                                    .foregroundColor(.blue)
                                    .frame(maxWidth: .infinity)
                                    .padding(.vertical, 14)
                                    .background(
                                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                                            .fill(Color.blue.opacity(0.1))
                                    )
                            }
                            .buttonStyle(.plain)
                        }

                        Button {
                            advance()
                        } label: {
                            Text(isLastStep
                                 ? LocalizationManager.shared.localizeString(localizableString: "tutorialDone")
                                 : LocalizationManager.shared.localizeString(localizableString: "tutorialNext"))
                                .font(.system(size: 15, weight: .semibold))
                                .foregroundColor(.white)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 14)
                                .background(
                                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                                        .fill(Color.blue)
                                )
                        }
                        .buttonStyle(.plain)
                    }
                }
                .padding(24)
                .background(
                    RoundedRectangle(cornerRadius: 24, style: .continuous)
                        .fill(Color.white)
                        .shadow(color: .black.opacity(0.15), radius: 20, x: 0, y: 10)
                )
                .padding(.horizontal, 24)
                .offset(y: appear ? 0 : 100)
                .animation(.spring(response: 0.5, dampingFraction: 0.8), value: appear)

                Spacer()
            }

            // Skip button
            VStack {
                HStack {
                    Spacer()
                    Button {
                        dismiss()
                    } label: {
                        Text(LocalizationManager.shared.localizeString(localizableString: "tutorialSkip"))
                            .font(.system(size: 14, weight: .medium))
                            .foregroundColor(.white.opacity(0.8))
                            .padding(.horizontal, 16)
                            .padding(.vertical, 8)
                            .background(
                                Capsule()
                                    .fill(Color.white.opacity(0.2))
                            )
                    }
                    .padding(.trailing, 20)
                    .padding(.top, 60)
                }
                Spacer()
            }
            .opacity(appear ? 1 : 0)
        }
        .onAppear {
            withAnimation { appear = true }
        }
    }

    private var isLastStep: Bool {
        currentStep == TutorialStep.allCases.last
    }

    private func advance() {
        if let next = TutorialStep(rawValue: currentStep.rawValue + 1) {
            withAnimation(.easeInOut(duration: 0.3)) {
                currentStep = next
            }
        } else {
            dismiss()
        }
    }

    private func dismiss() {
        withAnimation(.easeOut(duration: 0.25)) {
            appear = false
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            let currentCount = UserDefaults.standard.integer(forKey: ChatTutorialDefaults.shownCountKey)
            let updatedCount = min(currentCount + 1, ChatTutorialDefaults.maxShowCount)

            UserDefaults.standard.set(updatedCount, forKey: ChatTutorialDefaults.shownCountKey)
            isShowing = false
        }
    }
}

// MARK: - Preview

#Preview {
    ChatScreen()
}
