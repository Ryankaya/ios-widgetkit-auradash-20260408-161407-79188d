// Models/DailyQuote.swift
import Foundation

struct DailyQuote: Codable {
    let text: String
    let author: String
    let date: String  // yyyy-MM-dd

    static let samples: [DailyQuote] = [
        DailyQuote(text: "The secret of getting ahead is getting started.", author: "Mark Twain", date: ""),
        DailyQuote(text: "It always seems impossible until it's done.", author: "Nelson Mandela", date: ""),
        DailyQuote(text: "Don't watch the clock; do what it does. Keep going.", author: "Sam Levenson", date: ""),
        DailyQuote(text: "The only way to do great work is to love what you do.", author: "Steve Jobs", date: ""),
        DailyQuote(text: "Believe you can and you're halfway there.", author: "Theodore Roosevelt", date: ""),
        DailyQuote(text: "Act as if what you do makes a difference. It does.", author: "William James", date: ""),
        DailyQuote(text: "Success is not final, failure is not fatal: it is the courage to continue that counts.", author: "Winston Churchill", date: ""),
    ]

    static func quoteForDate(_ date: Date) -> DailyQuote {
        let calendar = Calendar.current
        let day = calendar.ordinality(of: .day, in: .year, for: date) ?? 1
        let idx = (day - 1) % samples.count
        var q = samples[idx]
        q = DailyQuote(text: q.text, author: q.author, date: DateFormatter.isoDate.string(from: date))
        return q
    }
}
