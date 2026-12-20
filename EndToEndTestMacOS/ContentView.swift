//
//  ContentView.swift
//  EndToEndTestMacOS
//
//  Created by 橋本純一 on 2026/12/20.
//

import AppKit
import Combine
import SwiftUI

private let ink = Color(red: 0.09, green: 0.18, blue: 0.18)
private let paper = Color(red: 1, green: 0.98, blue: 0.9)
private let mint = Color(red: 0.72, green: 0.91, blue: 0.79)

struct ContentView: View {
    let hide: () -> Void
    let announce: () -> Void
    @State private var selection = Date.now.addingTimeInterval(1800)
    @State private var departure: Departure?
    @State private var now = Date.now
    @Environment(\.accessibilityReduceMotion) private var reduceMotion
    private let clock = Timer.publish(every: 1, on: .main, in: .common).autoconnect()

    var body: some View {
        let seconds = departure?.seconds(at: now)
        let phase = Phase(seconds: seconds)
        VStack(spacing: 0) {
            HStack {
                Text(phase.message)
                    .font(.headline)
                Spacer()
                if let departure {
                    Text("\(departure.target, format: .dateTime.hour().minute()) 出発")
                        .monospacedDigit()
                }
                Button(action: hide) {
                    Image(systemName: "minus").frame(width: 26, height: 26)
                }
                .help("隠す（メニューバーの歩く人から再表示）")
                .accessibilityLabel("パネルを隠す")
            }
            HStack(spacing: 12) {
                if let seconds {
                    Text(Departure.display(seconds))
                        .font(.system(size: 42, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .minimumScaleFactor(0.7)
                        .lineLimit(1)
                        .accessibilityLabel("残り\(seconds / 60)分\(seconds % 60)秒")
                    Spacer(minLength: 0)
                    Button(seconds == 0 ? "完了" : "再設定") {
                        departure = nil
                        if seconds == 0 { selection = Date.now.addingTimeInterval(1800) }
                    }
                    .padding(8)
                    .background(ink.opacity(0.09), in: Capsule())
                } else {
                    let candidate = Departure(selection: selection, now: now)
                    Text(candidate.map { Calendar.current.isDate($0.target, inSameDayAs: now) } == true ? "今日" : "明日")
                    DatePicker("出発時刻", selection: $selection, displayedComponents: .hourAndMinute)
                        .labelsHidden()
                        .controlSize(.large)
                    Spacer(minLength: 0)
                    Button {
                        now = .now
                        departure = Departure(selection: selection, now: now)
                    } label: {
                        Label("スタート", systemImage: "play.fill")
                            .font(.headline)
                            .padding(.horizontal, 14).frame(height: 36)
                            .foregroundStyle(paper)
                            .background(ink, in: Capsule())
                    }
                    .disabled(candidate == nil)
                }
            }
            .frame(height: 54)
            Route(progress: departure?.progress(at: now) ?? 0, phase: phase)
        }
        .buttonStyle(.plain)
        .foregroundStyle(ink)
        .padding(.horizontal, 18)
        .frame(width: 326, height: 158)
        .background(LinearGradient(colors: [paper, phase.sky], startPoint: .top, endPoint: .bottom),
                    in: RoundedRectangle(cornerRadius: 22))
        .environment(\.colorScheme, .light)
        .animation(reduceMotion ? nil : .easeOut(duration: 0.3), value: phase)
        .onReceive(clock) { _ in
            let tick = Date.now
            if let departure, departure.target > now, departure.target <= tick {
                announce()
                NSSound(named: "Glass")?.play()
            }
            now = tick
        }
    }
}

private enum Phase {
    case setup, walking, brisk, running, arrived

    init(seconds: Int?) {
        guard let seconds else { self = .setup; return }
        switch seconds {
        case 0: self = .arrived
        case 1...60: self = .running
        case 61...300: self = .brisk
        default: self = .walking
        }
    }

    var message: LocalizedStringKey {
        switch self {
        case .setup: "何時に出かける？"
        case .walking: "出発まで"
        case .brisk: "忘れ物はない？"
        case .running: "そろそろ玄関へ"
        case .arrived: "いってらっしゃい！"
        }
    }

    var sky: Color {
        switch self {
        case .setup, .walking: mint
        case .brisk: Color(red: 1, green: 0.76, blue: 0.32)
        case .running, .arrived: Color(red: 1, green: 0.47, blue: 0.38)
        }
    }
}

private struct Route: View {
    let progress: Double
    let phase: Phase
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    var body: some View {
        GeometryReader { geometry in
            let distance = geometry.size.width - 58
            ZStack(alignment: .bottomLeading) {
                Capsule().fill(ink.opacity(0.18)).frame(height: 4)
                Capsule().fill(ink).frame(height: 4)
                    .scaleEffect(progress, anchor: .leading)
                Image(systemName: phase == .arrived ? "door.left.hand.open" : "door.left.hand.closed")
                    .font(.system(size: 32))
                    .frame(maxWidth: .infinity, alignment: .trailing)
                    .padding(.bottom, 5)
                Image(systemName: phase == .running ? "figure.run" : "figure.walk")
                    .font(.system(size: 27, weight: .semibold))
                    .frame(width: 30)
                    .symbolEffect(.wiggle, options: .repeat(.continuous).speed(phase == .running ? 2 : 1),
                                  isActive: !reduceMotion && (phase == .running || phase == .brisk))
                    .offset(x: distance * progress, y: -6)
            }
            .animation(reduceMotion ? nil : .linear(duration: 0.45), value: progress)
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(height: 44)
        .accessibilityHidden(true)
    }
}
