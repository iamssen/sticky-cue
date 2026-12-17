import SwiftUI

/// 포스트잇 한 장: 위에 상태 줄, 가운데 위젯 모양 카드, 아래 스케줄 패널
struct NoteItemView: View {
    @Binding var note: Note
    let now: Date
    var focusedNote: FocusState<UUID?>.Binding
    let onDelete: () -> Void

    @State private var confirmingDelete = false
    @State private var selection: TextSelection?

    /// 상태 줄 글자·아이콘 색. 창을 어두운 glass로 깔기 때문에 밝은 색으로 고정합니다.
    static let statusInk = Color(.sRGB, red: 0.949, green: 0.941, blue: 0.980)

    var body: some View {
        VStack(spacing: 8) {
            statusLine
            card
            SchedulePanel(note: $note)
        }
        .frame(width: 344)
    }

    private var statusLine: some View {
        let status = note.status(at: now, calendar: .current)
        return HStack(spacing: 10) {
            Label(status.text, systemImage: status.symbol)
                .font(.system(size: 12, weight: status == .showing ? .bold : .medium))
            Rectangle()
                .fill(Self.statusInk.opacity(0.35))
                .frame(width: 1, height: 11)
            Button {
                confirmingDelete = true
            } label: {
                Image(systemName: "trash")
                    .font(.system(size: 12, weight: .medium))
                    .frame(width: 22, height: 22)
                    .contentShape(.rect)
            }
            .buttonStyle(.plain)
            .help("포스트잇 삭제")
            .accessibilityLabel("포스트잇 삭제")
        }
        .foregroundStyle(Self.statusInk)
        .frame(height: 22)
        .confirmationDialog("이 포스트잇을 지울까요?", isPresented: $confirmingDelete) {
            Button("지우기", role: .destructive, action: onDelete)
        }
    }

    /// 입력 중이 아닐 때는 위젯과 같은 Text로 그립니다. TextField는 한글을 글자 단위로 줄바꿈해
    /// 위젯(단어 단위)과 모양이 달라지기 때문입니다. TextField는 초점을 받을 수 있게 숨겨 둡니다.
    private var card: some View {
        let showsText = focusedNote.wrappedValue != note.id && !note.text.isEmpty
        return ZStack {
            TextField("여기에 쓰기", text: $note.text, selection: $selection, axis: .vertical)
                .textFieldStyle(.plain)
                .noteTextStyle(note.text)
                .focused(focusedNote, equals: note.id)
                .onKeyPress(.escape) {
                    focusedNote.wrappedValue = nil
                    return .handled
                }
                .opacity(showsText ? 0 : 1)
            if showsText {
                Text(note.text)
                    .noteTextStyle(note.text)
                    .minimumScaleFactor(0.5)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                    .allowsHitTesting(false)
            }
        }
            .frame(width: TextFit.box.width, height: TextFit.box.height)
            .clipped()
            .padding(.vertical, TextFit.padding.vertical)
            .padding(.horizontal, TextFit.padding.horizontal)
            .contentShape(.rect)
            .onTapGesture { focusedNote.wrappedValue = note.id }
            // 색은 직접 칠하고 glass는 테두리 빛만 더합니다. glass tint만으로는 색이 거의 보이지 않았습니다.
            .background(note.color.fill.opacity(0.85), in: .rect(cornerRadius: 22))
            .glassEffect(.clear, in: .rect(cornerRadius: 22))
            .onChange(of: focusedNote.wrappedValue) { _, id in
                guard id == note.id else { return }
                // 초점을 받으면 글 전체가 선택되어 바로 치면 지워지므로, 커서를 글 끝에 둡니다.
                DispatchQueue.main.async {
                    selection = TextSelection(insertionPoint: note.text.endIndex)
                }
            }
    }
}

/// 카드 아래의 스케줄 설정: 반복과 색, 요일 또는 날짜, 시간대
struct SchedulePanel: View {
    @Binding var note: Note

    private static let accent = Color(.sRGB, red: 0.357, green: 0.310, blue: 0.839)
    private static let weekdays: [(day: Int, label: String)] = [
        (1, "일"), (2, "월"), (3, "화"), (4, "수"), (5, "목"), (6, "금"), (7, "토")
    ]

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            HStack(spacing: 8) {
                Picker("반복", selection: $note.repeatRule) {
                    ForEach(RepeatRule.allCases, id: \.self) { Text($0.name).tag($0) }
                }
                .pickerStyle(.segmented)
                .labelsHidden()
                .fixedSize()
                Spacer(minLength: 0)
                colorDots
            }
            .frame(height: 28)

            detail
                .frame(height: 28)

            HStack(spacing: 6) {
                Toggle("하루 종일", isOn: $note.allDay)
                    .toggleStyle(.checkbox)
                if !note.allDay {
                    TimeField(minutes: $note.start)
                        .padding(.leading, 6)
                    Text("–").foregroundStyle(.secondary)
                    TimeField(minutes: $note.end)
                    if note.isOvernight {
                        Text("다음 날")
                            .font(.system(size: 11.5))
                            .foregroundStyle(.secondary)
                    }
                }
            }
            .frame(height: 28)
        }
        .font(.system(size: 12.5))
        .padding(.vertical, 12)
        .padding(.horizontal, 14)
        .frame(width: 344, alignment: .leading)
        .glassEffect(.regular, in: .rect(cornerRadius: 16))
    }

    private var colorDots: some View {
        HStack(spacing: 4) {
            ForEach(NoteColor.allCases, id: \.self) { color in
                Button {
                    note.color = color
                } label: {
                    Circle()
                        .fill(color.swatchColor)
                        .overlay(Circle().strokeBorder(.black.opacity(0.12)))
                        .frame(width: 16, height: 16)
                        .padding(2)
                        .overlay(
                            Circle().strokeBorder(note.color == color ? Color.primary.opacity(0.6) : .clear, lineWidth: 1.5)
                        )
                }
                .buttonStyle(.plain)
                .help(color.name)
                .accessibilityLabel(color.name)
                .accessibilityAddTraits(note.color == color ? .isSelected : [])
            }
        }
    }

    @ViewBuilder
    private var detail: some View {
        switch note.repeatRule {
        case .daily:
            Text("매일 같은 시간대에 보여 줌")
                .foregroundStyle(.secondary)
        case .weekly:
            HStack(spacing: 5) {
                ForEach(Self.weekdays, id: \.day) { item in
                    let on = note.weekdays.contains(item.day)
                    Button {
                        if on { note.weekdays.remove(item.day) } else { note.weekdays.insert(item.day) }
                    } label: {
                        Text(item.label)
                            .font(.system(size: 12, weight: .semibold))
                            .frame(width: 32, height: 28)
                            .foregroundStyle(on ? Color.white : Color.white.opacity(0.6))
                            .background(on ? Self.accent : Color.white.opacity(0.08), in: .rect(cornerRadius: 8))
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(item.label + "요일")
                    .accessibilityAddTraits(on ? .isSelected : [])
                }
            }
        case .monthly:
            HStack(spacing: 8) {
                Text("매월")
                Picker("날짜", selection: $note.monthDay) {
                    ForEach(1...31, id: \.self) { Text("\($0)일").tag($0) }
                    Text("말일").tag(Note.lastDayOfMonth)
                }
                .labelsHidden()
                .fixedSize()
                Text("에 보여 줌")
            }
        }
    }
}

/// 24시간제 시각 입력(자정부터 분)
struct TimeField: View {
    @Binding var minutes: Int

    var body: some View {
        DatePicker("", selection: date, displayedComponents: .hourAndMinute)
            .labelsHidden()
            .datePickerStyle(.field)
            .environment(\.locale, Locale(identifier: "en_GB"))
            .fixedSize()
            // 누를 수 있는 칸으로 보이게 옅은 바탕을 깝니다.
            .padding(.horizontal, 6)
            .padding(.vertical, 3)
            .background(.white.opacity(0.1), in: .rect(cornerRadius: 7))
    }

    private var date: Binding<Date> {
        Binding(
            get: {
                Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: .now) ?? .now
            },
            set: { minutes = minuteOfDay($0, calendar: .current) }
        )
    }
}
