# PTE Practice for iOS

Open PTEPractice.xcodeproj in Xcode 16 or newer. Select the shared PTEPractice scheme and an iPhone simulator running iOS 16 or later. Press Command-R to run or Command-U to run the hosted XCTest suite. For a device, select a team and a unique bundle identifier. No API key or backend is required.

## Practice

Open Plan for the [30-day study schedule](STUDY_PLAN.md) and graded daily sets. The 80–85 overall target is a goal, not a score estimate. Progress is saved on completion of each set.

- Today shows daily progress and a 40-minute mini mock with one exercise from each of 11 formats. This is a practice timer, not an official exam schedule.
- Practice lets you search by task type and start individual exercises or shuffled rounds.
- Review contains bookmarks and items whose most recent answer needs work.
- Progress shows local attempts, coverage, daily goal and voice speed. The new journal starts fresh because the prototype kept only aggregate totals.
- The 18 original Swift sample questions are mapped in Questions.swift alongside 48 original items and 90 additional graded exercises in TopicBank.swift. Keep IDs stable when adding more items. Do not reorder the original bank because its IDs use the original index.

## How feedback works

Multiple choice and ordering use exact matches. Dictation compares word sequences ignoring case and punctuation. Speaking and long writing use self-review only and never affect automatic accuracy. Listening uses a system English voice. This independent study aid does not predict Pearson scores or reproduce a full official test.

Audio is recorded only when requested, stored temporarily on device and deleted on normal question exit. Typed responses are not archived. Practice history and preferences use UserDefaults. Leaving a round ends it.

## CI

The iOS workflow builds for an available iPhone simulator and runs hosted tests. Open the Actions tab to download the Tests.xcresult artifact when available. No device signing credentials are needed.

## Manual checks

Try a spoken response with microphone access granted and denied. Replay a recording before continuing. Check the listening transcript after submission. Save a question and relaunch. Miss an item, retry correctly and confirm it leaves Review. Background a timed session and verify the remaining time.

## Interface

Adapted from the [Cookd case study](https://www.behance.net/gallery/259010263/Cookd-UXUI-Case-Study-for-an-Exam-Prep-App) for PTE practice. Anton is bundled under the SIL Open Font License (OFL.txt). Home shows a Monday-first activity strip, optional exam countdown and the first unfinished plan day. Skills filters by unique exercises explored. Practice holds the mock library and the 30-day plan. Review holds retries and saved exercises. Profile includes local preferences.
