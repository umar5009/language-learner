import SwiftUI

struct LanguageDetailView: View {
    let entry: LanguageManifestEntry

    @EnvironmentObject var dataStore: LanguageDataStore
    @EnvironmentObject var progressStore: ProgressStore
    @EnvironmentObject var profile: UserProfileStore

    private var course: LanguageCourse? {
        dataStore.course(for: entry.id)
    }

    var body: some View {
        Group {
            if let course {
                ScrollView {
                    VStack(alignment: .leading, spacing: 16) {
                        VStack(alignment: .leading, spacing: 6) {
                            Text(course.description)
                                .font(.subheadline)
                            Label(course.institute, systemImage: "building.columns")
                                .font(.caption)
                                .foregroundStyle(GameTheme.ink.opacity(0.68))
                            Label(course.framework, systemImage: "chart.bar.doc.horizontal")
                                .font(.caption)
                                .foregroundStyle(GameTheme.ink.opacity(0.68))
                        }
                        .foregroundStyle(GameTheme.ink)
                        .padding(16)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .owlGlassCard(radius: 18)

                        if let fw = course.examFramework {
                            Text(profile.text(.examPapers))
                                .font(.headline)
                                .foregroundStyle(GameTheme.ink)
                            VStack(alignment: .leading, spacing: 10) {
                                Text(fw.notes)
                                    .font(.caption)
                                    .foregroundStyle(GameTheme.ink.opacity(0.68))
                                Text(fw.passRule)
                                    .font(.caption2)
                                    .foregroundStyle(GameTheme.ink.opacity(0.68))
                                ForEach(fw.officialLevels) { level in
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(level.label).font(.subheadline.bold())
                                        Text(level.examName).font(.caption).foregroundStyle(GameTheme.ink.opacity(0.68))
                                    }
                                }
                                ForEach(["listening", "speaking", "reading", "writing"], id: \.self) { key in
                                    if let paper = fw.skillPapers[key] {
                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(paper.officialName).font(.headline)
                                            if let minutes = paper.minutes?.value, !minutes.isEmpty {
                                                Text(minutes).font(.caption2).foregroundStyle(GameTheme.ink.opacity(0.68))
                                            }
                                            if let parts = paper.parts {
                                                Text(parts.joined(separator: " · "))
                                                    .font(.caption)
                                                    .foregroundStyle(GameTheme.ink.opacity(0.68))
                                            }
                                            if let example = paper.example {
                                                Text(example).font(.caption2)
                                            }
                                        }
                                        .padding(.vertical, 4)
                                    }
                                }
                            }
                            .foregroundStyle(GameTheme.ink)
                            .padding(16)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .owlGlassCard(radius: 18)
                        }

                        ForEach(groupedByLevel(course.weeks), id: \.level) { group in
                            Text(group.level)
                                .font(.headline)
                                .foregroundStyle(GameTheme.ink)
                            VStack(spacing: 0) {
                                ForEach(group.weeks) { week in
                                    NavigationLink {
                                        WeekDetailView(languageId: course.id, week: week)
                                    } label: {
                                        WeekRow(languageId: course.id, week: week)
                                    }
                                    .buttonStyle(.plain)
                                    if week.week != group.weeks.last?.week {
                                        Divider().overlay(Color.white.opacity(0.45))
                                    }
                                }
                            }
                            .padding(.horizontal, 14)
                            .owlGlassCard(radius: 18)
                        }
                    }
                    .padding(16)
                }
            } else {
                ContentUnavailableView("Couldn't load \(entry.name)", systemImage: "exclamationmark.triangle")
            }
        }
        .background(OwlCanvasBackground())
        .navigationTitle("\(entry.flagEmoji) \(entry.name)")
        .navigationBarTitleDisplayMode(.inline)
    }

    private func groupedByLevel(_ weeks: [CourseWeek]) -> [(level: String, weeks: [CourseWeek])] {
        var order: [String] = []
        var buckets: [String: [CourseWeek]] = [:]
        for w in weeks {
            if buckets[w.level] == nil {
                order.append(w.level)
                buckets[w.level] = []
            }
            buckets[w.level]?.append(w)
        }
        return order.map { (level: $0, weeks: buckets[$0] ?? []) }
    }
}

private struct WeekRow: View {
    let languageId: String
    let week: CourseWeek
    @EnvironmentObject var progressStore: ProgressStore

    private var completed: Bool {
        progressStore.isWeekCompleted(languageId: languageId, week: week.week)
    }

    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 2) {
                Text("Week \(week.week): \(week.title)")
                    .font(.body)
                    .foregroundStyle(GameTheme.ink)
                Text(week.focus)
                    .font(.caption)
                    .foregroundStyle(GameTheme.ink.opacity(0.68))
                    .lineLimit(2)
            }
            Spacer()
            Image(systemName: completed ? "checkmark.circle.fill" : "circle")
                .foregroundStyle(completed ? .green : GameTheme.ink.opacity(0.45))
            Image(systemName: "chevron.right")
                .font(.caption.bold())
                .foregroundStyle(GameTheme.ink.opacity(0.45))
        }
        .padding(.vertical, 10)
    }
}

#Preview {
    NavigationStack {
        LanguageDetailView(entry: LanguageManifestEntry(
            id: "german", name: "German", flagEmoji: "🇩🇪",
            institute: "Goethe-Institut", framework: "CEFR A1 → C1",
            description: "Sample", fileName: "german.json", weekCount: 9))
    }
    .environmentObject(LanguageDataStore.shared)
    .environmentObject(ProgressStore.shared)
    .environmentObject(UserProfileStore.shared)
}
