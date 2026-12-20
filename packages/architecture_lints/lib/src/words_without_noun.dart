/// Words that say how or when, and leave out what. Add one here to ban it.
const wordsWithoutNoun = {
  ...{'at', 'by', 'from', 'to', 'until', 'on', 'out', 'before', 'after'},
  ...{'later', 'early', 'late', 'again', 'back', 'next', 'previous'},
  ...{'first', 'last', 'recent', 'current', 'old', 'new', 'best', 'nearest'},
  ...{'left', 'right', 'other', 'others', 'rest', 'whole', 'all', 'both'},
  ...{'one', 'two', 'three', 'same', 'own', 'known', 'missing', 'wrong'},
  ...{'added', 'asked', 'changed', 'connected', 'dropped', 'edited'},
  ...{'expected', 'faded', 'fingered', 'found', 'given', 'heard', 'kept'},
  ...{'loaded', 'made', 'needed', 'open', 'opened', 'passed', 'picked'},
  ...{'placed', 'played', 'prepared', 'pressed', 'released', 'removed'},
  ...{'saved', 'shown', 'signed', 'started', 'struck', 'used', 'wanted'},
  ...{'written', 'listening', 'playing', 'learning', 'muted'},
  ...{'none', 'some', 'any', 'empty', 'export', 'import'},
};

/// Nouns that fit anything, so they say nothing of what is held. Fine for
/// a one-line closure's parameter, where the call around it says it.
const emptyNouns = {
  ...{'value', 'key', 'data', 'info', 'item', 'entry', 'el', 'val'},
  ...{'obj', 'object', 'temp', 'tmp', 'thing'},
};

/// Clear on their own, whatever the naming rules say. Add one here to allow it.
const wordsFineAlone = {'controller', 'now'};

/// A `bool` asks a question: its name starts with one of these
/// (`isOn`, `hasNotes`, `wasAdded`).
const questionWords = {
  ...{'is', 'has', 'can', 'should', 'was', 'were', 'does', 'did', 'will'},
  'needs',
};

/// One letter that is clear for a number: an index, a coordinate.
const lettersFineForNumbers = {'i', 'x', 'y'};
