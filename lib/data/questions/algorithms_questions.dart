import '../../models/question.dart';

const List<Question> algorithmsQuestions = [
  Question(
    id: 'alg-01',
    subjectId: 'algorithms',
    topic: 'Asymptotic analysis',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What does Big-O notation describe?',
    options: [
      'An exact running time in seconds',
      'An asymptotic upper bound on growth',
      'Only the best-case time',
      'The amount of source code',
    ],
    correctIndex: 1,
    explanation:
        'Big-O bounds the growth of a function from above up to constant factors for sufficiently large inputs.',
  ),
  Question(
    id: 'alg-02',
    subjectId: 'algorithms',
    topic: 'Searching',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What prerequisite does binary search have on a standard array?',
    options: [
      'The array must contain distinct values',
      'The array length must be a power of two',
      'The array must contain only positive values',
      'The elements must be sorted by the searched order',
    ],
    correctIndex: 3,
    explanation:
        'Binary search discards half the search interval based on order, so the data must be sorted.',
  ),
  Question(
    id: 'alg-03',
    subjectId: 'algorithms',
    topic: 'Sorting',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is the worst-case time complexity of merge sort?',
    options: ['O(n log n)', 'O(n²)', 'O(log n)', 'O(1)'],
    correctIndex: 0,
    explanation:
        'Merge sort divides the input into logarithmically many levels and merges a total of n elements per level.',
  ),
  Question(
    id: 'alg-04',
    subjectId: 'algorithms',
    topic: 'Divide and conquer',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'Which strategy best describes divide and conquer?',
    options: [
      'Always choose the locally smallest next item',
      'Split into smaller subproblems, solve them, then combine results',
      'Enumerate every possible solution',
      'Store only the most recent input',
    ],
    correctIndex: 1,
    explanation:
        'Divide-and-conquer algorithms recursively solve smaller instances and combine their solutions.',
  ),
  Question(
    id: 'alg-05',
    subjectId: 'algorithms',
    topic: 'Greedy algorithms',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'What must be established to justify a greedy algorithm for a problem?',
    options: [
      'That every input has a unique answer',
      'That recursion is impossible',
      'A greedy-choice property and suitable optimal substructure',
      'That the input is always sorted',
    ],
    correctIndex: 2,
    explanation:
        'A correctness proof typically shows locally optimal choices can lead to a global optimum and that subproblems retain optimal structure.',
  ),
  Question(
    id: 'alg-06',
    subjectId: 'algorithms',
    topic: 'Dynamic programming',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'Dynamic programming is especially useful when a problem has which properties?',
    options: [
      'Only independent subproblems',
      'No repeated computations',
      'A fixed input size of one',
      'Overlapping subproblems and optimal substructure',
    ],
    correctIndex: 3,
    explanation:
        'DP stores or reuses solutions to overlapping subproblems while building an optimal solution from smaller ones.',
  ),
  Question(
    id: 'alg-07',
    subjectId: 'algorithms',
    topic: 'Graph algorithms',
    difficulty: 'Medium',
    type: 'MCQ',
    text:
        'Which algorithm finds shortest paths from one source when all edge weights are nonnegative?',
    options: [
      'Dijkstra’s algorithm',
      'Depth-first search',
      'Kruskal’s algorithm',
      'Topological sort',
    ],
    correctIndex: 0,
    explanation:
        'Dijkstra’s algorithm repeatedly finalizes the nearest unsettled vertex and requires nonnegative edge weights.',
  ),
  Question(
    id: 'alg-08',
    subjectId: 'algorithms',
    topic: 'Graph algorithms',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'What does Bellman–Ford handle that Dijkstra’s algorithm does not generally handle correctly?',
    options: [
      'Unweighted graphs',
      'Negative edge weights, provided there is no reachable negative cycle for finite shortest paths',
      'Disconnected vertices',
      'Directed edges',
    ],
    correctIndex: 1,
    explanation:
        'Bellman–Ford supports negative edges and can detect reachable negative cycles; Dijkstra assumes nonnegative weights.',
  ),
  Question(
    id: 'alg-09',
    subjectId: 'algorithms',
    topic: 'Minimum spanning trees',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'What does Kruskal’s algorithm construct in a connected, weighted, undirected graph?',
    options: [
      'A shortest-path tree from every source',
      'A maximum flow',
      'A minimum spanning tree',
      'A topological ordering',
    ],
    correctIndex: 2,
    explanation:
        'Kruskal sorts edges and adds those that connect different components until a spanning tree is formed.',
  ),
  Question(
    id: 'alg-10',
    subjectId: 'algorithms',
    topic: 'Complexity theory',
    difficulty: 'Hard',
    type: 'MCQ',
    text: 'What does it mean for a decision problem to be in NP?',
    options: [
      'It cannot be solved by any algorithm',
      'It has a polynomial-time deterministic solution',
      'It requires exponential space',
      'A proposed yes-certificate can be verified in polynomial time',
    ],
    correctIndex: 3,
    explanation:
        'NP consists of decision problems whose yes-instances have certificates verifiable in polynomial time.',
  ),
  Question(
    id: 'algorithms-13',
    subjectId: 'algorithms',
    topic: 'Asymptotic analysis',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'In Asymptotic analysis, what best describes Big-Omega notation?',
    options: [
      'Builds candidate solutions incrementally and abandons choices that cannot lead to a valid result',
      'Finds a target in a sorted sequence by repeatedly halving the candidate interval',
      'An asymptotic lower bound on growth up to a constant factor',
      'Allows a globally optimal solution to be built from locally optimal choices',
    ],
    correctIndex: 2,
    explanation:
        'This tests the definition of Big-Omega notation: an asymptotic lower bound on growth up to a constant factor.',
  ),
  Question(
    id: 'algorithms-14',
    subjectId: 'algorithms',
    topic: 'Recurrences',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'In Recurrences, what best describes Master theorem?',
    options: [
      'Rearranges elements around a pivot so values fall on the appropriate side',
      'The recursive formulation repeatedly solves the same smaller instances',
      'Orders a directed acyclic graph so every edge points forward',
      'A method for solving certain divide-and-conquer recurrences of the form T(n)=aT(n/b)+f(n)',
    ],
    correctIndex: 3,
    explanation:
        'This tests the definition of Master theorem: a method for solving certain divide-and-conquer recurrences of the form T(n)=aT(n/b)+f(n).',
  ),
  Question(
    id: 'algorithms-20',
    subjectId: 'algorithms',
    topic: 'Greedy methods',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'In Greedy methods, what best describes Greedy-choice property?',
    options: [
      'An optimal solution can be composed from optimal solutions to subproblems',
      'Allows a globally optimal solution to be built from locally optimal choices',
      'Computes single-source shortest paths and can detect reachable negative-weight cycles',
      'An asymptotic upper bound on growth up to a constant factor',
    ],
    correctIndex: 1,
    explanation:
        'This tests the definition of Greedy-choice property: allows a globally optimal solution to be built from locally optimal choices.',
  ),
  Question(
    id: 'algorithms-23',
    subjectId: 'algorithms',
    topic: 'Graphs',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'In Graphs, what best describes Breadth-first search?',
    options: [
      'Finds shortest paths by edge count in an unweighted graph',
      'The recursive formulation repeatedly solves the same smaller instances',
      'Connects all vertices of a connected weighted undirected graph with minimum total edge weight',
      'An asymptotic lower bound on growth up to a constant factor',
    ],
    correctIndex: 0,
    explanation:
        'This tests the definition of Breadth-first search: finds shortest paths by edge count in an unweighted graph.',
  ),
  Question(
    id: 'algorithms-29',
    subjectId: 'algorithms',
    topic: 'Algorithm design',
    difficulty: 'Hard',
    type: 'MCQ',
    text: 'In Algorithm design, what best describes Backtracking?',
    options: [
      'Computes single-source shortest paths and can detect reachable negative-weight cycles',
      'An asymptotically tight bound that is both an upper and lower bound',
      'Builds candidate solutions incrementally and abandons choices that cannot lead to a valid result',
      'Rearranges elements around a pivot so values fall on the appropriate side',
    ],
    correctIndex: 2,
    explanation:
        'This tests the definition of Backtracking: builds candidate solutions incrementally and abandons choices that cannot lead to a valid result.',
  ),
];
