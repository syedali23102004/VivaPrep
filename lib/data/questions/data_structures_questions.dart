import '../../models/question.dart';

const List<Question> dataStructuresQuestions = [
  Question(
    id: 'ds-01',
    subjectId: 'data-structures',
    topic: 'Arrays',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is the time complexity of accessing an array element by index?',
    options: ['O(n)', 'O(log n)', 'O(n log n)', 'O(1)'],
    correctIndex: 3,
    explanation:
        'Array elements are stored contiguously, so the address is calculated directly from the index.',
  ),
  Question(
    id: 'ds-02',
    subjectId: 'data-structures',
    topic: 'Stacks',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'Which principle does a stack follow?',
    options: ['FIFO', 'LIFO', 'Random access', 'Priority first'],
    correctIndex: 1,
    explanation:
        'A stack is last-in, first-out: the most recently pushed item is the first one popped.',
  ),
  Question(
    id: 'ds-03',
    subjectId: 'data-structures',
    topic: 'Queues',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'In a standard queue, where is a new element inserted?',
    options: ['At the front', 'At either end', 'At the rear', 'At the middle'],
    correctIndex: 2,
    explanation:
        'Enqueue inserts at the rear; dequeue removes from the front, preserving FIFO order.',
  ),
  Question(
    id: 'ds-04',
    subjectId: 'data-structures',
    topic: 'Linked lists',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'What is the time complexity of inserting a node after a known node in a singly linked list?',
    options: ['O(1)', 'O(log n)', 'O(n)', 'O(n log n)'],
    correctIndex: 0,
    explanation:
        'Once the node is known, insertion only changes a constant number of links.',
  ),
  Question(
    id: 'ds-05',
    subjectId: 'data-structures',
    topic: 'Binary search trees',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'What is the worst-case search time in an unbalanced binary search tree?',
    options: ['O(1)', 'O(n)', 'O(log n)', 'O(n log n)'],
    correctIndex: 1,
    explanation:
        'A BST can degenerate into a chain, requiring a scan of all n nodes.',
  ),
  Question(
    id: 'ds-06',
    subjectId: 'data-structures',
    topic: 'Heaps',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'In a max-heap, what is guaranteed about the root?',
    options: [
      'It is the smallest element',
      'It is the median element',
      'It is always a leaf',
      'It is the largest element',
    ],
    correctIndex: 3,
    explanation:
        'The max-heap property requires each parent to be at least as large as its children.',
  ),
  Question(
    id: 'ds-07',
    subjectId: 'data-structures',
    topic: 'Hash tables',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What is a collision in a hash table?',
    options: [
      'The table has no empty slots',
      'Two keys produce the same hash-table index',
      'A key cannot be compared',
      'A key is deleted twice',
    ],
    correctIndex: 1,
    explanation:
        'A collision occurs when distinct keys map to the same bucket or slot.',
  ),
  Question(
    id: 'ds-08',
    subjectId: 'data-structures',
    topic: 'AVL trees',
    difficulty: 'Hard',
    type: 'MCQ',
    text: 'What balance-factor values are allowed at each node in an AVL tree?',
    options: ['Only 0', '−2 through 2', '−1, 0, or 1', 'Any integer'],
    correctIndex: 2,
    explanation:
        'An AVL node keeps its left and right subtree heights within one of each other.',
  ),
  Question(
    id: 'ds-09',
    subjectId: 'data-structures',
    topic: 'Graphs',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'Which data structure is commonly used to implement breadth-first search?',
    options: ['Stack', 'Max-heap', 'Disjoint-set forest', 'Queue'],
    correctIndex: 3,
    explanation:
        'A FIFO queue visits vertices in increasing order of their distance in edges from the start.',
  ),
  Question(
    id: 'ds-10',
    subjectId: 'data-structures',
    topic: 'Disjoint sets',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'With path compression and union by rank, what is the amortized cost per disjoint-set operation?',
    options: [
      'O(α(n)) amortized',
      'O(log n) amortized',
      'Θ(1) worst case',
      'O(n) amortized',
    ],
    correctIndex: 0,
    explanation:
        'The inverse Ackermann function α(n) grows so slowly that it is effectively constant for practical inputs.',
  ),
  Question(
    id: 'ds-13',
    subjectId: 'data-structures',
    topic: 'Trees',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'In a rooted tree, what is a leaf node?',
    options: [
      'The root node only',
      'A node with exactly one child',
      'A node with no children',
      'Any node on the longest path',
    ],
    correctIndex: 2,
    explanation:
        'A leaf is a node with no children; a root can also be a leaf when the tree has one node.',
  ),
  Question(
    id: 'ds-17',
    subjectId: 'data-structures',
    topic: 'Tries',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What kind of query is a trie particularly suited to support?',
    options: [
      'Finding the median of arbitrary numeric data',
      'Finding a minimum spanning tree',
      'Searching strings by prefix',
      'Sorting a linked list in constant time',
    ],
    correctIndex: 2,
    explanation:
        'A trie shares nodes for common prefixes, making prefix lookup efficient in terms of the queried string length.',
  ),
  Question(
    id: 'ds-23',
    subjectId: 'data-structures',
    topic: 'Binary heaps',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'In a zero-indexed array representation of a binary heap, what is the left child index of a node at index i?',
    options: ['2i + 1', '2i', 'i + 1', '⌊i / 2⌋'],
    correctIndex: 0,
    explanation:
        'For a zero-indexed heap array, the left and right child indices are 2i + 1 and 2i + 2.',
  ),
  Question(
    id: 'ds-24',
    subjectId: 'data-structures',
    topic: 'Deques',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'Which operations does a deque support at both ends?',
    options: [
      'Insertion only at the front',
      'Insertion and removal at the front and rear',
      'Removal only at the rear',
      'Access only by sorted key',
    ],
    correctIndex: 1,
    explanation:
        'A double-ended queue supports adding and removing elements at either end.',
  ),
  Question(
    id: 'ds-26',
    subjectId: 'data-structures',
    topic: 'Red-black trees',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'What upper bound on height is guaranteed for a red-black tree with n internal nodes?',
    options: [
      'At most n / 2',
      'At most √n',
      'At most log₂(log₂ n)',
      'At most 2 log₂(n + 1)',
    ],
    correctIndex: 3,
    explanation:
        'Red-black invariants ensure the longest root-to-leaf path is no more than twice the shortest, giving height at most 2 log₂(n + 1).',
  ),
];
