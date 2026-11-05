import '../../models/question.dart';

const List<Question> dbmsQuestions = [
  Question(
    id: 'db-01',
    subjectId: 'dbms',
    topic: 'Keys',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What property uniquely identifies each row in a relational table?',
    options: ['Primary key', 'Foreign key', 'View', 'Index only'],
    correctIndex: 0,
    explanation:
        'A primary key constraint requires each row to have a unique, non-null identifier.',
  ),
  Question(
    id: 'db-02',
    subjectId: 'dbms',
    topic: 'SQL',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'Which SQL clause filters rows before grouping?',
    options: ['HAVING', 'WHERE', 'ORDER BY', 'GROUP BY'],
    correctIndex: 1,
    explanation:
        'WHERE filters input rows before grouping and aggregation; HAVING filters groups afterward.',
  ),
  Question(
    id: 'db-03',
    subjectId: 'dbms',
    topic: 'Joins',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What does an INNER JOIN return?',
    options: [
      'All rows from only the left input',
      'All possible row pairs',
      'Rows with matching join values in both inputs',
      'Only rows with NULL join values',
    ],
    correctIndex: 2,
    explanation:
        'An inner join includes row pairs that satisfy the join condition.',
  ),
  Question(
    id: 'db-04',
    subjectId: 'dbms',
    topic: 'Normalization',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'Which anomaly is normalization intended to help reduce?',
    options: [
      'Network packet loss',
      'CPU scheduling starvation',
      'Deadlock in every transaction',
      'Insert, update, and delete anomalies',
    ],
    correctIndex: 3,
    explanation:
        'Decomposing poorly structured relations can reduce redundant data and modification anomalies.',
  ),
  Question(
    id: 'db-05',
    subjectId: 'dbms',
    topic: 'Transactions',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What does the atomicity property of ACID mean?',
    options: [
      'A transaction happens entirely or has no effect',
      'Transactions always run in alphabetical order',
      'Every read sees the newest possible value',
      'Committed data is stored in multiple regions',
    ],
    correctIndex: 0,
    explanation:
        'Atomicity treats a transaction as one unit: all its operations commit, or its effects are rolled back.',
  ),
  Question(
    id: 'db-06',
    subjectId: 'dbms',
    topic: 'Indexes',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What is a common trade-off of adding a database index?',
    options: [
      'Faster writes with no storage cost',
      'Faster reads for indexed access, with extra storage and write maintenance',
      'Removal of the need for constraints',
      'Guaranteed constant-time queries',
    ],
    correctIndex: 1,
    explanation:
        'Indexes can accelerate lookups but occupy storage and must be maintained as data changes.',
  ),
  Question(
    id: 'db-07',
    subjectId: 'dbms',
    topic: 'Foreign keys',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What does a foreign key constraint primarily enforce?',
    options: [
      'Uniqueness of every column',
      'A particular physical row order',
      'Referential integrity between related rows',
      'That every value is numeric',
    ],
    correctIndex: 2,
    explanation:
        'A foreign key ensures referenced values correspond to a candidate key in the related table, subject to NULL rules.',
  ),
  Question(
    id: 'db-08',
    subjectId: 'dbms',
    topic: 'Isolation',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'Which isolation phenomenon occurs when a transaction rereads a row and sees a value changed by another committed transaction?',
    options: [
      'Dirty read',
      'Lost update',
      'Phantom only',
      'Non-repeatable read',
    ],
    correctIndex: 3,
    explanation:
        'A non-repeatable read occurs when the same row yields a different committed value on a later read.',
  ),
  Question(
    id: 'db-09',
    subjectId: 'dbms',
    topic: 'Recovery',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'In write-ahead logging, what must happen before a modified data page is written to disk?',
    options: [
      'The corresponding log record must be made durable',
      'Every table must be reorganized',
      'The transaction must be read-only',
      'All indexes must be dropped',
    ],
    correctIndex: 0,
    explanation:
        'Write-ahead logging persists the necessary log record before the data page so recovery can redo or undo changes.',
  ),
  Question(
    id: 'db-10',
    subjectId: 'dbms',
    topic: 'Serializability',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'For a conflict-serializable schedule, what must its precedence graph contain?',
    options: [
      'Exactly one vertex',
      'No directed cycle',
      'A self-loop for every transaction',
      'Only edges from later transactions to earlier ones',
    ],
    correctIndex: 1,
    explanation:
        'A schedule is conflict-serializable if and only if its precedence graph is acyclic.',
  ),
  Question(
    id: 'db-13',
    subjectId: 'dbms',
    topic: 'SQL pattern matching',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'In a SQL LIKE pattern, what does the percent sign (%) match?',
    options: [
      'Exactly one character',
      'A literal percent sign in every dialect',
      'Zero or more characters',
      'Only a digit',
    ],
    correctIndex: 2,
    explanation:
        'The LIKE wildcard % matches a sequence of zero or more characters; underscore commonly matches one character.',
  ),
  Question(
    id: 'db-14',
    subjectId: 'dbms',
    topic: 'NULL semantics',
    difficulty: 'Easy',
    type: 'MCQ',
    text:
        'Which predicate correctly tests whether a SQL column has no value (NULL)?',
    options: [
      'column = NULL',
      'column == NULL',
      'column EQUALS NULL',
      'column IS NULL',
    ],
    correctIndex: 3,
    explanation:
        'SQL uses IS NULL because NULL represents unknown or absent information and ordinary equality comparisons yield UNKNOWN.',
  ),
  Question(
    id: 'db-20',
    subjectId: 'dbms',
    topic: 'Relational decomposition',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What does a lossless-join decomposition guarantee?',
    options: [
      'Every decomposed relation has no indexes',
      'Joining the decomposed relations reconstructs exactly the original relation',
      'All functional dependencies are automatically preserved',
      'The number of tuples always decreases',
    ],
    correctIndex: 1,
    explanation:
        'A lossless decomposition avoids spurious tuples and preserves the original relation when its components are joined.',
  ),
  Question(
    id: 'db-21',
    subjectId: 'dbms',
    topic: 'Functional dependencies',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'What is the attribute closure X⁺ with respect to a set of functional dependencies?',
    options: [
      'The set of all candidate keys in the schema',
      'The set of attributes not functionally related to X',
      'The set of attributes functionally determined by X',
      'The set of tuples that contain NULL',
    ],
    correctIndex: 2,
    explanation:
        'X⁺ contains X and every attribute that can be inferred to depend on X using the given functional dependencies.',
  ),
  Question(
    id: 'db-26',
    subjectId: 'dbms',
    topic: 'Locking protocols',
    difficulty: 'Hard',
    type: 'MCQ',
    text: 'What is the defining property of two-phase locking (2PL)?',
    options: [
      'A transaction must use exactly two locks',
      'All locks are released before any are acquired',
      'Only read locks are permitted',
      'A growing phase acquires locks and a shrinking phase releases them, with no later acquisitions',
    ],
    correctIndex: 3,
    explanation:
        'Under 2PL, once a transaction releases a lock it cannot acquire another; the protocol ensures conflict serializability.',
  ),
];
