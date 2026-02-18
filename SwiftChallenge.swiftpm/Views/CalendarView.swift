//
//  CalendarView.swift
//  Swift International Challenge P1
//
//  Created by Neel Arora on 2/17/26.
//
import SwiftUI
import RealityKit


struct DayData {
    var modelName: String
    var carbonSaved: Double
}


@available(iOS 17, *)
struct CalendarView: View {
    
    private let calendar = Calendar.current
    @State private var selectedDate = Date()
    let numberOfdays = 7
    @StateObject private var calendarController = CalendarController()
    private var dayData: [Date: DayData] {
        var dict: [Date: DayData] = [:]
        
        for offset in 0..<7 {
            if let date = Calendar.current.date(byAdding: .day, value: offset, to: calendarController.weekStartDate),
               let log = calendarController.getAllDays(for: date) {
                dict[Calendar.current.startOfDay(for: date)] = DayData(
                    modelName: log.modelName,
                    carbonSaved: log.carbonSaved
                )
            }
        }
        
        return dict
    }
    
    var body: some View {
        ZStack {
            
            ColorScheme()
                .ignoresSafeArea()
            
            VStack(spacing: 24) {
                
                Text(selectedDate.formatted(date: .complete, time: .omitted))
                    .font(.headline.bold())
                    .padding(.top, 20)
                
                WeekCalendarView(
                    selectedDate: $selectedDate,
                    dayData: dayData
                )
                
                if let entry = dayData[calendar.startOfDay(for: selectedDate)] {
                    Text("Carbon saved: \(entry.carbonSaved, specifier: "%.2f") tons")
                        .font(.body.bold())
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(
                            RoundedRectangle(cornerRadius: 16)
                                .fill(Color.green.opacity(0.2))
                        )
                        .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding()
            
            
            
            if let entry = dayData[calendar.startOfDay(for: selectedDate)] {
                if #available(iOS 18.0, *) {
                    RealityView { content in
                        let anchor = AnchorEntity()
                        content.add(anchor)
                        
                        if let model = try? await ModelEntity(named: entry.modelName) {
                            model.scale = [0.5, 0.5, 0.5]
                            model.position = [0, 0, -0.8]
                            anchor.addChild(model)
                            
                            Task {
                                await spinForEver(model: model)
                            }
                        }
                    }
                    .ignoresSafeArea()
                    .allowsHitTesting(false)
                } else {
                }
            }
        }
        .onAppear {
            calendarController.fetchToday()
        }
    }
    
    func spinForEver(model: ModelEntity) async {
        while true {
            let q = simd_quatf(angle: -0.01, axis: SIMD3<Float>(0, 1, 0))
            model.transform.rotation = q * model.transform.rotation
            try? await Task.sleep(nanoseconds: 16_000_000)
        }
    }
}


struct WeekCalendarView: View {
    
    @Binding var selectedDate: Date
    var dayData: [Date: DayData]
    
    private let calendar = Calendar.current
    private let daysInWeek = 7
    @State private var weekStartDate: Date = Date()
    @Environment(\.colorScheme) private var colorScheme
    
    private var themeBackgroundColor: Color {
        colorScheme == .dark
            ? Color(red: 0.13, green: 0.2, blue: 0.13, opacity: 0.95)
            : Color(red: 0.78, green: 0.92, blue: 0.78, opacity: 0.98)
    }
    
    private var themeAccentColor: Color {
        colorScheme == .dark
            ? Color.green.opacity(0.85)
            : Color.green.opacity(0.7)
    }
    
    init(selectedDate: Binding<Date>, dayData: [Date: DayData]) {
        self._selectedDate = selectedDate
        self.dayData = dayData
        
        let start = Calendar.current
            .dateInterval(of: .weekOfYear, for: selectedDate.wrappedValue)?
            .start ?? selectedDate.wrappedValue
        
        _weekStartDate = State(initialValue: start)
    }
    
    private var weekDates: [Date] {
        (0..<daysInWeek).compactMap {
            calendar.date(byAdding: .day, value: $0, to: weekStartDate)
        }
    }
    
    private var weekdaySymbols: [String] {
        let symbols = calendar.shortStandaloneWeekdaySymbols
        let firstIndex = calendar.firstWeekday - 1
        return Array(symbols[firstIndex..<symbols.count]) + Array(symbols[0..<firstIndex])
    }
    
    var body: some View {
        VStack(spacing: 8) {
            
            HStack(spacing: 0) {
                ForEach(0..<daysInWeek, id: \.self) { i in
                    Text(weekdaySymbols[i])
                        .font(.caption)
                        .frame(maxWidth: .infinity)
                        .foregroundColor(.primary.opacity(0.7))
                }
            }
            
            HStack(spacing: 0) {
                ForEach(weekDates, id: \.self) { date in
                    let isSelected = calendar.isDate(date, inSameDayAs: selectedDate)
                    let isToday = calendar.isDateInToday(date)
                    VStack(spacing: 4) {
                        Text("\(calendar.component(.day, from: date))")
                            .font(.body.bold())
                            .frame(width: 38, height: 38)
                            .background(
                                ZStack {
                                    if isSelected {
                                        Circle()
                                            .fill(themeBackgroundColor)
                                            .overlay(
                                                Circle()
                                                    .stroke(themeAccentColor, lineWidth: 2)
                                            )
                                            .shadow(color: themeAccentColor.opacity(0.4), radius: 6)
                                    } else if isToday {
                                        Circle()
                                            .fill(themeBackgroundColor.opacity(0.6))
                                            .overlay(
                                                Circle()
                                                    .stroke(themeAccentColor.opacity(0.6), lineWidth: 1.5)
                                            )
                                    } else {
                                        Circle()
                                            .fill(themeBackgroundColor.opacity(0.4))
                                    }
                                }
                            )
                            .foregroundColor(isSelected ? themeAccentColor : (isToday ? themeAccentColor : .primary))
                    }
                    .frame(maxWidth: .infinity)
                    .contentShape(Rectangle())
                    .onTapGesture { selectedDate = date }
                }
            }
            .padding(.vertical, 20)
            .background(
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(themeBackgroundColor.opacity(0.96))
            )
            .contentShape(Rectangle())
            .gesture(
                DragGesture(minimumDistance: 20)
                    .onEnded { value in
                        if value.translation.width < -50 {
                            withAnimation(.easeInOut) { changeWeek(by: 1) }
                        } else if value.translation.width > 50 {
                            withAnimation(.easeInOut) { changeWeek(by: -1) }
                        }
                    }
            )
            
            Color.clear
                .frame(maxWidth: .infinity, maxHeight: .infinity)
                .contentShape(Rectangle())
                .gesture(
                    DragGesture(minimumDistance: 20)
                        .onEnded { value in
                            if value.translation.width < -30 {
                                withAnimation(.easeInOut) { changeDay(by: 1) }
                            } else if value.translation.width > 30 {
                                withAnimation(.easeInOut) { changeDay(by: -1) }
                            }
                        }
                )
        }
        .padding(.horizontal)
        .onChange(of: selectedDate) { newDate in
            if let newWeekStart = calendar.dateInterval(of: .weekOfYear, for: newDate)?.start {
                withAnimation(.easeInOut) { weekStartDate = newWeekStart }
            }
        }
    }
    
    private func changeWeek(by offset: Int) {
        if let newStart = calendar.date(byAdding: .weekOfYear, value: offset, to: weekStartDate) {
            weekStartDate = newStart
            selectedDate = newStart
        }
    }
    
    private func changeDay(by offset: Int) {
        if let newDate = calendar.date(byAdding: .day, value: offset, to: selectedDate) {
            selectedDate = newDate
        }
    }
}

#Preview {
    if #available(iOS 17, *) {
        CalendarView()
    } else {
        UnableToLoad()
    }
}

