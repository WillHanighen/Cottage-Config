.pragma library

function time(date, use24Hour, showAmPm, showSeconds, pattern = "") {
    const hours = (date.getHours() + 11) % 12 + 1
    if (pattern.trim()) {
        // Give h/hh consistent 12-hour behavior, even without an AM/PM token.
        return pattern.match(/'(?:''|[^'])*'|hh|h|[^'h]+|'/g).map(part => {
            if (part === "h" || part === "hh")
                return String(hours).padStart(part.length, "0")
            return Qt.formatTime(date, part)
        }).join("")
    }
    const minutes = showSeconds ? ":mm:ss" : ":mm"
    if (use24Hour)
        return Qt.formatTime(date, "HH" + minutes)
    return hours + Qt.formatTime(date, minutes + (showAmPm ? " AP" : ""))
}

function calendarDate(date, pattern) {
    const day = date.getDate()
    const suffix = day >= 11 && day <= 13 ? "th" : (["st", "nd", "rd"][day % 10 - 1] ?? "th")
    // Accept the table's lowercase tokens and conventional uppercase patterns.
    const normalized = pattern.replace(/'(?:''|[^'])*'|\bordinal\b|([dmy])\1*/gi, (token, letter) => {
        if (token.toLowerCase() === "ordinal")
            return "'" + day + suffix + "'"
        if (!letter)
            return token
        return letter.toLowerCase() === "m" ? token.toUpperCase() : token.toLowerCase()
    })
    return Qt.formatDate(date, normalized)
}
