// What a screen prints in place of a figure when balances are hidden.
//
// The spaces are no-break because the mask is one token: with a plain space a
// narrow column breaks between two dots and leaves one alone on the next line,
// and in Arabic bidi can reorder the dots inside the run.
const String kHiddenAmount = '•\u00A0•\u00A0•';
