import SwiftUI

struct LessonSessionView: View {
    let course: LanguageCourse
    let week: CourseWeek
    let node: LessonNode
    var customDrills: [DrillItem]? = nil
    var awardsLessonCredit: Bool = true
    var cityNodeIds: [String] = []
    var lessonTestDrills: [DrillItem] = []
    var testRecordId: String? = nil
    var isSkillTest: Bool = false
    var celebrationTitle: String = "Lesson Complete!"
    var testIntroTitle: String? = nil
    var testIntroDetail: String? = nil
    var onSessionFinished: ((Int, Int) -> Void)? = nil

    @Environment(\.dismiss) private var dismiss
    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var gameStore: GameStore
    @EnvironmentObject var progressStore: ProgressStore
    @ObservedObject private var voice = VoiceCoach.shared
    @StateObject private var speech = SpeechPracticeEngine()

    @State private var drills: [DrillItem] = []
    @State private var index = 0
    @State private var selected: String?
    @State private var typed = ""
    @State private var puzzleTiles: [PuzzleTile] = []
    @State private var slots: [UUID?] = [nil]
    @State private var connections: [String: String] = [:]
    @State private var checked = false
    @State private var wasCorrect = false
    @State private var correctCount = 0
    @State private var finished = false
    @State private var permissionDenied = false
    @State private var speakScore: Int?
    @State private var matchRights: [String] = []
    @State private var loadingDrills = true
    @State private var streakBefore = 0
    @State private var gemPulse = false
    @State private var gemDropText: String?
    @State private var shakeWrong = false
    @State private var chestAwarded = false
    @State private var showCorrectBurst = false
    @State private var questionPop = false
    @State private var lessonGemReward = 0
    @State private var stageChestDue = false
    @State private var hintNote: WordHint?
    @State private var hintShown = false
    @State private var hintLeaving = false
    @State private var hintToken = 0
    @State private var showingSentenceRule = false
    @State private var awaitingTestStart = false
    @State private var inSkillTest = false
    @State private var speakArmed = false
    @State private var speakSettleToken = 0
    @Namespace private var wordFlight

    private var placedIds: [UUID] {
        slots.compactMap { $0 }
    }

    private var current: DrillItem? {
        guard index < drills.count else { return nil }
        return drills[index]
    }

    private var usesPuzzleBoard: Bool {
        guard let current else { return false }
        switch current.kind {
        case .selectMeaning, .selectWord, .listenSelect, .fillBlank, .wordBank:
            return true
        default:
            return false
        }
    }

    var body: some View {
        ZStack {
            Color(red: 0.07, green: 0.09, blue: 0.12).ignoresSafeArea()
            if finished {
                resultsView
            } else if awaitingTestStart {
                testIntroView
            } else if let current {
                ZStack {
                    VStack(spacing: 0) {
                        topBar
                            .padding(.horizontal, 18)
                            .padding(.top, 8)
                        Group {
                            if current.kind == .compare && showingSentenceRule {
                                sentenceRuleBoard(current)
                            } else if usesPuzzleBoard {
                                puzzleBoard(current)
                            } else if current.kind == .matchPairs {
                                matchBoard(current)
                            } else if current.kind == .speak {
                                speakBoard(current)
                            } else if current.kind == .typeListen {
                                writeBoard(current)
                            } else {
                                legacyBoard(current)
                            }
                        }
                        .id(index)
                        .scaleEffect(questionPop ? 1 : 0.94)
                        .opacity(questionPop ? 1 : 0)
                        .offset(x: shakeWrong ? 12 : 0)
                        .transition(.asymmetric(
                            insertion: .move(edge: .trailing).combined(with: .opacity),
                            removal: .move(edge: .leading).combined(with: .opacity)
                        ))
                    }
                    .animation(.spring(response: 0.42, dampingFraction: 0.86), value: index)
                    if showCorrectBurst {
                        CorrectAnswerBurst()
                            .offset(y: -20)
                    }
                    if let hintNote, hintShown {
                        stickyHint(hintNote)
                            .padding(.horizontal, 28)
                            .transition(.scale(scale: 0.72).combined(with: .opacity).combined(with: .offset(y: -18)))
                    }
                }
            } else {
                VStack(spacing: 12) {
                    ProgressView().tint(.white)
                    Text(profile.text(.preparingWords))
                        .font(.subheadline)
                        .foregroundStyle(GameTheme.muted)
                }
            }
        }
        .preferredColorScheme(.dark)
        .task { await start() }
        .onChange(of: speech.isRecording) { wasRecording, isRecording in
            if wasRecording, !isRecording {
                autoCheckSpeaking()
            }
        }
        .onChange(of: speech.transcript) { _, newValue in
            scheduleSpeakSettle(newValue)
        }
        .onDisappear {
            voice.stop()
            speech.stop()
            AnswerSoundPlayer.shared.stop()
        }
        .alert(profile.text(.permissionNeeded), isPresented: $permissionDenied) {
            Button(profile.text(.done), role: .cancel) {}
        } message: {
            Text(profile.text(.micPermission))
        }
    }

    private var topBar: some View {
        HStack(spacing: 12) {
            Button {
                dismiss()
            } label: {
                Image(systemName: "xmark")
                    .font(.title3.weight(.semibold))
                    .foregroundStyle(GameTheme.muted)
            }
            GeometryReader { geo in
                ZStack(alignment: .leading) {
                    Capsule().fill(Color.white.opacity(0.12))
                    Capsule()
                        .fill(GameTheme.path)
                        .frame(width: geo.size.width * CGFloat(index) / CGFloat(max(drills.count, 1)))
                }
            }
            .frame(height: 14)
            if inSkillTest || isSkillTest {
                Text("TEST")
                    .font(.system(size: 10, weight: .heavy))
                    .foregroundStyle(.white)
                    .padding(.horizontal, 8)
                    .padding(.vertical, 4)
                    .background(Color(red: 0.98, green: 0.58, blue: 0.12))
                    .clipShape(Capsule())
            }
            ZStack(alignment: .topTrailing) {
                GemLifeChip(
                    count: gameStore.gems,
                    pulse: gemPulse,
                    compact: true
                )
                if let gemDropText {
                    Text(gemDropText)
                        .font(.caption2.bold())
                        .foregroundStyle(GameTheme.heart)
                        .offset(y: gemPulse ? 18 : 8)
                        .opacity(gemPulse ? 0 : 1)
                }
            }
            .onChange(of: gameStore.gems) { oldValue, newValue in
                withAnimation(.spring(response: 0.28, dampingFraction: 0.45)) {
                    gemPulse = true
                }
                if newValue < oldValue {
                    gemDropText = "-\(oldValue - newValue)"
                } else if newValue > oldValue {
                    gemDropText = "+\(newValue - oldValue)"
                }
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.55) {
                    withAnimation(.easeOut(duration: 0.2)) {
                        gemPulse = false
                        gemDropText = nil
                    }
                }
            }
        }
        .frame(height: 28)
    }

    private func puzzleBoard(_ item: DrillItem) -> some View {
        VStack(alignment: .leading, spacing: 0) {
            Text(puzzleTitle(item))
                .font(.title2.bold())
                .foregroundStyle(.white)
                .padding(.horizontal, 20)
                .padding(.top, 18)

            if isAlphabetStage {
                Text(alphabetPromptLanguage(item))
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.muted)
                    .padding(.horizontal, 20)
                    .padding(.top, 16)
            }

            promptHeader(item)
                .padding(.horizontal, 20)
                .padding(.top, isAlphabetStage ? 8 : 18)

            dropBoxes
                .padding(.horizontal, 20)
                .padding(.top, 22)

            Text(placeHint)
                .font(.caption)
                .foregroundStyle(GameTheme.muted)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 10)

            Spacer(minLength: 12)

            if isAlphabetStage {
                Text(alphabetChoiceLanguage(item))
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.muted)
                    .frame(maxWidth: .infinity)
                    .padding(.bottom, 8)
            }

            tileBank
                .padding(.horizontal, 20)
                .padding(.bottom, 18)

            if checked {
                feedbackBanner
                    .padding(.horizontal, 16)
                    .padding(.bottom, 10)
            }

            puzzleActions(item)
                .padding(.horizontal, 16)
                .padding(.bottom, 16)
        }
        .animation(.spring(response: 0.4, dampingFraction: 0.86), value: checked)
    }

    private func promptHeader(_ item: DrillItem) -> some View {
        HStack(alignment: .center, spacing: 14) {
            Button {
                let spoken = promptSpeech(item)
                if !spoken.text.isEmpty {
                    voice.speak(spoken.text, courseId: spoken.courseId)
                }
            } label: {
                Image(systemName: "speaker.wave.2.fill")
                    .font(.title)
                    .foregroundStyle(.white)
                    .frame(width: 56, height: 56)
                    .background(GameTheme.path)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .buttonStyle(.plain)

            Text(bubbleText(item))
                .font(isAlphabetStage ? GameTheme.display(32) : .largeTitle.bold())
                .foregroundStyle(.white)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
                .onTapGesture {
                    if hintNote != nil, !hintShown, !(testRecordId?.hasPrefix("module-") ?? false) {
                        replayHint()
                    }
                }

            hintNoteButton
        }
        .animation(.spring(response: 0.42, dampingFraction: 0.78), value: hintShown)
    }

    private var dropBoxes: some View {
        GeometryReader { geo in
            let metrics = DropBoxMetrics(width: geo.size.width, count: slots.count)
            let rows = stride(from: 0, to: slots.count, by: metrics.columns).map { start in
                Array(start..<min(start + metrics.columns, slots.count))
            }
            VStack(spacing: metrics.spacing) {
                ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                    HStack(spacing: metrics.spacing) {
                        ForEach(row, id: \.self) { index in
                            dropBox(
                                index: index,
                                tileId: slots[index],
                                width: metrics.boxWidth,
                                height: metrics.boxHeight
                            )
                        }
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height, alignment: .center)
        }
        .frame(height: dropAreaHeight)
    }

    private var dropAreaHeight: CGFloat {
        let count = max(slots.count, 1)
        if count == 1 { return 160 }
        if count == 2 { return 140 }
        return 220
    }

    private func dropBox(index: Int, tileId: UUID?, width: CGFloat, height: CGFloat) -> some View {
        let tile = tileId.flatMap { id in puzzleTiles.first { $0.id == id } }
        let reviewed = checked && tile != nil
        let accent = wasCorrect ? GameTheme.path : GameTheme.heart
        return ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 2.5, dash: tile == nil ? [8, 6] : []))
                .foregroundStyle(reviewed ? accent.opacity(0.9) : (tile == nil ? Color.white.opacity(0.28) : Color.white.opacity(0.16)))
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(reviewed ? accent.opacity(0.16) : (tile == nil ? Color.white.opacity(0.03) : Color(red: 0.16, green: 0.19, blue: 0.24)))
                )
            if let tile {
                Text(tile.text)
                    .font(height >= 100 ? .title2.weight(.semibold) : .title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 14)
                    .matchedGeometryEffect(id: tile.id, in: wordFlight)
            }
        }
        .frame(width: width, height: height)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture {
            withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                returnTile(from: index)
            }
        }
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(tile == nil ? "Empty box" : "Tap to put \(tile?.text ?? "the word") back")
    }

    private var tileBank: some View {
        FlowLayout(spacing: 10) {
            ForEach(puzzleTiles) { tile in
                let placed = placedIds.contains(tile.id)
                if placed {
                    puzzleChip(tile.text, placeholder: true)
                } else {
                    Button {
                        placeInNextBox(tile.id)
                    } label: {
                        puzzleChip(tile.text, placeholder: false)
                            .matchedGeometryEffect(id: tile.id, in: wordFlight)
                    }
                    .buttonStyle(.plain)
                    .disabled(checked && wasCorrect)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }

    private func puzzleChip(_ text: String, placeholder: Bool) -> some View {
        Text(text)
            .font(isAlphabetStage ? .subheadline.weight(.semibold) : .body.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.6)
            .padding(.horizontal, 14)
            .padding(.vertical, 10)
            .opacity(placeholder ? 0 : 1)
            .background(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(placeholder ? Color.white.opacity(0.08) : Color(red: 0.16, green: 0.19, blue: 0.24))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(placeholder ? Color.clear : Color.white.opacity(0.16), lineWidth: 2)
            )
            .foregroundStyle(.white)
            .shadow(color: placeholder ? .clear : Color.black.opacity(0.35), radius: 0, y: 3)
    }

    private func matchBoard(_ item: DrillItem) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                Text(isAlphabetStage ? "Match the letters" : profile.text(.matchWords))
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer(minLength: 8)
                hintNoteButton
            }
            Text(profile.text(.drawLinesHint))
                .font(.subheadline)
                .foregroundStyle(GameTheme.muted)
            MatchLinesBoard(
                pairs: item.pairs,
                rightItems: $matchRights,
                courseName: isAlphabetStage ? learningLanguageName : course.name,
                englishLabel: isAlphabetStage ? nativeLanguageName : profile.text(.englishLabel),
                checked: checked,
                connections: $connections
            )
            Spacer(minLength: 8)
            if checked {
                feedbackBanner
            }
            puzzleActions(item)
        }
        .padding(20)
    }

    private func legacyBoard(_ item: DrillItem) -> some View {
        VStack(spacing: 16) {
            promptBlock(item)
            if item.kind == .compare {
                hintRecallRow
            }
            exerciseBody(item)
            Spacer(minLength: 8)
            if checked {
                feedbackBanner
            }
            puzzleActions(item)
        }
        .padding(20)
    }

    private func sentenceRuleBoard(_ item: DrillItem) -> some View {
        let rule = SentenceRuleCatalog.rule(
            courseId: course.id,
            week: week,
            sentence: item.speakText.isEmpty ? item.answer : item.speakText,
            uiLanguage: profile.uiLanguageCode
        )
        return VStack(alignment: .leading, spacing: 16) {
            Text(rule.title)
                .font(.caption.bold())
                .foregroundStyle(GameTheme.muted)
            Text("How to make the sentence")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            hintRecallRow
            VStack(alignment: .leading, spacing: 10) {
                Text("Rule")
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.gold)
                Text(rule.rule)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.white)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(16)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(GameTheme.card)
            .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))

            HStack(spacing: 8) {
                ForEach(rule.pattern, id: \.self) { part in
                    Text(part)
                        .font(.caption.bold())
                        .foregroundStyle(Color(red: 0.07, green: 0.09, blue: 0.12))
                        .padding(.horizontal, 10)
                        .padding(.vertical, 7)
                        .background(GameTheme.path)
                        .clipShape(Capsule())
                }
            }

            Button {
                voice.speak(rule.example, courseId: course.id)
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title3)
                        .foregroundStyle(.white)
                        .frame(width: 44, height: 44)
                        .background(GameTheme.path)
                        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    VStack(alignment: .leading, spacing: 4) {
                        Text(rule.example)
                            .font(.title3.bold())
                            .foregroundStyle(.white)
                            .minimumScaleFactor(0.7)
                        Text(rule.english)
                            .font(.subheadline.weight(.semibold))
                            .foregroundStyle(GameTheme.muted)
                    }
                    Spacer(minLength: 0)
                }
            }
            .buttonStyle(.plain)

            Spacer(minLength: 8)
            PuzzleCheckButton(
                title: profile.text(.continueButton),
                enabled: true,
                fill: GameTheme.path
            ) {
                showingSentenceRule = false
                questionPop = false
                withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                    questionPop = true
                }
                presentHint(for: item)
            }
        }
        .padding(20)
    }

    private var hintRecallRow: some View {
        HStack {
            hintNoteButton
            Spacer(minLength: 0)
        }
    }

    @ViewBuilder
    private var hintNoteButton: some View {
        if hintNote != nil, !hintShown, !(testRecordId?.hasPrefix("module-") ?? false) {
            Button(action: replayHint) {
                Image(systemName: "note.text")
                    .font(.title3.weight(.bold))
                    .foregroundStyle(Color(red: 0.24, green: 0.18, blue: 0.06))
                    .frame(width: 44, height: 44)
                    .background(Color(red: 1.0, green: 0.93, blue: 0.52))
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .shadow(color: .black.opacity(0.22), radius: 4, y: 2)
            }
            .buttonStyle(.plain)
            .accessibilityLabel("Show sticky note")
            .transition(.scale.combined(with: .opacity))
        }
    }

    private func speakBoard(_ item: DrillItem) -> some View {
        VStack(spacing: 18) {
            Text(isAlphabetStage ? "Say the letter name" : profile.text(.sayTheseWords))
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                if speech.isRecording {
                    speakArmed = false
                    speech.stop()
                }
                voice.speak(item.speakText.isEmpty ? item.prompt : item.speakText, courseId: course.id)
                Task { await beginSpeakingCapture() }
            } label: {
                HStack(spacing: 14) {
                    Image(systemName: "speaker.wave.2.fill")
                        .font(.title)
                        .foregroundStyle(.white)
                        .frame(width: 56, height: 56)
                        .background(GameTheme.path)
                        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                    Text(item.prompt)
                        .font(.largeTitle.bold())
                        .foregroundStyle(.white)
                        .minimumScaleFactor(0.6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                }
            }
            .buttonStyle(.plain)
            HStack(alignment: .center, spacing: 12) {
                Text(item.hint)
                    .font(.subheadline)
                    .foregroundStyle(GameTheme.muted)
                    .frame(maxWidth: .infinity, alignment: .leading)
                hintNoteButton
            }
            speakBody(item)
            Spacer(minLength: 8)
            if checked {
                feedbackBanner
            }
            if checked {
                puzzleActions(item)
            }
        }
        .padding(20)
    }

    private func writeBoard(_ item: DrillItem) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(alignment: .center, spacing: 12) {
                Text(profile.text(.writeTheAnswer))
                    .font(.title2.bold())
                    .foregroundStyle(.white)
                Spacer(minLength: 8)
                hintNoteButton
            }
            promptBlock(item)
            TextField(profile.text(.writeHere), text: $typed, axis: .vertical)
                .textInputAutocapitalization(.sentences)
                .padding()
                .background(GameTheme.card)
                .foregroundStyle(GameTheme.text)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .disabled(checked)
            Spacer(minLength: 8)
            if checked {
                feedbackBanner
            }
            puzzleActions(item)
        }
        .padding(20)
    }

    private func puzzleActions(_ item: DrillItem) -> some View {
        VStack(spacing: 10) {
            if checked && !wasCorrect {
                Button(profile.text(.tryAgain)) {
                    checked = false
                    wasCorrect = false
                    shakeWrong = false
                    if item.kind == .speak {
                        speech.reset()
                        speakScore = nil
                        speakArmed = false
                        Task { await beginSpeakingCapture() }
                    }
                }
                .font(.headline.weight(.semibold))
                .frame(maxWidth: .infinity)
                .padding(.vertical, 14)
                .background(Color.white.opacity(0.08))
                .foregroundStyle(.white)
                .overlay(
                    RoundedRectangle(cornerRadius: 16, style: .continuous)
                        .stroke(Color.white.opacity(0.14), lineWidth: 1)
                )
                .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            PuzzleCheckButton(
                title: checked ? profile.text(.continueButton) : profile.text(.checkPuzzle),
                enabled: canCheck || checked,
                fill: GameTheme.path
            ) {
                if checked {
                    advance()
                } else {
                    check(item)
                }
            }
        }
    }

    private func promptBlock(_ item: DrillItem) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(item.hint)
                .font(.caption.bold())
                .foregroundStyle(GameTheme.muted)
            Text(item.prompt)
                .font(.title2.bold())
                .foregroundStyle(GameTheme.text)
                .frame(maxWidth: .infinity, alignment: .leading)
            if (item.kind == .typeListen || item.kind == .speak) && !item.speakText.isEmpty {
                Button {
                    voice.speak(item.speakText, courseId: course.id)
                } label: {
                    Label(profile.text(.playAIVoice), systemImage: "speaker.wave.2.fill")
                        .font(.subheadline.bold())
                        .foregroundStyle(GameTheme.gem)
                }
            }
        }
    }

    @ViewBuilder
    private func exerciseBody(_ item: DrillItem) -> some View {
        switch item.kind {
        case .speak:
            speakBody(item)
        case .matchPairs:
            matchBody(item)
        case .compare:
            compareBody(item)
        case .typeListen:
            TextField(profile.text(.writeHere), text: $typed, axis: .vertical)
                .textInputAutocapitalization(.sentences)
                .padding()
                .background(GameTheme.card)
                .foregroundStyle(GameTheme.text)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                .disabled(checked)
        default:
            EmptyView()
        }
    }

    private func optionBackground(_ option: String) -> Color {
        guard checked, let current else { return GameTheme.card }
        if LessonPathBuilder.answersMatch(option, current.answer) { return GameTheme.path.opacity(0.28) }
        if option == selected { return GameTheme.heart.opacity(0.28) }
        return GameTheme.card
    }

    private func speakBody(_ item: DrillItem) -> some View {
        VStack(spacing: 14) {
            Text(speech.transcript.isEmpty ? profile.text(.speakNow) : speech.transcript)
                .font(.body)
                .foregroundStyle(speech.transcript.isEmpty ? GameTheme.muted : GameTheme.text)
                .frame(maxWidth: .infinity, minHeight: 72, alignment: .topLeading)
                .padding()
                .background(GameTheme.card)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            if !checked {
                Button {
                    Task { await toggleSpeak() }
                } label: {
                    Label(speech.isRecording ? profile.text(.tapToStop) : profile.text(.tapToSpeak), systemImage: speech.isRecording ? "stop.circle.fill" : "mic.fill")
                        .font(.headline)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(speech.isRecording ? GameTheme.heart : GameTheme.path)
                        .foregroundStyle(.white)
                        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                }
            }
            if let speakScore, checked {
                Text("\(profile.text(.accuracy)): \(speakScore)%")
                    .foregroundStyle(GameTheme.gold)
            }
        }
    }

    private func matchBody(_ item: DrillItem) -> some View {
        MatchLinesBoard(
            pairs: item.pairs,
            rightItems: $matchRights,
            courseName: course.name,
            englishLabel: profile.text(.englishLabel),
            checked: checked,
            connections: $connections
        )
    }

    private func compareBody(_ item: DrillItem) -> some View {
        VStack(spacing: 12) {
            compareCard(item.compareLeft)
            Text(profile.text(.orCompare))
                .font(.caption.bold())
                .foregroundStyle(GameTheme.muted)
            compareCard(item.compareRight)
        }
    }

    private func compareCard(_ sentence: String) -> some View {
        Button {
            guard !checked else { return }
            selected = sentence
        } label: {
            Text(sentence)
                .font(.body.weight(.semibold))
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding()
                .background(optionBackground(sentence))
                .foregroundStyle(GameTheme.text)
                .overlay(
                    RoundedRectangle(cornerRadius: 14, style: .continuous)
                        .stroke(selected == sentence ? GameTheme.path : GameTheme.stroke, lineWidth: 2)
                )
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
    }

    private var feedbackBanner: some View {
        let accent = wasCorrect ? GameTheme.path : GameTheme.heart
        return VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .center, spacing: 12) {
                ZStack {
                    Circle()
                        .fill(accent.opacity(0.18))
                    Image(systemName: wasCorrect ? "checkmark" : "xmark")
                        .font(.subheadline.weight(.bold))
                        .foregroundStyle(accent)
                }
                .frame(width: 34, height: 34)

                VStack(alignment: .leading, spacing: 2) {
                    Text(wasCorrect ? profile.text(.answerRightTitle) : profile.text(.answerWrongTitle))
                        .font(.title3.weight(.semibold))
                        .foregroundStyle(.white)
                    if wasCorrect, let current, !current.answer.isEmpty {
                        Text(current.answer)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.72))
                            .lineLimit(2)
                    }
                }
                Spacer(minLength: 0)
            }

            if let current, !wasCorrect, !current.answer.isEmpty {
                VStack(alignment: .leading, spacing: 8) {
                    Text(profile.text(.correctAnswerLabel))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(accent)
                        .textCase(.uppercase)
                        .tracking(0.7)
                    HStack(alignment: .center, spacing: 10) {
                        Text(current.answer)
                            .font(.title3.weight(.semibold))
                            .foregroundStyle(.white)
                            .fixedSize(horizontal: false, vertical: true)
                        Spacer(minLength: 8)
                        Button {
                            speakReviewedAnswer(current)
                        } label: {
                            Image(systemName: "speaker.wave.2.fill")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.white)
                                .frame(width: 36, height: 36)
                                .background(accent.opacity(0.22))
                                .clipShape(Circle())
                        }
                        .buttonStyle(.plain)
                        .accessibilityLabel(profile.text(.playAIVoice))
                    }
                    if let support = feedbackSupport(for: current) {
                        Text(support)
                            .font(.subheadline)
                            .foregroundStyle(.white.opacity(0.7))
                            .fixedSize(horizontal: false, vertical: true)
                    }
                }
                .padding(12)
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.white.opacity(0.05))
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            } else if let current, let support = feedbackSupport(for: current) {
                Text(support)
                    .font(.subheadline)
                    .foregroundStyle(.white.opacity(0.7))
                    .fixedSize(horizontal: false, vertical: true)
            }

            if let speakScore, current?.kind == .speak {
                Text("\(profile.text(.accuracy)): \(speakScore)%")
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(GameTheme.gold)
            }
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .fill(Color(red: 0.11, green: 0.13, blue: 0.17))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .stroke(accent.opacity(0.42), lineWidth: 1)
        )
        .overlay(alignment: .leading) {
            Capsule()
                .fill(accent)
                .frame(width: 4)
                .padding(.vertical, 16)
                .padding(.leading, 8)
        }
        .offset(x: shakeWrong ? 6 : 0)
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }

    private func feedbackSupport(for item: DrillItem) -> String? {
        switch item.kind {
        case .wordBank, .selectWord, .fillBlank, .typeListen, .speak:
            let meaning = item.prompt.trimmingCharacters(in: .whitespacesAndNewlines)
            if !meaning.isEmpty, meaning.localizedCaseInsensitiveCompare(item.answer) != .orderedSame {
                return "\(profile.text(.meaningLabel)): \(meaning)"
            }
        case .selectMeaning, .listenSelect:
            let source = (item.speakText.isEmpty ? item.prompt : item.speakText)
                .trimmingCharacters(in: .whitespacesAndNewlines)
            if !source.isEmpty, source.localizedCaseInsensitiveCompare(item.answer) != .orderedSame {
                return "\(course.name): \(source)"
            }
        case .matchPairs, .compare:
            break
        }
        return cleanedExplanation(item)
    }

    private func cleanedExplanation(_ item: DrillItem) -> String? {
        let explanation = item.explanation.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !explanation.isEmpty else { return nil }
        if explanation.contains("→") || explanation.contains(" = ") { return nil }
        if explanation.localizedCaseInsensitiveCompare(item.answer) == .orderedSame { return nil }
        if explanation.localizedCaseInsensitiveCompare(item.prompt) == .orderedSame { return nil }
        return explanation
    }

    private func speakReviewedAnswer(_ item: DrillItem) {
        let englishAnswer = course.id == "ielts_english" || item.kind == .selectMeaning || item.kind == .listenSelect
        voice.speak(item.answer, courseId: englishAnswer ? "ielts_english" : course.id)
    }

    private func shuffledRights(_ pairs: [MatchPair]) -> [String] {
        var rights = pairs.map(\.right).shuffled()
        if pairs.count > 1, zip(pairs, rights).allSatisfy({ $0.right == $1 }) {
            rights.swapAt(0, 1)
        }
        return rights
    }

    private var testIntroView: some View {
        VStack(spacing: 18) {
            Spacer()
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 54, weight: .bold))
                .foregroundStyle(Color(red: 0.98, green: 0.72, blue: 0.22))
            Text(testIntroTitle ?? (isSkillTest ? "3-lesson test" : "Lesson test"))
                .font(.system(size: 32, weight: .heavy, design: .rounded))
                .foregroundStyle(.white)
                .multilineTextAlignment(.center)
            Text(testIntroDetail ?? (isSkillTest ? "This test checks the last 3 lessons. Listen, speak, write, and choose." : "The lesson is done. This test checks listening, speaking, writing, and choosing."))
                .font(.body)
                .foregroundStyle(Color.white.opacity(0.78))
                .multilineTextAlignment(.center)
                .padding(.horizontal, 28)
            Text("Marks are out of 100")
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(Color(red: 0.98, green: 0.78, blue: 0.28))
            Spacer()
            Button {
                startSkillTest()
            } label: {
                Text("Start test")
                    .font(.headline.bold())
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 16)
                    .background(GameTheme.path)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
            }
            .padding(.horizontal, 22)
            .padding(.bottom, 28)
        }
    }

    private var resultsView: some View {
        let percent = drills.isEmpty ? 0 : Int((Double(correctCount) / Double(drills.count) * 100).rounded())
        let gainedXP = awardsLessonCredit ? GameStore.lessonXP + (percent == 100 ? GameStore.perfectBonus : 0) : 0
        let marks = SkillTestCatalog.marks(correct: correctCount, total: drills.count)
        return StageCelebrationView(
            scoreText: "\(correctCount)/\(drills.count)",
            xpText: "+\(gainedXP) XP",
            gemText: lessonGemReward > 0 ? "+\(lessonGemReward) gems" : nil,
            marksText: (inSkillTest || isSkillTest || testRecordId != nil) ? "Marks \(marks)/100 · \(marks >= ModuleExamCatalog.passMark ? "Pass" : "Keep practising")" : nil,
            celebrationTitle: celebrationTitle,
            streak: gameStore.streak,
            streakIncreased: gameStore.streak > streakBefore || (streakBefore == 0 && gameStore.streak > 0),
            showChest: stageChestDue,
            chestReward: stagePrize?.reward ?? 5,
            playsCompanionVideo: stagePrize?.playsCompanionVideo ?? false,
            outOfHearts: awardsLessonCredit && !gameStore.canAffordQuestion && correctCount < drills.count,
            onChestOpened: {
                guard !chestAwarded else { return }
                chestAwarded = true
                if let prize = stagePrize {
                    if !gameStore.isPrizeClaimed(prize.id) {
                        _ = gameStore.claimPrize(prize.id, reward: prize.reward)
                    }
                } else {
                    gameStore.openLessonChest()
                }
            },
            onFinished: {
                onSessionFinished?(correctCount, drills.count)
                dismiss()
            }
        )
    }

    private var placedTiles: [PuzzleTile] {
        placedIds.compactMap { id in puzzleTiles.first { $0.id == id } }
    }

    private var stagePrize: PathPrize? {
        PathPrizeCatalog.prize(for: course, unitIndex: node.unitIndex)
    }

    private var canCheck: Bool {
        guard let current else { return false }
        switch current.kind {
        case .selectMeaning, .selectWord, .listenSelect, .fillBlank:
            return slots.contains { $0 != nil }
        case .wordBank:
            return !slots.isEmpty && slots.allSatisfy { $0 != nil }
        case .compare:
            return selected != nil
        case .speak:
            return !speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || speakScore != nil
        case .matchPairs:
            return !current.pairs.isEmpty && matchRights.count == current.pairs.count
        case .typeListen:
            return !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private var isAlphabetStage: Bool {
        CourseStartCatalog.band(unitIndex: node.unitIndex, ageBand: profile.ageBand) == .alphabet
    }

    private var nativeLanguageName: String {
        RegionalLanguage.matching(code: profile.uiLanguageCode).name
    }

    private var learningLanguageName: String {
        RegionalLanguage.matching(code: CourseStartCatalog.languageCode(forCourseId: course.id)).name
    }

    private func alphabetPromptLanguage(_ item: DrillItem) -> String {
        item.hint == "native-letter" ? nativeLanguageName : learningLanguageName
    }

    private func alphabetChoiceLanguage(_ item: DrillItem) -> String {
        switch item.hint {
        case "native-letter":
            return learningLanguageName
        default:
            return nativeLanguageName
        }
    }

    private var placeHint: String {
        isAlphabetStage
            ? "Tap a letter to place it. Tap a filled box to remove it."
            : profile.text(.placeWordHint)
    }

    private func puzzleTitle(_ item: DrillItem) -> String {
        if isAlphabetStage {
            switch item.hint {
            case "native-letter":
                return "Choose the \(learningLanguageName) letter"
            case "learning-letter":
                return "Choose the \(nativeLanguageName) letter"
            default:
                break
            }
            switch item.kind {
            case .listenSelect, .selectMeaning: return "Choose the matching letter"
            default: break
            }
        }
        if item.kind == .listenSelect, item.prompt != item.speakText {
            return item.hint
        }
        switch item.kind {
        case .selectMeaning, .listenSelect:
            return profile.text(.whatDoesThisMean)
        case .selectWord:
            return profile.text(.selectMatchingWord)
        case .wordBank:
            return "\(profile.text(.writeThisIn)) \(course.name)"
        case .fillBlank:
            return profile.text(.fillBlankTitle)
        default:
            return item.hint
        }
    }

    private func bubbleText(_ item: DrillItem) -> String {
        if isAlphabetStage { return item.prompt }
        switch item.kind {
        case .listenSelect:
            if item.prompt != item.speakText { return item.prompt }
            return item.speakText.isEmpty ? item.prompt : item.speakText
        case .selectMeaning:
            return item.speakText.isEmpty ? item.prompt : item.speakText
        case .selectWord, .wordBank:
            return item.prompt
        case .fillBlank:
            return item.prompt
        default:
            return item.prompt
        }
    }

    private func promptSpeech(_ item: DrillItem) -> (text: String, courseId: String) {
        if item.kind == .listenSelect {
            let spoken = item.speakText.isEmpty ? item.prompt : item.speakText
            return (spoken, course.id)
        }
        let text = bubbleText(item)
        if isAlphabetStage {
            // The speaker always teaches the learning language, even when the prompt shows the main-language letter.
            let spoken = item.speakText.isEmpty ? text : item.speakText
            return (spoken, course.id)
        }
        return (text, promptUsesEnglish(item) ? "ielts_english" : course.id)
    }

    private func promptUsesEnglish(_ item: DrillItem) -> Bool {
        if course.id == "ielts_english" { return true }
        switch item.kind {
        case .selectWord, .wordBank:
            return true
        default:
            return false
        }
    }

    private func start() async {
        speech.configure(courseId: course.id)
        voice.preparePlayback()
        streakBefore = gameStore.streak
        if awardsLessonCredit && !gameStore.canAffordQuestion {
            finished = true
            loadingDrills = false
            return
        }
        loadingDrills = true
        if let customDrills {
            drills = customDrills
        } else {
            drills = await LessonWordGenerator.drills(
                for: node,
                week: week,
                course: course,
                recentPercent: gameStore.recentPercent(courseId: course.id)
            )
        }
        loadingDrills = false
        if isSkillTest {
            awaitingTestStart = true
        } else {
            prepareCurrent()
        }
    }

    private func startSkillTest() {
        awaitingTestStart = false
        inSkillTest = true
        if !lessonTestDrills.isEmpty {
            drills = lessonTestDrills
        }
        index = 0
        correctCount = 0
        prepareCurrent()
    }

    private func prepareCurrent() {
        questionPop = false
        selected = nil
        typed = ""
        connections = [:]
        checked = false
        wasCorrect = false
        speakScore = nil
        speakArmed = false
        speakSettleToken += 1
        speech.reset()
        matchRights = shuffledRights(current?.pairs ?? [])
        showingSentenceRule = current?.kind == .compare
        if let current {
            switch current.kind {
            case .wordBank:
                puzzleTiles = current.tiles.map { PuzzleTile(text: $0) }
                let answerCount = LessonPathBuilder.boxCount(
                    for: current.answer,
                    course: course,
                    week: week,
                    unitIndex: node.unitIndex
                )
                slots = Array(repeating: nil, count: max(answerCount, 1))
            case .selectMeaning, .selectWord, .listenSelect, .fillBlank:
                puzzleTiles = current.options.map { PuzzleTile(text: $0) }
                slots = [nil]
            default:
                puzzleTiles = []
                slots = [nil]
            }
            if current.kind == .compare {
                let sentence = current.speakText.isEmpty ? current.answer : current.speakText
                if !sentence.isEmpty {
                    voice.speak(sentence, courseId: course.id)
                }
            } else {
                let spoken = promptSpeech(current)
                if !spoken.text.isEmpty, current.kind != .matchPairs {
                    voice.speak(spoken.text, courseId: spoken.courseId)
                }
            }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                questionPop = true
            }
            presentHint(for: current)
            if current.kind == .speak {
                Task { await beginSpeakingCapture() }
            }
        } else {
            puzzleTiles = []
            hintShown = false
            hintNote = nil
        }
    }

    private func presentHint(for item: DrillItem) {
        hintToken += 1
        hintShown = false
        hintLeaving = false
        guard let hint = wordHint(for: item) else {
            hintNote = nil
            return
        }
        hintNote = hint
        hintShown = false
    }

    private func dismissHint() {
        guard hintShown, !hintLeaving else { return }
        withAnimation(.easeIn(duration: 0.42)) {
            hintLeaving = true
        }
        let token = hintToken
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 420_000_000)
            guard token == hintToken else { return }
            hintShown = false
            hintLeaving = false
        }
    }

    private func replayHint() {
        guard hintNote != nil, !hintShown, !(testRecordId?.hasPrefix("module-") ?? false) else { return }
        hintToken += 1
        let token = hintToken
        hintLeaving = false
        withAnimation(.spring(response: 0.48, dampingFraction: 0.72)) {
            hintShown = true
        }
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 3_400_000_000)
            guard token == hintToken else { return }
            dismissHint()
        }
    }

    private func wordHint(for item: DrillItem) -> WordHint? {
        let language = WordHintCatalog.explanationLanguage(
            nativeLanguage: profile.uiLanguageCode,
            learningCourseId: course.id
        )
        if isAlphabetStage {
            if item.kind == .matchPairs {
                let pairs = item.pairs.map { "\($0.left) = \($0.right)" }.joined(separator: "\n")
                return WordHint(
                    word: learningLanguageName,
                    synonym: pairs,
                    sentence: "",
                    sentenceMeaning: pairs,
                    language: language,
                    isRule: true
                )
            }
            let gloss = WordHintCatalog.hint(
                learningText: item.prompt,
                englishMeaning: item.answer == item.prompt ? item.explanation : item.answer,
                week: week,
                nativeLanguage: profile.uiLanguageCode,
                learningCourseId: course.id
            )
            return WordHint(
                word: item.prompt,
                synonym: gloss?.synonym ?? item.answer,
                sentence: gloss?.sentence ?? "",
                sentenceMeaning: gloss?.sentenceMeaning ?? "",
                language: language,
                isRule: false
            )
        }
        let learning: String
        let meaning: String
        switch item.kind {
        case .selectMeaning, .listenSelect:
            learning = item.speakText.isEmpty ? item.prompt : item.speakText
            meaning = item.answer
        case .selectWord, .wordBank, .fillBlank, .typeListen, .speak:
            learning = item.answer
            meaning = item.prompt
        case .matchPairs:
            let pairs = item.pairs.map { pair in
                let gloss = WordHintCatalog.hint(
                    learningText: pair.left,
                    englishMeaning: pair.right,
                    week: week,
                    nativeLanguage: profile.uiLanguageCode,
                    learningCourseId: course.id
                )?.synonym ?? pair.right
                return "\(pair.left) = \(gloss)"
            }.joined(separator: "\n")
            return WordHint(
                word: course.name,
                synonym: pairs,
                sentence: "",
                sentenceMeaning: pairs,
                language: language,
                isRule: true
            )
        case .compare:
            return SentenceRuleCatalog.hint(
                courseId: course.id,
                week: week,
                sentence: item.speakText.isEmpty ? item.answer : item.speakText,
                uiLanguage: profile.uiLanguageCode
            )
        }
        return WordHintCatalog.hint(
            learningText: learning,
            englishMeaning: meaning,
            week: week,
            nativeLanguage: profile.uiLanguageCode,
            learningCourseId: course.id
        )
    }

    private func stickyHint(_ hint: WordHint) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(hint.word)
                .font(.headline.bold())
            if hint.isRule {
                Text(hint.synonym)
                    .font(.subheadline.weight(.semibold))
                    .fixedSize(horizontal: false, vertical: true)
                if !hint.sentence.isEmpty, hint.sentence != hint.synonym {
                    Text(hint.sentence)
                        .font(.title3.bold())
                        .fixedSize(horizontal: false, vertical: true)
                }
            } else {
                Text("\(WordHintCatalog.meansLabel(language: hint.language)): \(hint.synonym)")
                    .font(.title3.bold())
                Text(hint.sentence)
                    .font(.subheadline.weight(.semibold))
            }
        }
        .foregroundStyle(Color(red: 0.24, green: 0.18, blue: 0.06))
        .padding(16)
        .frame(maxWidth: hint.isRule ? 320 : 280, alignment: .leading)
        .background(
            RoundedRectangle(cornerRadius: 6, style: .continuous)
                .fill(Color(red: 1.0, green: 0.93, blue: 0.52))
                .shadow(color: .black.opacity(0.28), radius: 10, y: 6)
        )
        .overlay(alignment: .top) {
            Capsule()
                .fill(Color.white.opacity(0.55))
                .frame(width: 54, height: 10)
                .offset(y: -5)
        }
        .rotationEffect(.degrees(hintLeaving ? 16 : -4))
        .scaleEffect(hintLeaving ? 0.72 : 1)
        .offset(x: hintLeaving ? 90 : 0, y: hintLeaving ? -70 : 0)
        .opacity(hintLeaving ? 0 : 1)
        .onTapGesture { dismissHint() }
        .accessibilityAddTraits(.isButton)
    }

    private func check(_ item: DrillItem) {
        let correct: Bool
        switch item.kind {
        case .selectMeaning, .selectWord, .listenSelect, .fillBlank:
            let choice = placedTiles.first?.text ?? selected ?? ""
            selected = choice
            correct = LessonPathBuilder.answersMatch(choice, item.answer)
        case .wordBank:
            let joined = placedTiles.map(\.text).joined(separator: GrammarCoach.languageCode(forCourseId: course.id) == "ja" ? "" : " ")
            correct = LessonPathBuilder.answersMatch(joined, item.answer)
        case .compare:
            correct = selected.map { LessonPathBuilder.answersMatch($0, item.answer) } ?? false
        case .speak:
            let score = speech.score(against: item.answer, accepted: speakingTargets(for: item))
            speakScore = score
            correct = score >= 70
            gameStore.recordSpeakingTurn()
        case .matchPairs:
            correct = zip(item.pairs, matchRights).allSatisfy { $0.right == $1 } && matchRights.count == item.pairs.count
        case .typeListen:
            correct = LessonPathBuilder.answersMatch(typed, item.answer)
        }
        wasCorrect = correct
        checked = true
        voice.stop()
        if awardsLessonCredit {
            gameStore.spendQuestionGems(correct: correct)
        }
        if correct {
            correctCount += 1
            showCorrectBurst = true
            AnswerSoundPlayer.shared.playCorrect {
                voice.speak(item.speakText.isEmpty ? item.answer : item.speakText, courseId: course.id)
            }
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.15) {
                showCorrectBurst = false
            }
        } else {
            AnswerSoundPlayer.shared.playWrong()
            shakeWrong = true
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.08) { shakeWrong = false }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.16) { shakeWrong = true }
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) { shakeWrong = false }
        }
    }

    private func advance() {
        AnswerSoundPlayer.shared.stop()
        voice.stop()
        if awardsLessonCredit && !gameStore.canAffordQuestion {
            finished = true
            return
        }
        showCorrectBurst = false
        questionPop = false
        if index + 1 >= drills.count {
            if !inSkillTest && !isSkillTest && !lessonTestDrills.isEmpty {
                awaitingTestStart = true
                return
            }
            if awardsLessonCredit {
                let cityIds = cityNodeIds.isEmpty ? [node.id] : cityNodeIds
                let alreadyCleared = cityIds.allSatisfy { gameStore.isLessonCompleted(courseId: course.id, nodeId: $0) }
                lessonGemReward = alreadyCleared ? 0 : GameStore.lessonGemReward
                let practice = PracticePathCatalog.practice(forWeek: week.week)
                let levelFinished = practice.map { PracticePathCatalog.isLastPracticeOfLevel($0) } ?? false
                stageChestDue = !alreadyCleared && levelFinished && (node.kind == .checkpoint || !cityNodeIds.isEmpty)
                if let testRecordId {
                    gameStore.recordTest(courseId: course.id, testId: testRecordId, correct: correctCount, total: drills.count)
                }
                if cityNodeIds.isEmpty {
                    let marks = SkillTestCatalog.marks(correct: correctCount, total: drills.count)
                    let moduleFailed = node.id.hasPrefix("module-") && marks < ModuleExamCatalog.passMark
                    if !moduleFailed {
                        gameStore.completeLesson(courseId: course.id, nodeId: node.id, correct: correctCount, total: drills.count)
                    }
                } else {
                    gameStore.completeCity(
                        courseId: course.id,
                        nodeIds: cityNodeIds,
                        scoredNodeId: node.id,
                        correct: correctCount,
                        total: drills.count
                    )
                }
                let percent = drills.isEmpty ? 0 : Int((Double(correctCount) / Double(drills.count) * 100).rounded())
                progressStore.recordSkillScore(languageId: course.id, week: week.week, skill: .quiz, percent: percent, course: course)
            } else {
                gameStore.restorePracticeGems()
                if onSessionFinished != nil {
                    onSessionFinished?(correctCount, drills.count)
                    dismiss()
                    return
                }
            }
            finished = true
        } else {
            index += 1
            prepareCurrent()
        }
    }

    private func placeInNextBox(_ tileId: UUID) {
        guard !checked || !wasCorrect else { return }
        guard !placedIds.contains(tileId) else { return }
        guard let slot = slots.firstIndex(where: { $0 == nil }) else { return }
        withAnimation(.spring(response: 0.46, dampingFraction: 0.76)) {
            place(tileId, in: slot)
        }
    }

    private func place(_ tileId: UUID, in slot: Int) {
        guard slots.indices.contains(slot) else { return }
        for index in slots.indices where slots[index] == tileId {
            slots[index] = nil
        }
        if let existing = slots[slot], existing != tileId {
            slots[slot] = nil
        }
        slots[slot] = tileId
        unlockIfEditing()
        AnswerSoundPlayer.shared.playSelectClick()
    }

    private func returnTile(from index: Int) {
        guard !checked || !wasCorrect else { return }
        guard slots.indices.contains(index), slots[index] != nil else { return }
        slots[index] = nil
        unlockIfEditing()
    }

    private func clear(_ tileId: UUID) {
        for index in slots.indices where slots[index] == tileId {
            slots[index] = nil
        }
    }

    private func unlockIfEditing() {
        guard checked, !wasCorrect else { return }
        checked = false
        wasCorrect = false
        shakeWrong = false
    }

    private func toggleSpeak() async {
        if speech.isRecording {
            speech.stop()
            autoCheckSpeaking()
            return
        }
        await beginSpeakingCapture(waitForPrompt: false)
    }

    private func beginSpeakingCapture(waitForPrompt: Bool = true) async {
        guard current?.kind == .speak, !checked else { return }
        if waitForPrompt {
            let deadline = Date().addingTimeInterval(4)
            while voice.isSpeaking, Date() < deadline {
                try? await Task.sleep(nanoseconds: 120_000_000)
            }
            try? await Task.sleep(nanoseconds: 250_000_000)
        }
        guard current?.kind == .speak, !checked, !speech.isRecording else { return }
        let ok = await speech.requestPermissions()
        guard ok else {
            permissionDenied = true
            return
        }
        do {
            voice.stop()
            let expected = current?.speakText.isEmpty == false ? current?.speakText : current?.answer
            try speech.start(autoStopOnFinal: true, expected: expected)
            speakArmed = true
        } catch {
            permissionDenied = true
        }
    }

    private func scheduleSpeakSettle(_ transcript: String) {
        guard speakArmed, current?.kind == .speak, !checked, speech.isRecording else { return }
        let heard = transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !heard.isEmpty else { return }
        speakSettleToken += 1
        let token = speakSettleToken
        Task { @MainActor in
            try? await Task.sleep(nanoseconds: 1_400_000_000)
            guard token == speakSettleToken, speakArmed, !checked, speech.isRecording else { return }
            let latest = speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
            guard !latest.isEmpty else { return }
            speech.stop()
            autoCheckSpeaking()
        }
    }

    private func autoCheckSpeaking() {
        guard speakArmed, let current, current.kind == .speak, !checked else { return }
        let heard = speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !heard.isEmpty else { return }
        speakArmed = false
        speakSettleToken += 1
        speakScore = speech.score(against: current.answer, accepted: speakingTargets(for: current))
        check(current)
    }

    private func speakingTargets(for item: DrillItem) -> [String] {
        var targets = [item.answer, item.speakText, item.prompt, item.hint]
        if isAlphabetStage {
            targets.append(contentsOf: [item.answer, item.speakText].flatMap { value in
                value.split(whereSeparator: { !$0.isLetter }).map(String.init)
            })
        }
        return targets
    }
}

private struct PuzzleTile: Identifiable, Hashable {
    let id = UUID()
    let text: String
}

private struct DropBoxMetrics {
    let columns: Int
    let boxWidth: CGFloat
    let boxHeight: CGFloat
    let spacing: CGFloat

    init(width: CGFloat, count: Int) {
        let boxes = max(count, 1)
        let pad = width >= 700
        spacing = pad ? 16 : 12

        if boxes == 1 {
            columns = 1
            let maxWidth: CGFloat = pad ? 560 : 320
            let minWidth: CGFloat = pad ? 380 : 240
            boxWidth = min(max(width * 0.78, minWidth), maxWidth)
            boxHeight = pad ? 132 : 100
        } else if boxes == 2 {
            columns = 2
            let maxWidth: CGFloat = pad ? 300 : 168
            boxWidth = min(max((width - spacing) / 2, pad ? 220 : 132), maxWidth)
            boxHeight = pad ? 112 : 84
        } else {
            let minWidth: CGFloat = pad ? 150 : 108
            let fit = max(1, Int((width + spacing) / (minWidth + spacing)))
            columns = min(boxes, min(fit, pad ? 4 : 3))
            let maxWidth: CGFloat = pad ? 220 : 140
            boxWidth = min(max((width - spacing * CGFloat(columns - 1)) / CGFloat(columns), minWidth), maxWidth)
            boxHeight = pad ? 92 : 72
        }
    }
}

private struct FlowLayout: Layout {
    var spacing: CGFloat = 8

    func sizeThatFits(proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) -> CGSize {
        arrange(proposal: proposal, subviews: subviews).size
    }

    func placeSubviews(in bounds: CGRect, proposal: ProposedViewSize, subviews: Subviews, cache: inout ()) {
        let result = arrange(proposal: proposal, subviews: subviews)
        for (index, origin) in result.origins.enumerated() {
            subviews[index].place(
                at: CGPoint(x: bounds.minX + origin.x, y: bounds.minY + origin.y),
                proposal: .unspecified
            )
        }
    }

    private func arrange(proposal: ProposedViewSize, subviews: Subviews) -> (origins: [CGPoint], size: CGSize) {
        let maxWidth = proposal.width ?? .infinity
        var origins: [CGPoint] = []
        var x: CGFloat = 0
        var y: CGFloat = 0
        var rowHeight: CGFloat = 0
        var width: CGFloat = 0
        for subview in subviews {
            let size = subview.sizeThatFits(.unspecified)
            if x + size.width > maxWidth, x > 0 {
                x = 0
                y += rowHeight + spacing
                rowHeight = 0
            }
            origins.append(CGPoint(x: x, y: y))
            rowHeight = max(rowHeight, size.height)
            x += size.width + spacing
            width = max(width, x - spacing)
        }
        return (origins, CGSize(width: width, height: y + rowHeight))
    }
}
