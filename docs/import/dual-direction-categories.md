# Categories that can be income, expense, or both

A proposal, not a decision. Written after the first real Cashew import, when he
asked for categories to be usable in both directions, with the dual ones marked
by hand rather than guessed. Nothing here is built yet.

## What he asked for

> "التصنيفات اما مصروف او دخل او كلاهما (السماح بالتصنيف المزدوج لبعض الفئات المحددة يدويا)"

Some categories should be able to take an entry in either direction. Which ones
is his call, per category, not something the app infers.

## What a category's type means today

A category carries `type` (`expense` or `income`) in `AppCategory`
(`lib/models/models.dart`) and in the `categories` table (`categories.type`,
default `expense`). It is used for four things, and only four:

1. **Which list a picker offers.** `rootCategoriesForType(type)` filters by it
   (`lib/providers/app_provider.dart:1289`), and every picker goes through that
   or the same filter: the entry sheet, the recurring sheet
   (`recurring_screen.dart:1021,1090,1244`), the budget sheet
   (`budget_screen.dart:685,743`), the wishlist (`wishlist_screen.dart:450`) and
   the card instalment plan (`card_instalments_section.dart:418`).
2. **What the categories screen groups under Expense and Income**
   (`categories_screen.dart:101-102`), and the label on each row (`:215`).
3. **What a new category is created as** (`categories_screen.dart:367-458`), and
   what a subcategory inherits from its parent (`:397`).
4. **What the importers match against** — the Cashew matcher's `_fitsType`
   (`lib/import/import_draft.dart`), and the TrackWallet/Expensy importers'
   `resolveParentCategory(rawName, catType)` (`app_provider.dart:7097`).

**What it does not do: decide the direction of money.** Every total splits on
the transaction's own `type`, never on its category's: `aggregations.dart:111`
counts income and expense from `t.type`. A category's type has never been what
makes an entry an expense.

That is the good news: a "both" category does not change a single figure. What
it changes is which pickers offer it, how the categories screen files it, and
what the importers accept.

## Three ways to do it

**A. A third value: `type = 'both'`.** The column already holds a string, so
nothing about the storage shape changes. Every filter that asks for `'expense'`
or `'income'` becomes "expense, or both" / "income, or both". One new value, one
migration, no new column.

**B. A separate flag: `allow_both` next to the existing type.** The category
keeps its primary direction and gains permission to appear in the other list.
Two fields describe one idea, and every reader has to check both; more places to
get wrong, and a row can end up in a state the UI cannot express
(`type=income, allow_both=true, used as expense`).

**C. A set of allowed directions per category.** The most expressive and the
most work: a join table, a migration, and every reader learning a new shape, for
a distinction he did not ask for.

**Recommendation: A.** It is the smallest change that says what he asked, it
cannot represent a contradictory state, and it leaves the money math alone.

## What A touches

| Where | Change | Risk |
| --- | --- | --- |
| `categories.type` | Accept `'both'`; schema 45 → 46 | Low. No data rewrite; existing rows keep their value. |
| `rootCategoriesForType` and the five pickers above | Offer `'both'` in both lists | Low. One shared helper, then the call sites follow. |
| `categories_screen` grouping and the row label | A third group, or the category shown in both | Medium: it is the one place a both-category appears twice on screen, and he has to see why. |
| Category create/edit sheet | A third option in the direction control | Low. |
| Subcategories | Inherit the parent's value, including `both` | Low, but a both-parent with expense-only children needs a rule. |
| Import matchers (`_fitsType`, `resolveParentCategory`) | Accept `both` for either direction | Low; the matcher only proposes, he confirms. |
| Backup and restore | Older builds restoring a backup containing `both` | Medium: an old build would treat it as neither and hide it from pickers. Needs a restore guard or a documented minimum version. |
| Budgets | A both-category could hold a budget | **Decision needed.** A budget is a spending limit; letting an income entry eat it is a rule change. |
| Analysis, category totals | A both-category's row would mix income and expense | **Decision needed.** Today a category's totals are summed by transaction type, so the row would need to split, or the screen shows two figures. |

## Decided

Option A is approved, and these three were answered by main on his behalf on
Dec 22, 2026, so they are settled rather than open:

1. **Which categories are both.** His own choice, made in the app when he edits
   a category. Nothing is both by default, and it is not a question put to him
   now - the app asks at the moment he decides.
2. **A both-category holds no budget, for now.** A budget is a spending limit,
   and the budget sheet keeps offering expense-only categories until he says
   otherwise.
3. **Analysis shows a row per direction, never one net figure** - a net figure
   is the one thing that would hide the split.

## Order of work

1. Schema and model (45 → 46), with the migration tested against a copy of an
   old database.
2. The pickers and the category sheet, so a both-category can be created and
   used.
3. The categories screen's third group.
4. Analysis and budget rules, only after his answers above.
5. The restore guard for older builds.

Each step is its own build with frames, as everything else ships.
