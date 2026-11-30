.pragma library
.import QtQuick.LocalStorage 2.0 as Storage

var database
var interval = 5 * 60 * 1000
var duration = 24 * 60 * 60 * 1000

function connection() {
    if (!database) {
        const db = Storage.LocalStorage.openDatabaseSync("de.agundur.ezmonitor.power", "1.0",
                                                         "EZMonitor power history", 0)
        db.transaction(function(tx) {
            tx.executeSql("CREATE TABLE IF NOT EXISTS daily_yield (source TEXT, day TEXT, kwh REAL, PRIMARY KEY (source, day))")
            tx.executeSql("CREATE TABLE IF NOT EXISTS power (source TEXT, bucket INTEGER, panel1 REAL, panel2 REAL, samples INTEGER, PRIMARY KEY (source, bucket))")
        })
        database = db
    }
    return database
}

function record(source, now, panel1, panel2, energyToday) {
    const bucket = Math.floor(now / interval) * interval
    connection().transaction(function(tx) {
        tx.executeSql("INSERT INTO power VALUES (?, ?, ?, ?, 1) " +
                      "ON CONFLICT(source, bucket) DO UPDATE SET " +
                      "panel1 = power.panel1 + excluded.panel1, " +
                      "panel2 = power.panel2 + excluded.panel2, samples = power.samples + 1",
                      [source, bucket, panel1, panel2])
        if (energyToday > 0) {
            const day = Qt.formatDate(new Date(now), "yyyy-MM-dd")
            tx.executeSql("INSERT INTO daily_yield VALUES (?, ?, ?) " +
                          "ON CONFLICT(source, day) DO UPDATE SET kwh = excluded.kwh",
                          [source, day, energyToday])
        }
    })
}

function recent(source, now) {
    const points = []
    connection().readTransaction(function(tx) {
        const rows = tx.executeSql("SELECT bucket, (panel1 + panel2) / samples AS watts FROM power " +
                                   "WHERE source = ? AND bucket BETWEEN ? AND ? ORDER BY bucket",
                                   [source, now - duration, now]).rows
        for (let i = 0; i < rows.length; ++i)
            points.push(rows.item(i))
    })
    return points
}

function dailyYieldCsv() {
    const lines = []
    connection().readTransaction(function(tx) {
        const rows = tx.executeSql("SELECT source, day, kwh FROM daily_yield ORDER BY day, source").rows
        for (let i = 0; i < rows.length; ++i) {
            const row = rows.item(i)
            let source = row.source
            // Keep a configured address from being interpreted as a spreadsheet formula.
            if (/^[\s=+@-]/.test(source))
                source = "'" + source
            lines.push(row.day + "," + row.kwh + ',"' + source.replace(/"/g, '""') + '"')
        }
    })
    return lines.length ? ["date,energy_kwh,inverter"].concat(lines).join("\r\n") + "\r\n" : ""
}

function clear() {
    connection().transaction(function(tx) {
        tx.executeSql("DELETE FROM power")
        tx.executeSql("DELETE FROM daily_yield")
    })
}
