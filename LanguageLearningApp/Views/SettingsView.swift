import SwiftUI

struct SettingsView: View {
    @EnvironmentObject var profile: UserProfileStore
    @EnvironmentObject var dataStore: LanguageDataStore
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    Text(profile.text(.regionalLanguage))
                        .font(.headline)
                        .foregroundStyle(GameTheme.ink)
                    VStack(spacing: 0) {
                        ForEach(RegionalLanguage.supported) { lang in
                            Button {
                                profile.uiLanguageCode = lang.code
                            } label: {
                                HStack {
                                    Text(lang.flagEmoji)
                                    Text(lang.nativeName)
                                        .foregroundStyle(GameTheme.ink)
                                    Spacer()
                                    if profile.uiLanguageCode == lang.code {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(GameTheme.path)
                                    }
                                }
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)
                            if lang.id != RegionalLanguage.supported.last?.id {
                                Divider().overlay(Color.white.opacity(0.45))
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .owlGlassCard(radius: 18)

                    Text(profile.text(.learningLanguage))
                        .font(.headline)
                        .foregroundStyle(GameTheme.ink)
                    VStack(spacing: 0) {
                        ForEach(dataStore.manifest) { entry in
                            Button {
                                profile.changeCourse(to: entry.id)
                                dismiss()
                            } label: {
                                HStack {
                                    Text(entry.flagEmoji)
                                    VStack(alignment: .leading) {
                                        Text(entry.name)
                                            .foregroundStyle(GameTheme.ink)
                                        Text(entry.institute)
                                            .font(.caption)
                                            .foregroundStyle(GameTheme.ink.opacity(0.68))
                                    }
                                    Spacer()
                                    if profile.selectedCourseId == entry.id {
                                        Image(systemName: "checkmark")
                                            .foregroundStyle(GameTheme.path)
                                    }
                                }
                                .padding(.vertical, 10)
                            }
                            .buttonStyle(.plain)
                            if entry.id != dataStore.manifest.last?.id {
                                Divider().overlay(Color.white.opacity(0.45))
                            }
                        }
                    }
                    .padding(.horizontal, 14)
                    .owlGlassCard(radius: 18)

                    Button(role: .destructive) {
                        profile.resetOnboarding()
                        dismiss()
                    } label: {
                        Text(profile.text(.resetCourse))
                            .font(.body.bold())
                            .frame(maxWidth: .infinity)
                            .padding(.vertical, 12)
                            .owlGlassButton(radius: 16)
                            .foregroundStyle(GameTheme.heart)
                    }
                    .buttonStyle(.plain)
                }
                .padding(16)
            }
            .background(OwlCanvasBackground())
            .navigationTitle(profile.text(.settings))
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button(profile.text(.done)) { dismiss() }
                        .font(.body.bold())
                        .foregroundStyle(GameTheme.ink)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 6)
                        .owlGlassButton(radius: 14)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
    }
}
