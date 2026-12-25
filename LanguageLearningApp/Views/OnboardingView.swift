import SwiftUI

struct OnboardingView: View {
    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var dataStore: LanguageDataStore
    @EnvironmentObject var gameStore: GameStore

    @State private var step = 0
    @State private var selectedUI = ""
    @State private var selectedCourseId: String?
    @State private var selectedAge = ""
    @State private var selectedGoal = 10
    @State private var selectedLevel = ""
    @State private var bubblesIn = false
    @State private var showPlacement = false
    @State private var placedLevel: String?
    @State private var placementPercent = 0

    private let stepCount = 6

    private let ageChoices: [(id: String, title: String)] = [
        ("child", "Under 13"),
        ("teen", "13 to 17"),
        ("adult", "18 to 29"),
        ("mature", "30 to 49"),
        ("senior", "50 or older")
    ]

    private let goalChoices: [(minutes: Int, title: String, detail: String)] = [
        (5, "Casual", "5 minutes a day"),
        (10, "Regular", "10 minutes a day"),
        (15, "Serious", "15 minutes a day"),
        (20, "Intense", "20 minutes a day")
    ]

    private let levelChoices: [(id: String, title: String, detail: String)] = [
        ("a1", "A1 · Beginner", "Letters, words, then greetings and food"),
        ("a2", "A2 · Elementary", "Daily routine and places in town"),
        ("b1", "B1 · Intermediate", "Plans and the past"),
        ("b2", "B2 · Upper intermediate", "Opinions and reasons"),
        ("c1", "C1 · Advanced", "Work, study, and longer reasons"),
        ("c2", "C2 · Mastery", "Nuance, debate, and precise opinions"),
        ("find", "Find my level", "A short test. The app chooses A1 to C2 for you")
    ]

    var body: some View {
        ZStack {
            OnboardingBackdrop(step: step, bubblesIn: bubblesIn)
            VStack(spacing: 0) {
                progressHeader
                Group {
                    switch step {
                    case 0: welcomeStep
                    case 1: regionalStep
                    case 2: courseStep
                    case 3: ageStep
                    case 4: goalStep
                    default: levelStep
                    }
                }
            }
        }
        .preferredColorScheme(.dark)
        .onAppear {
            if selectedUI.isEmpty {
                selectedUI = RegionalLanguage.matching(code: profile.uiLanguageCode).code
            }
            withAnimation(.spring(response: 0.7, dampingFraction: 0.78)) {
                bubblesIn = true
            }
        }
    }

    private var progressHeader: some View {
        HStack(spacing: 8) {
            ForEach(0..<stepCount, id: \.self) { index in
                Capsule()
                    .fill(step >= index ? Color(red: 0.45, green: 0.62, blue: 0.98) : Color.white.opacity(0.18))
                    .frame(height: 6)
            }
        }
        .padding(.horizontal, 22)
        .padding(.top, 14)
        .padding(.bottom, 10)
    }

    private var welcomeStep: some View {
        VStack(alignment: .leading, spacing: 0) {
            Spacer()
            header(
                title: L10n.t(.welcomeTitle, selectedUI.isEmpty ? profile.uiLanguageCode : selectedUI),
                subtitle: L10n.t(.welcomeSubtitle, selectedUI.isEmpty ? profile.uiLanguageCode : selectedUI)
            )
            .padding(.bottom, 18)
            onboardingButton(L10n.t(.getStarted, selectedUI.isEmpty ? "en" : selectedUI), enabled: true) {
                withAnimation { step = 1 }
            }
        }
    }

    private var regionalStep: some View {
        let ui = selectedUI.isEmpty ? profile.uiLanguageCode : selectedUI
        return VStack(alignment: .leading, spacing: 8) {
            header(
                title: L10n.t(.chooseRegionalTitle, ui),
                subtitle: L10n.t(.chooseRegionalSubtitle, ui)
            )
            choiceList {
                ForEach(RegionalLanguage.supported) { lang in
                    choiceRow(title: lang.nativeName, detail: lang.name, selected: selectedUI == lang.code)
                        .onTapGesture { selectedUI = lang.code }
                }
            }
            onboardingButton(L10n.t(.continueButton, ui), enabled: !selectedUI.isEmpty) {
                profile.uiLanguageCode = selectedUI
                withAnimation { step = 2 }
            }
        }
    }

    private var courseStep: some View {
        let ui = profile.uiLanguageCode
        return VStack(alignment: .leading, spacing: 8) {
            header(
                title: L10n.t(.chooseCourseTitle, ui),
                subtitle: "You can add more languages later."
            )
            if let error = dataStore.loadError {
                ContentUnavailableView(L10n.t(.contentError, ui), systemImage: "exclamationmark.triangle", description: Text(error))
                Spacer()
            } else {
                choiceList {
                    ForEach(dataStore.manifest) { entry in
                        choiceRow(title: entry.name, detail: entry.framework, selected: selectedCourseId == entry.id)
                            .onTapGesture { selectedCourseId = entry.id }
                    }
                }
            }
            stepButtons(back: 1, enabled: selectedCourseId != nil, title: L10n.t(.continueButton, ui)) {
                withAnimation { step = 3 }
            }
        }
    }

    private var ageStep: some View {
        let ui = profile.uiLanguageCode
        return VStack(alignment: .leading, spacing: 8) {
            header(
                title: L10n.t(.chooseAgeTitle, ui),
                subtitle: L10n.t(.chooseAgeSubtitle, ui)
            )
            choiceList {
                ForEach(ageChoices, id: \.id) { choice in
                    choiceRow(title: choice.title, detail: "", selected: selectedAge == choice.id)
                        .onTapGesture { selectedAge = choice.id }
                }
            }
            stepButtons(back: 2, enabled: !selectedAge.isEmpty, title: L10n.t(.continueButton, ui)) {
                withAnimation { step = 4 }
            }
        }
    }

    private var goalStep: some View {
        let ui = profile.uiLanguageCode
        return VStack(alignment: .leading, spacing: 8) {
            header(
                title: L10n.t(.chooseGoalTitle, ui),
                subtitle: L10n.t(.chooseGoalSubtitle, ui)
            )
            choiceList {
                ForEach(goalChoices, id: \.minutes) { choice in
                    choiceRow(title: choice.title, detail: choice.detail, selected: selectedGoal == choice.minutes)
                        .onTapGesture { selectedGoal = choice.minutes }
                }
            }
            stepButtons(back: 3, enabled: true, title: L10n.t(.continueButton, ui)) {
                withAnimation { step = 5 }
            }
        }
    }

    private var levelStep: some View {
        let ui = profile.uiLanguageCode
        return VStack(alignment: .leading, spacing: 8) {
            header(
                title: L10n.t(.chooseLevelTitle, ui),
                subtitle: L10n.t(.chooseLevelSubtitle, ui)
            )
            choiceList {
                ForEach(levelChoices, id: \.id) { choice in
                    choiceRow(title: choice.title, detail: choice.detail, selected: selectedLevel == choice.id)
                        .onTapGesture {
                            selectedLevel = choice.id
                            if choice.id != "find" {
                                placedLevel = nil
                            }
                        }
                }
            }
            if let placedLevel {
                Text("The app placed you at \(CourseStartCatalog.displayName(for: placedLevel)) · \(placementPercent)%")
                    .font(GameTheme.body(15))
                    .foregroundStyle(Color.white.opacity(0.78))
                    .padding(.horizontal, 22)
                    .padding(.bottom, 8)
            }
            stepButtons(
                back: 4,
                enabled: canStartLevel && selectedCourseId != nil,
                title: selectedLevel == "find" && placedLevel == nil ? "Find my level" : L10n.t(.startLearning, ui)
            ) {
                if selectedLevel == "find" && placedLevel == nil {
                    showPlacement = true
                    return
                }
                finishOnboarding(ui: ui)
            }
        }
        .fullScreenCover(isPresented: $showPlacement) {
            if let selectedCourseId, let course = dataStore.course(for: selectedCourseId), let week = course.weeks.first {
                LessonSessionView(
                    course: course,
                    week: week,
                    node: LessonNode(
                        id: "placement",
                        unitIndex: 1,
                        weekNumber: week.week,
                        kind: .checkpoint,
                        title: "Find my level",
                        subtitle: "Listen, speak, write, and boxes"
                    ),
                    customDrills: LessonPathBuilder.placementDrills(for: course),
                    awardsLessonCredit: false,
                    onSessionFinished: { correct, total in
                        let percent = total == 0 ? 0 : Int((Double(correct) / Double(total) * 100).rounded())
                        placementPercent = percent
                        placedLevel = CourseStartCatalog.level(forPlacementPercent: percent)
                    }
                )
            }
        }
    }

    private var canStartLevel: Bool {
        if selectedLevel == "find" { return true }
        return !selectedLevel.isEmpty
    }

    private func finishOnboarding(ui: String) {
        guard let selectedCourseId else { return }
        let level = placedLevel ?? selectedLevel
        if let course = dataStore.course(for: selectedCourseId) {
            gameStore.placeAtStart(
                courseId: course.id,
                units: LessonPathBuilder.units(for: course),
                startLevel: level
            )
        }
        profile.completeOnboarding(
            uiLanguageCode: ui,
            courseId: selectedCourseId,
            ageBand: selectedAge,
            startLevel: level,
            dailyGoalMinutes: selectedGoal
        )
    }

    private func header(title: String, subtitle: String) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            Text(title)
                .font(GameTheme.display(34))
                .foregroundStyle(.white)
                .fixedSize(horizontal: false, vertical: true)
            Text(subtitle)
                .font(GameTheme.body(16))
                .foregroundStyle(Color.white.opacity(0.62))
                .fixedSize(horizontal: false, vertical: true)
        }
        .padding(.horizontal, 22)
        .padding(.top, 8)
    }

    private func choiceList<Content: View>(@ViewBuilder content: () -> Content) -> some View {
        ScrollView(showsIndicators: false) {
            VStack(spacing: 0) {
                content()
            }
            .padding(.horizontal, 22)
            .padding(.top, 8)
            .padding(.bottom, 12)
        }
    }

    private func choiceRow(title: String, detail: String, selected: Bool) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(alignment: .center, spacing: 12) {
                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(GameTheme.title(18))
                        .foregroundStyle(.white)
                    if !detail.isEmpty {
                        Text(detail)
                            .font(GameTheme.body(15))
                            .foregroundStyle(Color.white.opacity(0.55))
                    }
                }
                Spacer()
                if selected {
                    Image(systemName: "checkmark")
                        .font(.system(size: 15, weight: .bold, design: .rounded))
                        .foregroundStyle(Color(red: 0.45, green: 0.62, blue: 0.98))
                }
            }
            .padding(.vertical, 14)
            Rectangle()
                .fill(Color.white.opacity(0.14))
                .frame(height: 1)
        }
        .contentShape(Rectangle())
    }

    private func onboardingButton(_ title: String, enabled: Bool, action: @escaping () -> Void) -> some View {
        Button(action: action) {
            Text(title)
                .font(GameTheme.button(18))
                .foregroundStyle(enabled ? Color.black : Color.white.opacity(0.45))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 16)
                .background(enabled ? Color.white : Color.white.opacity(0.16))
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        }
        .disabled(!enabled)
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }

    private func stepButtons(back: Int, enabled: Bool, title: String, action: @escaping () -> Void) -> some View {
        HStack(spacing: 12) {
            Button {
                withAnimation { step = back }
            } label: {
                Image(systemName: "chevron.left")
                    .font(.system(size: 18, weight: .bold, design: .rounded))
                    .foregroundStyle(.white)
                    .frame(width: 54, height: 54)
                    .background(Color.white.opacity(0.12))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            Button(action: action) {
                Text(title)
                    .font(GameTheme.button(18))
                    .foregroundStyle(enabled ? Color.black : Color.white.opacity(0.45))
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(enabled ? Color.white : Color.white.opacity(0.16))
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .disabled(!enabled)
        }
        .padding(.horizontal, 22)
        .padding(.bottom, 18)
    }
}

private struct OnboardingBackdrop: View {
    let step: Int
    let bubblesIn: Bool

    var body: some View {
        GeometryReader { geo in
            ZStack {
                background
                decorations(in: geo.size)
                LinearGradient(
                    colors: [.clear, Color.black.opacity(0.55)],
                    startPoint: .center,
                    endPoint: .bottom
                )
            }
        }
        .ignoresSafeArea()
        .allowsHitTesting(false)
    }

    private var background: some View {
        switch step {
        case 0:
            return AnyView(LinearGradient(
                colors: [Color(red: 0.16, green: 0.18, blue: 0.48), Color(red: 0.05, green: 0.06, blue: 0.16)],
                startPoint: .top,
                endPoint: .bottom
            ))
        case 1:
            return AnyView(Color(red: 0.16, green: 0.12, blue: 0.08))
        case 2:
            return AnyView(Color(red: 0.18, green: 0.14, blue: 0.06))
        case 3:
            return AnyView(Color(red: 0.05, green: 0.16, blue: 0.16))
        case 4:
            return AnyView(Color(red: 0.04, green: 0.14, blue: 0.13))
        default:
            return AnyView(
                HStack(spacing: 0) {
                    Color(red: 0.28, green: 0.10, blue: 0.10)
                    Color(red: 0.08, green: 0.10, blue: 0.22)
                }
            )
        }
    }

    @ViewBuilder
    private func decorations(in size: CGSize) -> some View {
        switch step {
        case 0:
            welcomeBubbles(in: size)
        case 1:
            giantLetters(["A", "あ", "한"], tint: Color.white.opacity(0.08), in: size)
        case 2:
            giantLetters(["Ñ", "한", "ع"], tint: Color.white.opacity(0.10), in: size)
        case 3, 4:
            circles(in: size)
        default:
            levelArt(in: size)
        }
    }

    private func welcomeBubbles(in size: CGSize) -> some View {
        ZStack {
            speechBubble("Hallo", fill: Color(red: 0.98, green: 0.78, blue: 0.22), ink: Color(red: 0.18, green: 0.16, blue: 0.42))
                .rotationEffect(.degrees(-8))
                .offset(x: -size.width * 0.16, y: -size.height * 0.22)
                .scaleEffect(bubblesIn ? 1 : 0.7)
                .opacity(bubblesIn ? 1 : 0)
            speechBubble("Hola", fill: Color(red: 0.95, green: 0.42, blue: 0.38), ink: Color(red: 0.28, green: 0.10, blue: 0.22))
                .rotationEffect(.degrees(7))
                .offset(x: size.width * 0.18, y: -size.height * 0.06)
                .scaleEffect(bubblesIn ? 1 : 0.7)
                .opacity(bubblesIn ? 1 : 0)
            speechBubble("Salut", fill: Color(red: 0.62, green: 0.64, blue: 0.66), ink: Color(red: 0.16, green: 0.18, blue: 0.28))
                .rotationEffect(.degrees(-4))
                .offset(x: -size.width * 0.18, y: size.height * 0.10)
                .scaleEffect(bubblesIn ? 1 : 0.7)
                .opacity(bubblesIn ? 1 : 0)
        }
    }

    private func speechBubble(_ text: String, fill: Color, ink: Color) -> some View {
        Text(text)
            .font(GameTheme.display(42))
            .foregroundStyle(ink)
            .padding(.horizontal, 28)
            .padding(.vertical, 22)
            .background(fill)
            .clipShape(RoundedRectangle(cornerRadius: 36, style: .continuous))
            .shadow(color: .black.opacity(0.18), radius: 10, y: 6)
    }

    private func giantLetters(_ letters: [String], tint: Color, in size: CGSize) -> some View {
        ZStack {
            Text(letters[0])
                .font(.system(size: size.width * 0.62, weight: .black, design: .rounded))
                .foregroundStyle(tint)
                .offset(x: size.width * 0.22, y: -size.height * 0.18)
            Text(letters[1])
                .font(.system(size: size.width * 0.48, weight: .black, design: .rounded))
                .foregroundStyle(Color(red: 0.72, green: 0.22, blue: 0.28).opacity(0.28))
                .offset(x: size.width * 0.18, y: size.height * 0.08)
            Text(letters[2])
                .font(.system(size: size.width * 0.55, weight: .black, design: .rounded))
                .foregroundStyle(Color.white.opacity(0.07))
                .offset(x: -size.width * 0.28, y: size.height * 0.22)
            Circle()
                .fill(Color.black.opacity(0.28))
                .frame(width: size.width * 1.15, height: size.width * 1.15)
                .offset(y: size.height * 0.48)
        }
    }

    private func circles(in size: CGSize) -> some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.42, green: 0.16, blue: 0.14).opacity(0.55))
                .frame(width: 78, height: 78)
                .offset(x: size.width * 0.32, y: -size.height * 0.28)
            Circle()
                .fill(Color(red: 0.42, green: 0.32, blue: 0.12).opacity(0.7))
                .frame(width: 150, height: 150)
                .offset(x: size.width * 0.08, y: size.height * 0.02)
            Circle()
                .fill(Color.black.opacity(0.22))
                .frame(width: size.width * 1.2, height: size.width * 1.2)
                .offset(y: size.height * 0.52)
        }
    }

    private func levelArt(in size: CGSize) -> some View {
        ZStack {
            Circle()
                .fill(Color(red: 0.55, green: 0.42, blue: 0.12).opacity(0.35))
                .frame(width: 180, height: 180)
                .offset(x: -size.width * 0.18, y: -size.height * 0.22)
            speechBubble("Ciao!", fill: Color.white.opacity(0.16), ink: Color.white.opacity(0.55))
                .rotationEffect(.degrees(-6))
                .offset(x: size.width * 0.12, y: size.height * 0.02)
            Circle()
                .fill(Color.black.opacity(0.28))
                .frame(width: size.width * 1.15, height: size.width * 1.15)
                .offset(y: size.height * 0.50)
        }
    }
}
