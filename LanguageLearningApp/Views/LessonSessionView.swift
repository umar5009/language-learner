import SwiftUI

struct LessonSessionView: View {
    let course: LanguageCourse
    let week: CourseWeek
    let node: LessonNode
    var customDrills: [DrillItem]? = nil
    var awardsLessonCredit: Bool = true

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
    @State private var chargedCurrent = false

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
            } else if let current {
                ZStack {
                    VStack(spacing: 0) {
                        topBar
                            .padding(.horizontal, 18)
                            .padding(.top, 8)
                        Group {
                            if usesPuzzleBoard {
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
            ZStack(alignment: .topTrailing) {
                GemLifeChip(
                    imageName: PathPrizeCatalog.nextPrize(for: course, claimed: gameStore.claimedPrizes)?.imageName ?? "PrizeGemRuby",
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
                    AnswerSoundPlayer.shared.playHeartLoss()
                } else if newValue > oldValue {
                    gemDropText = "+\(newValue - oldValue)"
                    AnswerSoundPlayer.shared.playHeartGain()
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

            promptHeader(item)
                .padding(.horizontal, 20)
                .padding(.top, 18)

            dropBoxes
                .padding(.horizontal, 20)
                .padding(.top, 22)

            Text("Drag a word into a box. Tap a filled box to put the word back.")
                .font(.caption)
                .foregroundStyle(GameTheme.muted)
                .frame(maxWidth: .infinity)
                .padding(.horizontal, 20)
                .padding(.top, 10)

            Spacer(minLength: 12)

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
                .font(.largeTitle.bold())
                .foregroundStyle(.white)
                .minimumScaleFactor(0.6)
                .frame(maxWidth: .infinity, alignment: .leading)
        }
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
        return ZStack {
            RoundedRectangle(cornerRadius: 18, style: .continuous)
                .strokeBorder(style: StrokeStyle(lineWidth: 2.5, dash: tile == nil ? [8, 6] : []))
                .foregroundStyle(tile == nil ? Color.white.opacity(0.28) : Color.white.opacity(0.16))
                .background(
                    RoundedRectangle(cornerRadius: 18, style: .continuous)
                        .fill(tile == nil ? Color.white.opacity(0.03) : Color(red: 0.16, green: 0.19, blue: 0.24))
                )
            if let tile {
                Text(tile.text)
                    .font(height >= 100 ? .title2.weight(.semibold) : .title3.weight(.semibold))
                    .foregroundStyle(.white)
                    .minimumScaleFactor(0.6)
                    .padding(.horizontal, 14)
            }
        }
        .frame(width: width, height: height)
        .contentShape(RoundedRectangle(cornerRadius: 18, style: .continuous))
        .onTapGesture {
            returnTile(from: index)
        }
        .modifier(OptionalDragModifier(id: tileId, enabled: (!checked || !wasCorrect) && tileId != nil))
        .dropDestination(for: String.self) { items, _ in
            guard !checked || !wasCorrect, let raw = items.first, let id = UUID(uuidString: raw) else { return false }
            place(id, in: index)
            return true
        }
        .accessibilityAddTraits(.isButton)
        .accessibilityHint(tile == nil ? "Empty box" : "Tap to put \(tile?.text ?? "the word") back")
    }

    private var tileBank: some View {
        FlowLayout(spacing: 10) {
            ForEach(puzzleTiles) { tile in
                let placed = placedIds.contains(tile.id)
                puzzleChip(tile.text, placeholder: placed)
                    .onTapGesture {
                        guard placed else { return }
                        clear(tile.id)
                        unlockIfEditing()
                    }
                    .draggable(tile.id.uuidString) {
                        puzzleChip(tile.text, placeholder: false)
                    }
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
        .dropDestination(for: String.self) { items, _ in
            guard let raw = items.first, let id = UUID(uuidString: raw) else { return false }
            clear(id)
            unlockIfEditing()
            return true
        }
    }

    private func puzzleChip(_ text: String, placeholder: Bool) -> some View {
        Text(text)
            .font(.body.weight(.semibold))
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
            Text(profile.text(.matchWords))
                .font(.title2.bold())
                .foregroundStyle(.white)
            Text(profile.text(.drawLinesHint))
                .font(.subheadline)
                .foregroundStyle(GameTheme.muted)
            MatchLinesBoard(
                pairs: item.pairs,
                rightItems: matchRights,
                courseName: course.name,
                englishLabel: profile.text(.englishLabel),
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
            exerciseBody(item)
            Spacer(minLength: 8)
            if checked {
                feedbackBanner
            }
            puzzleActions(item)
        }
        .padding(20)
    }

    private func speakBoard(_ item: DrillItem) -> some View {
        VStack(spacing: 18) {
            Text("Say these words")
                .font(.title2.bold())
                .foregroundStyle(.white)
                .frame(maxWidth: .infinity, alignment: .leading)
            Button {
                voice.speak(item.speakText.isEmpty ? item.prompt : item.speakText, courseId: course.id)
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
            Text(item.hint)
                .font(.subheadline)
                .foregroundStyle(GameTheme.muted)
                .frame(maxWidth: .infinity, alignment: .leading)
            speakBody(item)
            Spacer(minLength: 8)
            if checked {
                feedbackBanner
            }
            puzzleActions(item)
        }
        .padding(20)
    }

    private func writeBoard(_ item: DrillItem) -> some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Write the answer")
                .font(.title2.bold())
                .foregroundStyle(.white)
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
                Button("TRY AGAIN") {
                    checked = false
                    wasCorrect = false
                    shakeWrong = false
                }
                .font(.headline)
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)
                .background(Color.white.opacity(0.1))
                .foregroundStyle(.white)
                .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            }
            PuzzleCheckButton(
                title: checked ? profile.text(.continueButton).uppercased() : profile.text(.checkPuzzle),
                enabled: canCheck || checked,
                fill: checked ? (wasCorrect ? GameTheme.path : GameTheme.heart) : GameTheme.path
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
            if item.kind == .typeListen || item.kind == .speak {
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
            if let speakScore {
                Text("\(profile.text(.accuracy)): \(speakScore)%")
                    .foregroundStyle(GameTheme.gold)
            }
        }
    }

    private func matchBody(_ item: DrillItem) -> some View {
        MatchLinesBoard(
            pairs: item.pairs,
            rightItems: matchRights,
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
        VStack(alignment: .leading, spacing: 6) {
            Text(wasCorrect ? profile.text(.correct) : profile.text(.incorrect))
                .font(.headline)
            if let current, !wasCorrect {
                Text("\(profile.text(.modelAnswer)): \(current.answer)")
                    .font(.subheadline)
            }
            if let current {
                Text(current.explanation)
                    .font(.caption)
                    .foregroundStyle(.white.opacity(0.9))
            }
        }
        .foregroundStyle(.white)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding()
        .background(wasCorrect ? GameTheme.pathDark : GameTheme.heart.opacity(0.85))
        .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        .scaleEffect(wasCorrect ? 1.02 : 1)
        .offset(x: shakeWrong ? 8 : 0)
        .animation(wasCorrect ? .spring(response: 0.32, dampingFraction: 0.55) : .default, value: checked)
    }

    private var resultsView: some View {
        let percent = drills.isEmpty ? 0 : Int((Double(correctCount) / Double(drills.count) * 100).rounded())
        let gainedXP = awardsLessonCredit ? GameStore.lessonXP + (percent == 100 ? GameStore.perfectBonus : 0) : 0
        return StageCelebrationView(
            scoreText: "\(correctCount)/\(drills.count)",
            xpText: "+\(gainedXP) XP",
            streak: gameStore.streak,
            streakIncreased: gameStore.streak > streakBefore || (streakBefore == 0 && gameStore.streak > 0),
            showChest: awardsLessonCredit && !drills.isEmpty && Double(correctCount) / Double(drills.count) >= 0.9,
            outOfHearts: awardsLessonCredit && !gameStore.canAffordQuestion && correctCount < drills.count,
            onChestOpened: {
                guard !chestAwarded else { return }
                chestAwarded = true
                gameStore.openLessonChest()
            },
            onFinished: { dismiss() }
        )
    }

    private var placedTiles: [PuzzleTile] {
        placedIds.compactMap { id in puzzleTiles.first { $0.id == id } }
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
            return connections.count == current.pairs.count
        case .typeListen:
            return !typed.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }

    private func puzzleTitle(_ item: DrillItem) -> String {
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
        switch item.kind {
        case .selectMeaning, .listenSelect:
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
        let text = bubbleText(item)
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
        prepareCurrent()
    }

    private func prepareCurrent() {
        questionPop = false
        selected = nil
        typed = ""
        connections = [:]
        checked = false
        wasCorrect = false
        chargedCurrent = false
        speakScore = nil
        speech.transcript = ""
        matchRights = (current?.pairs.map(\.right) ?? []).shuffled()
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
            let spoken = promptSpeech(current)
            if !spoken.text.isEmpty, current.kind != .matchPairs {
                voice.speak(spoken.text, courseId: spoken.courseId)
            }
            withAnimation(.spring(response: 0.42, dampingFraction: 0.78)) {
                questionPop = true
            }
        } else {
            puzzleTiles = []
        }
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
            let score = speech.score(against: item.answer)
            speakScore = score
            correct = score >= 70
            gameStore.recordSpeakingTurn()
        case .matchPairs:
            correct = item.pairs.allSatisfy { connections[$0.left] == $0.right }
        case .typeListen:
            correct = LessonPathBuilder.answersMatch(typed, item.answer)
        }
        wasCorrect = correct
        checked = true
        voice.stop()
        if awardsLessonCredit && !chargedCurrent {
            gameStore.spendQuestionGems()
            chargedCurrent = true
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
            if awardsLessonCredit {
                gameStore.completeLesson(courseId: course.id, nodeId: node.id, correct: correctCount, total: drills.count)
                let percent = drills.isEmpty ? 0 : Int((Double(correctCount) / Double(drills.count) * 100).rounded())
                progressStore.recordSkillScore(languageId: course.id, week: week.week, skill: .quiz, percent: percent, course: course)
            } else {
                gameStore.restorePracticeGems()
            }
            finished = true
        } else {
            index += 1
            prepareCurrent()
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
            speakScore = speech.score(against: current?.answer ?? "")
            return
        }
        let ok = await speech.requestPermissions()
        guard ok else {
            permissionDenied = true
            return
        }
        do {
            try speech.start(autoStopOnFinal: true)
        } catch {
            permissionDenied = true
        }
    }
}

private struct PuzzleTile: Identifiable, Hashable {
    let id = UUID()
    let text: String
}

private struct OptionalDragModifier: ViewModifier {
    let id: UUID?
    let enabled: Bool

    func body(content: Content) -> some View {
        if enabled, let id {
            content.draggable(id.uuidString)
        } else {
            content
        }
    }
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
