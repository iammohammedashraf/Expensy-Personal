// What a screen prints in place of a figure when balances are hidden.
//
// The spaces are no-break because the mask is one token: with a plain space a
// narrow column breaks the line between two dots and leaves a single dot alone
// on the next line, and in Arabic bidi can reorder the dots inside the run so
// the mask reads in the wrong order. Non-breaking spaces keep it whole, and
// keep it whole in the same way on every screen that hides a figure.
//
// It lives here, rather than beside one widget, because there used to be four
// shapes of this mask in the app - three dots, four on the balance card, six on
// the worth card, and one unspaced six - and a screen that hides a figure has to
// print the same one as the screen beside it.
const String kHiddenAmount = '•\u00A0•\u00A0•';
