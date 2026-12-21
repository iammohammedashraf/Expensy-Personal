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
