# Attendance System: S.V. Institute of Computer Studies (BCA Sem 6-B)

A single web page where students type their **enrollment number** and see their live attendance: overall %, subject-wise and month-wise breakdowns, a calendar, streaks, predictions and a printable report.

- **One file:** `attendance.html` (both logos are embedded inside it). No server, no build step, no database.
- **Monthly views:** buttons for *All time · This month · Previous month*. Every card switches to that month, and a summary card compares this month with the previous month. Predictions always use the whole term, because the 75% rule applies to the term.
- **Day-wise register:** every date shows *only that date's own lectures* (time + subject + P/A/L), read straight from that date's columns in the sheet. No fixed weekly timetable is assumed, so holiday Saturdays, swapped days and extra lectures all show exactly as entered.
- **Leave (`L`):** any cell marked `L` is a leave. Students see their own *Leave record* card (date, time, subject, faculty). Leaves are kept separate: they are not counted as absent and not counted in the %.
- **Faculty leave register:** the *Faculty: leave register* link at the bottom of the page (or the link ending in `#faculty`) shows every leave for the whole class, by student and by date, with month filters, search, print and **Download CSV** (opens in Excel). It is PIN-protected; see section 3.
- **Lookup is by enrollment number only.** If a number isn't in the sheet, nothing is shown.
- **Data:** read straight from the faculty's Google Sheet. It refreshes on page load, every 5 minutes, and whenever the student returns to the tab.
- **Works on:** phones and desktops, light and dark mode, and print / Save as PDF.

---

## For students: the link

**https://shlokpansania-beep.github.io/svics-attendance/**

Share this link in the class group. **Don't share the `attendance.html` file itself**: phones can't load live data from a file. If someone does share the file, it automatically jumps to this link.

**Open it like an app (one-time, optional):**
- **Android (Chrome):** open the link → ⋮ menu → **Add to Home screen**.
- **iPhone (Safari):** open the link → Share button → **Add to Home Screen**.

An "Attendance" icon with the college logo appears on the phone. Tapping it opens straight to the student's attendance, because the page remembers the last enrollment number used.

**Updating the site:** the faculty only update the Google Sheet; students see changes within about 5 minutes. You only need to re-upload `attendance.html` to the GitHub repository (github.com/shlokpansania-beep/svics-attendance) if you change the page itself. Use **Add file → Upload files** on GitHub and it republishes in about a minute.

---

## 1. Publish the Google Sheet

1. Open the attendance workbook in Google Sheets.
2. Go to **File → Share → Publish to web**.
3. Under **Link**, choose **Entire document** and **Web page**, then click **Publish**.
4. Copy the link. It looks like
   `https://docs.google.com/spreadsheets/d/e/2PACX-…/pubhtml`

> Use the **"Publish to web"** link, *not* the normal Share link (the one ending in `/edit`). The page will show an error if it gets the wrong kind of link.

### Why "Entire document" + "Web page"?
The page reads the list of tabs and loads **every tab that looks like an attendance register** ("Dec 2026", "Jan 2027", …). When you add next month's tab, it appears automatically. There's nothing to change in the HTML. Tabs that aren't registers (Dashboard, Master Data, scratch tabs) are ignored.

If you'd rather publish just one tab, choose that tab and **Comma-separated values (.csv)** instead. That link works too.

---

## 2. Sheet layouts that work

**A. Your current register layout (already supported, no changes needed)**

| | | | Date | 1-12-2026(Tuesday) | | | | 2-12-2026(Wednesday) | … |
|---|---|---|---|---|---|---|---|---|---|
| | | | Time | 8:00 - 9:00 | 9:00 - 10:00 | … | | | |
| | | | Subject | DWDM | DWDM | DMM | NS | … | |
| | | | Faculty Name | JBP | JBP | KJP | SSC | … | |
| SR_NO | Enrolment No. | Roll No. | Name of the Student | | | | | | |
| 1 | 24BCA53003 | 24B101 | AJMERI MAHIRHUSEN … | 1 | 1 | 0 | 1 | … | |

- The date cell can be merged across that day's lectures.
- The header rows (college name, mentor, section) are fine. The mentor's name is picked up and shown to the student.

**B. Simple layout** (see `sample_attendance.csv`)

```
Enrollment No, Roll No, Name, 01-12-2026 DWDM, 01-12-2026 NS, 02-12-2026 DMM, …
```

One column per lecture, with the header `DATE SUBJECT`. Several lectures on the same day are fine.

**Cell values**

| Value | Meaning |
|---|---|
| `1` or `P` | Present |
| `0` or `A` | Absent |
| `L` | Leave |
| *(blank)* | Class not held yet (not counted) |

- **Dates:** `1-12-2026`, `01/12/2026`, `2026-12-01`, `01-Dec-2026` are all read day-first (Indian style).
- **Ignored columns:** any column whose header contains *Total, %, Percent, Attendance, Remark, Phone* or *Email* is skipped, so your formula columns don't break anything.

---

## 3. Paste the link and adjust settings

Open `attendance.html` in any text editor (Notepad works). Near the top of the `<script>` section is the **CONFIG** block:

```js
const CONFIG = {
  APP_NAME: "Attendance System",
  COLLEGE: "S.V. Institute of Computer Studies",
  CLASS_NAME: "BCA Semester 6 · Division B",
  SHEET_URL: "https://docs.google.com/…/pubhtml",   // ← paste your link here
  MIN_PERCENT: 75,           // minimum attendance
  WARNING_FROM: 65,          // 65–75% = "Low Attendance", below 65% = "Detention Risk"
  LEAVE_POLICY: "exclude",   // "exclude" | "absent" | "present"
  REFRESH_MINUTES: 5,
  SUBJECT_NAMES: {},        // subjects show as short codes (DWDM, NS, …)
};
```

- **SUBJECT_NAMES:** subjects are shown as the short codes from the sheet. To show a full name for one, add it, e.g. `NS: "Network Security"`.
- **SHEET_URL = ""** (empty) runs **demo mode** with made-up data. You can also add `?demo=1` to the address to preview the demo.
- **TAB_NAME_FILTER:** optional. For example, `"2026|2027"` loads only tabs whose names contain those years.

### Faculty PIN
The default faculty PIN is **`svics2026`**. Only its SHA-256 fingerprint is stored in `CONFIG.FACULTY_PIN_SHA256`. To change it, run this in PowerShell (replace `NEWPIN`):

```powershell
$b=[Text.Encoding]::UTF8.GetBytes("NEWPIN"); -join ([Security.Cryptography.SHA256]::Create().ComputeHash($b) | % { $_.ToString("x2") })
```

Paste the 64-character result into `FACULTY_PIN_SHA256` and re-upload the page. The PIN is a simple lock that stops students casually opening the class list. It is not real security, because the published sheet itself is public (see section 5).

Save the file and refresh the browser.

---

## 4. Host it free

### Option A: Netlify Drop (fastest, about 1 minute)
1. Put `attendance.html` in a folder and **rename it to `index.html`**.
2. Go to **https://app.netlify.com/drop** and drag the folder onto the page.
3. You get a link like `https://random-name.netlify.app`. Sign in to keep it and rename the site.

To update later, drag the folder onto the same site's **Deploys** page.

### Option B: GitHub Pages
1. Create a free account at github.com and click **New repository** (public).
2. Click **Add file → Upload files** and upload `attendance.html`. Rename it to `index.html` if you want the short URL.
3. Go to **Settings → Pages**. Under *Branch*, choose `main` and `/ (root)`, then **Save**.
4. After about a minute the site is live at `https://<username>.github.io/<repo-name>/`.

### Opening it on your own computer
Don't double-click `attendance.html` itself. Browsers block live Google Sheets data for files opened straight from disk, so it would show **Offline** with no data.

Instead, double-click **`Open Attendance.bat`** (keep `local-server.ps1` in the same folder). It starts a tiny local web server using built-in Windows PowerShell, so there's nothing to install, and opens the page in your browser with live data. Keep the black window open while you use it; close it to stop.

Students should always use the hosted link (GitHub Pages / Netlify).

---

## 5. Privacy (please read)

"Publish to web" makes the sheet's contents **public to anyone who has the link**, and the link is inside the HTML. The page itself only ever shows **one student's own data plus the class average**: no other names and no ranks. But a technically curious student could open the raw sheet link and see everyone's attendance.

To limit what's exposed:
- Keep phone numbers, addresses, marks and other personal data **out of the published workbook**. Put them in a separate, unpublished file.
- If the whole class's attendance must stay private, this needs a small backend with logins, which is beyond a single HTML file.

---

## 6. Troubleshooting

| What you see | Fix |
|---|---|
| Shows **Offline** with "opened directly from your computer" | Use `Open Attendance.bat` or the hosted link (see section 4). |
| "returns a web page, not CSV data" | You pasted a normal or editor link. Use **File → Share → Publish to web**. |
| "no attendance register was found" | Check that the header row has an **Enrolment/Enrollment** column and that lecture columns have dates. |
| A student is "not found" | Check that their enrollment number is in the sheet, with no typos. Spaces and upper/lower case don't matter. Roll numbers are not accepted. |
| New marks don't show | Google takes about 1–5 minutes to update published data. Then press the ⟳ button. |
