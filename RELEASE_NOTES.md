## Qirsh 1.21.4.0.123 "Years of Data"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The books you already keep come across**

- Backup gains an import for a Cashew export: pick the CSV and the app reads it into a draft - accounts, categories, amounts, dates and notes - without writing anything yet.

**Nothing is saved until every line has a category**

- The review screen puts every line in front of you: what matched, what needs your call, what is left out. Import stays closed while a single line has no category, so a guess never becomes a row in your ledger.

**What you filed before teaches it**

- A line whose words you have used before goes to the category you filed it under last time, so the matcher gets more of them right the longer you have used the app.

**An account it has never seen is offered as a new one**

- Accounts in the file this app does not have are listed as new, the ones it has are marked as here, and lines in another currency are counted for you with a note that they convert at today's rate.

## Qirsh 1.21.3.0.122 "The Dot Tells"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A dot beside the version**

- On Home under the date, and beside the version number in Settings: a dot and one word that say where this build stands against the newest one the app has seen.

**Green, amber, red**

- Green and "Latest version" when this is the newest build, amber and "Update available" one build behind, red and "Outdated" two or more behind. The two versions are compared by their last number, the build number, so the answer does not rest on a releases list that never holds the build that is running.

**Tap it to check now**

- A tap on the dot asks the release feed at once, past the six-hour window, and opens the update card when there is something newer. Until now the only check was the automatic one, and there was no way to ask.

**A failed check buys no silence**

- The six hours used to start when the app asked, so a check that failed still bought six hours of quiet. The window now starts only when the feed answered: a failed check leaves the next one free to run at once.

## Qirsh 1.21.2.0.121 "Half Past"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**The fee, under the amount**

- A transaction row carries its fee chip directly beneath the amount, aligned with it, instead of under the description. It stays a quiet tab in the fee colour, and it lives in the shared row, so every screen that shows a transaction reads the same.

**The dial is one colour**

- The hand is a plain line with only the pivot dot at the centre, the active number no longer carries a dark square inside its accent block, and the number, the ring and the hand are one accent.

**The time has a period**

- An AM/PM control sits beside the time, in the app's language. The sheet shows twelve hours and stores the twenty-four hour value, and the ring and the hand follow the period.

**The transfer form is four things**

- The description row and the transfer fee row are gone. The fee lives on the amount card, so it is entered one way and one way only: the amount with its fee and date, then From, then To.

## Qirsh 1.21.1.0.120 "Every Line Holds"

Personal Android build (arm64 release APK). Installs over the previous build and keeps your data. Fork of [mina-android/Expensy](https://github.com/mina-android/Expensy), GPL-3.0, original attribution kept.

**A bill can be deleted again**

- A bill that had someone else's part on it refused to delete. Every one of them. The share lines now go with the bill, and the undo bar and the Trash screen bring them back with it, receivable and all.

**A category that still has entries is moved, not deleted**

- Deleting a subcategory now asks where its entries should go, exactly as a parent category does. Before, it deleted the subcategory and left its entries naming something that was gone: the colour left the row, the spending fell out of the budget above it, and the Analysis screen quietly moved it to Other.

**Deleting a person leaves the bill standing**

- A bill that named someone keeps its line and the name, and drops the link to a person who is no longer there, instead of pointing at nothing.

**Deletes go in the right order**

- A circle, a recurring plan and a lend record now remove what belongs to them before they go, and deleting an account takes the share lines of its bills with it. Nothing is left pointing at something that is gone.

**The Data integrity tile counts every link**

- Four links it used to skip are counted now, so the number it shows is the whole number.
- The count is read once when the app starts, so the tile carries it without being opened. It stays quiet while it is zero.
