import SwiftUI
import SwiftData

struct PlanningView: View {
    @Query(sort: \MenuTemplate.name) private var templates: [MenuTemplate]
    @Query private var plans: [WeekPlan]
    @Environment(\.modelContext) private var modelContext

    @State private var displayedMonth = Date()
    @State private var activePlan: WeekPlan?
    @State private var selectedWeekStart: Date?

    private let cal: Calendar = {
        var c = Calendar(identifier: .iso8601)
        c.locale = Locale(identifier: "es_ES")
        return c
    }()

    var body: some View {
        Group {
            if let plan = activePlan {
                WeekPlanGridView(plan: plan, onClose: { activePlan = nil })
            } else {
                calendarContent
            }
        }
        .navigationTitle("Planificación")
        .onAppear {
            if selectedWeekStart == nil {
                selectedWeekStart = mondayOfWeek(containing: Date())
            }
        }
    }

    // MARK: - Calendar Content

    private var calendarContent: some View {
        ScrollView {
            VStack(spacing: 16) {
                monthNavigation
                dayHeaders
                calendarGrid

                Divider()
                    .padding(.vertical, 4)

                if let weekStart = selectedWeekStart {
                    weekDetail(for: weekStart)
                }
            }
            .padding()
            .readableWidth(900)
        }
    }

    // MARK: - Month Navigation

    private var monthNavigation: some View {
        HStack {
            Button { changeMonth(by: -1) } label: {
                Image(systemName: "chevron.left")
                    .font(.title3.weight(.medium))
            }

            Spacer()

            Button {
                withAnimation(.easeInOut(duration: 0.2)) {
                    displayedMonth = Date()
                    selectedWeekStart = mondayOfWeek(containing: Date())
                }
            } label: {
                Text(monthYearString(for: displayedMonth))
                    .font(.title3.weight(.semibold))
            }
            .buttonStyle(.plain)

            Spacer()

            Button { changeMonth(by: 1) } label: {
                Image(systemName: "chevron.right")
                    .font(.title3.weight(.medium))
            }
        }
    }

    // MARK: - Day Headers

    private var dayHeaders: some View {
        HStack(spacing: 0) {
            Color.clear.frame(width: 24)

            ForEach(["L", "M", "X", "J", "V", "S", "D"], id: \.self) { symbol in
                Text(symbol)
                    .font(.caption.weight(.medium))
                    .foregroundStyle(.secondary)
                    .frame(maxWidth: .infinity)
            }
        }
    }

    // MARK: - Calendar Grid

    private var calendarGrid: some View {
        let weeks = weeksForMonth(displayedMonth)
        let currentMonth = cal.component(.month, from: displayedMonth)
        let today = Date()

        return VStack(spacing: 2) {
            ForEach(weeks, id: \.first!) { week in
                weekRow(week: week, currentMonth: currentMonth, today: today)
            }
        }
    }

    private func weekRow(week: [Date], currentMonth: Int, today: Date) -> some View {
        let weekMonday = mondayOfWeek(containing: week.first!)
        let isSelected = selectedWeekStart.map { cal.isDate($0, inSameDayAs: weekMonday) } ?? false
        let planForWeek = plan(for: weekMonday)

        return Button {
            withAnimation(.easeInOut(duration: 0.2)) {
                selectedWeekStart = weekMonday
            }
        } label: {
            HStack(spacing: 0) {
                planIndicator(planForWeek)
                    .frame(width: 24)

                ForEach(Array(week.enumerated()), id: \.offset) { _, date in
                    dayCell(date: date, currentMonth: currentMonth, today: today)
                }
            }
            .padding(.vertical, 2)
            .background(
                RoundedRectangle(cornerRadius: 8)
                    .fill(isSelected ? Color.accentColor.opacity(0.1) : .clear)
            )
        }
        .buttonStyle(.plain)
    }

    @ViewBuilder
    private func planIndicator(_ plan: WeekPlan?) -> some View {
        if let p = plan {
            RoundedRectangle(cornerRadius: 2)
                .fill(p.isConfirmed ? .green : .orange)
                .frame(width: 4, height: 26)
        }
    }

    private func dayCell(date: Date, currentMonth: Int, today: Date) -> some View {
        let inMonth = cal.component(.month, from: date) == currentMonth
        let isToday = cal.isDate(date, inSameDayAs: today)
        let dayNumber = cal.component(.day, from: date)

        return Text("\(dayNumber)")
            .font(.body.weight(isToday ? .bold : .regular))
            .foregroundStyle(isToday ? AnyShapeStyle(.white) : inMonth ? AnyShapeStyle(.primary) : AnyShapeStyle(.quaternary))
            .frame(maxWidth: .infinity)
            .frame(height: 36)
            .background {
                if isToday {
                    Circle()
                        .fill(Color.accentColor)
                        .frame(width: 32, height: 32)
                }
            }
    }

    // MARK: - Week Detail

    @ViewBuilder
    private func weekDetail(for weekStart: Date) -> some View {
        let weekEnd = cal.date(byAdding: .day, value: 6, to: weekStart)!

        VStack(alignment: .leading, spacing: 12) {
            Text(weekRangeString(start: weekStart, end: weekEnd))
                .font(.headline)

            if let existingPlan = plan(for: weekStart) {
                planCard(existingPlan)
            } else {
                VStack(alignment: .leading, spacing: 8) {
                    Button {
                        createEmptyPlan(weekStart: weekStart)
                    } label: {
                        HStack {
                            VStack(alignment: .leading, spacing: 2) {
                                Text("Plan en blanco")
                                    .font(.body.weight(.medium))
                                Text("Elige los platos tú mismo")
                                    .font(.caption)
                                    .foregroundStyle(.secondary)
                            }
                            Spacer()
                            Image(systemName: "plus.circle.fill")
                                .font(.title3)
                                .foregroundStyle(.blue)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 10)
                                .fill(Color.gray.opacity(0.1))
                        )
                    }
                    .buttonStyle(.plain)

                    if !templates.isEmpty {
                        Text("O desde un menú:")
                            .font(.subheadline)
                            .foregroundStyle(.secondary)
                            .padding(.top, 4)

                        ForEach(templates) { template in
                            Button {
                                createPlan(from: template, weekStart: weekStart)
                            } label: {
                                HStack {
                                    VStack(alignment: .leading, spacing: 2) {
                                        Text(template.name)
                                            .font(.body.weight(.medium))
                                        let count = template.slots.filter { $0.dish != nil }.count
                                        Text("\(count) platos asignados")
                                            .font(.caption)
                                            .foregroundStyle(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "plus.circle.fill")
                                        .font(.title3)
                                        .foregroundStyle(.green)
                                }
                                .padding()
                                .background(
                                    RoundedRectangle(cornerRadius: 10)
                                        .fill(Color.gray.opacity(0.1))
                                )
                            }
                            .buttonStyle(.plain)
                        }
                    }
                }
            }
        }
    }

    private func planCard(_ plan: WeekPlan) -> some View {
        Button {
            activePlan = plan
        } label: {
            HStack(spacing: 12) {
                Image(systemName: plan.isConfirmed ? "checkmark.circle.fill" : "circle.dashed")
                    .font(.title2)
                    .foregroundStyle(plan.isConfirmed ? .green : .orange)

                VStack(alignment: .leading, spacing: 4) {
                    Text(plan.name)
                        .font(.body.weight(.medium))

                    HStack(spacing: 8) {
                        let assigned = plan.slots.filter { $0.dish != nil }.count
                        Text("\(assigned)/21 platos")
                            .font(.caption)
                            .foregroundStyle(.secondary)

                        Text("·")
                            .foregroundStyle(.tertiary)

                        Text(plan.isConfirmed ? "Confirmado" : "Borrador")
                            .font(.caption.weight(.medium))
                            .foregroundStyle(plan.isConfirmed ? .green : .orange)
                    }
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 10)
                    .fill(Color.gray.opacity(0.1))
            )
        }
        .buttonStyle(.plain)
    }

    // MARK: - Helpers

    private func mondayOfWeek(containing date: Date) -> Date {
        cal.date(from: cal.dateComponents([.yearForWeekOfYear, .weekOfYear], from: date))!
    }

    private func weeksForMonth(_ date: Date) -> [[Date]] {
        let interval = cal.dateInterval(of: .month, for: date)!
        let firstMonday = mondayOfWeek(containing: interval.start)

        var weeks: [[Date]] = []
        var monday = firstMonday

        while monday < interval.end {
            var week: [Date] = []
            for offset in 0..<7 {
                week.append(cal.date(byAdding: .day, value: offset, to: monday)!)
            }
            weeks.append(week)
            monday = cal.date(byAdding: .day, value: 7, to: monday)!
        }

        return weeks
    }

    private func plan(for weekStart: Date) -> WeekPlan? {
        plans.first {
            let planMonday = mondayOfWeek(containing: $0.weekStartDate)
            return cal.isDate(planMonday, inSameDayAs: weekStart)
        }
    }

    private func monthYearString(for date: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")
        f.dateFormat = "LLLL yyyy"
        return f.string(from: date).capitalized
    }

    private func weekRangeString(start: Date, end: Date) -> String {
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")

        if cal.component(.month, from: start) == cal.component(.month, from: end) {
            f.dateFormat = "d"
            let startStr = f.string(from: start)
            f.dateFormat = "d 'de' MMMM"
            let endStr = f.string(from: end)
            return "Semana del \(startStr) al \(endStr)"
        } else {
            f.dateFormat = "d MMM"
            return "Semana del \(f.string(from: start)) al \(f.string(from: end))"
        }
    }

    private func changeMonth(by value: Int) {
        withAnimation(.easeInOut(duration: 0.2)) {
            displayedMonth = cal.date(byAdding: .month, value: value, to: displayedMonth)!
        }
    }

    private func planName(for weekStart: Date) -> String {
        let weekEnd = cal.date(byAdding: .day, value: 6, to: weekStart)!
        let f = DateFormatter()
        f.locale = Locale(identifier: "es_ES")

        if cal.component(.month, from: weekStart) == cal.component(.month, from: weekEnd) {
            f.dateFormat = "d"
            let s = f.string(from: weekStart)
            f.dateFormat = "d MMM"
            let e = f.string(from: weekEnd)
            return "\(s)–\(e)"
        } else {
            f.dateFormat = "d MMM"
            return "\(f.string(from: weekStart))–\(f.string(from: weekEnd))"
        }
    }

    private func createEmptyPlan(weekStart: Date) {
        let plan = WeekPlan(name: planName(for: weekStart), weekStartDate: weekStart)
        modelContext.insert(plan)

        for day in DayOfWeek.allCases {
            for meal in MealType.allCases {
                let slot = WeekPlanSlot(day: day, meal: meal)
                slot.weekPlan = plan
                plan.slots.append(slot)
            }
        }

        try? modelContext.save()
        activePlan = plan
    }

    private func createPlan(from template: MenuTemplate, weekStart: Date) {
        let plan = WeekPlan(name: planName(for: weekStart), weekStartDate: weekStart)
        modelContext.insert(plan)

        for slot in template.slots {
            let planSlot = WeekPlanSlot(day: slot.day, meal: slot.meal, dish: slot.dish)
            planSlot.weekPlan = plan
            plan.slots.append(planSlot)
        }

        try? modelContext.save()
        activePlan = plan
    }
}
