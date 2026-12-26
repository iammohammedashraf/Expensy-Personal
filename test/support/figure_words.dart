// The words the figures line carries, as the line carries them.
//
// The line under the account's answer joins a label to its figure with a
// no-break space so the pair wraps together, and it makes the label's own
// spaces no-break for the same reason. A test that looks a label up has to ask
// for the same string the span builds, which is this: the label with every
// space replaced by a no-break space.
//
// The point is that the transformation lives here, in one place, and the tests
// assert against what is actually drawn. When a label changes, the finder
// changes with it and the test fails honestly, instead of passing because it
// stopped looking for the real string.
String figureWords(String label) => label.replaceAll(' ', '\u00A0');
