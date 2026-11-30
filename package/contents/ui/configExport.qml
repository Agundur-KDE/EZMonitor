import QtQuick
import QtQuick.Controls as Controls
import QtQuick.Dialogs
import QtQuick.Layouts
import org.kde.kcmutils as KCM
import org.kde.plasma.plasma5support as Plasma5Support
import "PowerHistory.js" as PowerHistory

KCM.SimpleKCM {
    id: page

    property string message: ""
    property string csv: ""
    property bool exporting: false

    function shellQuote(text) {
        return "'" + text.replace(/'/g, "'\\''") + "'"
    }

    function chooseFile() {
        try {
            csv = PowerHistory.dailyYieldCsv()
            if (!csv) {
                message = i18n("No daily yields have been recorded yet.")
                return
            }
            message = ""
            saveDialog.open()
        } catch (error) {
            console.warn("EZMonitor CSV:", error)
            message = i18n("Could not read the local history.")
        }
    }

    FileDialog {
        id: saveDialog
        title: i18n("Save daily yields as CSV")
        fileMode: FileDialog.SaveFile
        defaultSuffix: "csv"
        nameFilters: [i18n("CSV files (*.csv)")]
        onAccepted: {
            const url = selectedFile.toString()
            if (!url.startsWith("file:///")) {
                page.message = i18n("Choose a local file.")
                return
            }
            const path = decodeURIComponent(url.slice(7))
            if (path.includes("\u0000")) {
                page.message = i18n("Choose a valid file name.")
                return
            }

            // Use a sibling temporary file so a failed write leaves the destination intact.
            const script = 'tmp=$(mktemp -- "$1.ezmonitor.XXXXXX") || exit 1; ' +
                           'trap \'rm -f -- "$tmp"\' EXIT; ' +
                           'printf "%s" "$2" > "$tmp" && mv -fT -- "$tmp" "$1"'
            page.exporting = true
            writer.connectSource("/bin/sh -c " + page.shellQuote(script) +
                                 " ezmonitor " + page.shellQuote(path) + " " + page.shellQuote(page.csv))
        }
    }

    Controls.Dialog {
        id: deleteDialog
        title: i18n("Delete the local history?")
        modal: true
        anchors.centerIn: parent
        standardButtons: Controls.Dialog.Yes | Controls.Dialog.Cancel

        Controls.Label {
            width: page.width * 0.7
            wrapMode: Text.Wrap
            text: i18n("This permanently deletes the power history and daily yields for all inverters. Recording resumes with the next measurement.")
        }

        onAccepted: {
            try {
                PowerHistory.clear()
                page.message = i18n("Local history deleted.")
            } catch (error) {
                console.warn("EZMonitor history deletion:", error)
                page.message = i18n("Could not delete the local history.")
            }
        }
    }

    Plasma5Support.DataSource {
        id: writer
        engine: "executable"
        onNewData: (sourceName, data) => {
            disconnectSource(sourceName)
            page.exporting = false
            page.message = data["exit code"] === 0
                           ? i18n("Daily yields exported.")
                           : i18n("Could not save the CSV file.")
        }
    }

    ColumnLayout {
        Controls.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            text: i18n("Export all saved daily yields with date, energy in kWh, and inverter address.")
        }

        Controls.Button {
            text: i18n("Export daily yields as CSV…")
            icon.name: "document-export"
            enabled: !page.exporting
            onClicked: page.chooseFile()
        }

        Controls.Button {
            text: i18n("Delete local history…")
            icon.name: "edit-delete"
            enabled: !page.exporting
            onClicked: deleteDialog.open()
        }

        Controls.Label {
            Layout.fillWidth: true
            wrapMode: Text.Wrap
            visible: text.length > 0
            text: page.message
        }
    }
}
