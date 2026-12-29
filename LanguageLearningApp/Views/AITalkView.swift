import SwiftUI

struct AITalkView: View {
    let course: LanguageCourse

    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var progressStore: ProgressStore
    @EnvironmentObject var gameStore: GameStore
    @StateObject private var tutor = GenerativeTutor()
    @ObservedObject private var voice = VoiceCoach.shared
    @StateObject private var speech = SpeechPracticeEngine()

    @State private var messages: [TalkMessage] = []
    @State private var draft = ""
    @State private var lastCorrection: TutorCorrection?
    @State private var started = false
    @State private var permissionDenied = false

    private var currentWeek: CourseWeek {
        let number = progressStore.currentWeekNumber(languageId: course.id, totalWeeks: course.weeks.count)
        return course.weeks.first { $0.week == number } ?? course.weeks[0]
    }

    var body: some View {
        NavigationStack {
            ZStack {
                OwlCanvasBackground()
                VStack(spacing: 0) {
                    header
                    ScrollViewReader { proxy in
                        ScrollView {
                            LazyVStack(alignment: .leading, spacing: 12) {
                                ForEach(messages) { message in
                                    bubble(message)
                                        .id(message.id)
                                }
                                if tutor.isThinking {
                                    Text(profile.text(.pleaseWait))
                                        .font(.caption)
                                        .foregroundStyle(GameTheme.ink.opacity(0.7))
                                }
                            }
                            .padding(16)
                        }
                        .background(OwlGlassSheet())
                        .onChange(of: messages.count) { _, _ in
                            if let last = messages.last {
                                withAnimation { proxy.scrollTo(last.id, anchor: .bottom) }
                            }
                        }
                    }
                    if let lastCorrection {
                        correctionCard(lastCorrection)
                    }
                    composer
                }
            }
            .navigationBarHidden(true)
            .onAppear {
                speech.configure(courseId: course.id)
                voice.preparePlayback()
            }
            .onDisappear {
                voice.stop()
                speech.stop()
            }
            .alert(profile.text(.permissionNeeded), isPresented: $permissionDenied) {
                Button(profile.text(.done), role: .cancel) {}
            } message: {
                Text(profile.text(.micPermission))
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(profile.text(.aiTalkTitle))
                .font(.largeTitle.bold())
                .foregroundStyle(GameTheme.ink)
            Text(profile.text(.aiTalkSubtitle))
                .font(.subheadline)
                .foregroundStyle(GameTheme.ink.opacity(0.7))
            HStack {
                Text("\(profile.text(.level)): \(currentWeek.level)")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 5)
                    .background(Color.white.opacity(0.42))
                    .foregroundStyle(GameTheme.ink)
                    .clipShape(Capsule())
                Text(tutor.modelAvailable ? profile.text(.onDeviceModel) : profile.text(.lessonTutor))
                    .font(.caption)
                    .foregroundStyle(GameTheme.ink.opacity(0.7))
                Spacer()
            }
            if !started {
                GamePrimaryButton(title: profile.text(.startConversation)) {
                    begin()
                }
            }
        }
        .padding(20)
    }

    private func bubble(_ message: TalkMessage) -> some View {
        HStack {
            if message.fromLearner { Spacer(minLength: 40) }
            VStack(alignment: message.fromLearner ? .trailing : .leading, spacing: 4) {
                Text(message.text)
                    .padding(12)
                    .background(Color.white.opacity(0.42))
                    .foregroundStyle(GameTheme.ink)
                    .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
                if !message.fromLearner {
                    Button {
                        voice.speak(message.text, courseId: course.id)
                    } label: {
                        Image(systemName: "speaker.wave.2.fill")
                            .font(.caption)
                            .foregroundStyle(GameTheme.gem)
                    }
                }
            }
            if !message.fromLearner { Spacer(minLength: 40) }
        }
    }

    private func correctionCard(_ correction: TutorCorrection) -> some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(correction.hadMistake ? profile.text(.instantCorrection) : profile.text(.niceSentence))
                .font(.caption.bold())
                .foregroundStyle(correction.hadMistake ? GameTheme.gold : GameTheme.path)
            if correction.hadMistake {
                Text(correction.original)
                    .strikethrough()
                    .foregroundStyle(GameTheme.ink.opacity(0.62))
                Text(correction.corrected)
                    .font(.body.bold())
                    .foregroundStyle(GameTheme.ink)
            }
            Text(correction.explanation)
                .font(.caption)
                .foregroundStyle(GameTheme.ink.opacity(0.68))
            Button {
                voice.speak(correction.corrected, courseId: course.id)
            } label: {
                Label(profile.text(.hearCorrection), systemImage: "ear")
                    .font(.caption.bold())
                    .foregroundStyle(GameTheme.gem)
            }
        }
        .padding(12)
        .frame(maxWidth: .infinity, alignment: .leading)
        .owlGlassCard(radius: 16)
        .padding(.horizontal, 12)
    }

    private var composer: some View {
        HStack(spacing: 8) {
            TextField(profile.text(.writeHere), text: $draft, axis: .vertical)
                .padding(10)
                .background(Color.white.opacity(0.42))
                .foregroundStyle(GameTheme.ink)
                .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                .disabled(!started || tutor.isThinking)
            Button {
                Task { await toggleMic() }
            } label: {
                Image(systemName: speech.isRecording ? "stop.circle.fill" : "mic.fill")
                    .font(.title2)
                    .foregroundStyle(speech.isRecording ? GameTheme.heart : GameTheme.ink)
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial)
                    .background(Color.white.opacity(0.36))
                    .clipShape(Circle())
            }
            .disabled(!started)
            Button {
                Task { await send(draft) }
            } label: {
                Image(systemName: "arrow.up.circle.fill")
                    .font(.title)
                    .foregroundStyle(canSend ? GameTheme.ink : GameTheme.ink.opacity(0.35))
                    .frame(width: 36, height: 36)
                    .background(.ultraThinMaterial)
                    .background(Color.white.opacity(canSend ? 0.36 : 0.16))
                    .clipShape(Circle())
            }
            .disabled(!canSend)
        }
        .padding(12)
        .background(.ultraThinMaterial)
        .background(Color.white.opacity(0.22))
    }

    private var canSend: Bool {
        started && !tutor.isThinking && !draft.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
    }

    private func begin() {
        tutor.start(course: course, week: currentWeek, uiLanguage: profile.uiLanguageCode)
        let opening = tutor.openingLine()
        messages = [TalkMessage(text: opening, fromLearner: false)]
        started = true
        voice.speak(opening, courseId: course.id)
        gameStore.recordTalkSession()
    }

    private func send(_ text: String) async {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }
        draft = ""
        messages.append(TalkMessage(text: trimmed, fromLearner: true))
        let reply = await tutor.reply(to: trimmed)
        lastCorrection = reply.correction
        messages.append(TalkMessage(text: reply.reply, fromLearner: false))
        voice.speak(reply.reply, courseId: course.id)
        gameStore.recordSpeakingTurn()
    }

    private func toggleMic() async {
        if speech.isRecording {
            speech.stop()
            let heard = speech.transcript.trimmingCharacters(in: .whitespacesAndNewlines)
            if !heard.isEmpty {
                draft = heard
                await send(heard)
            }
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

private struct TalkMessage: Identifiable {
    let id = UUID()
    let text: String
    let fromLearner: Bool
}
