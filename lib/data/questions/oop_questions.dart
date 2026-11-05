import '../../models/question.dart';

const List<Question> oopQuestions = [
  Question(
    id: 'oop-01',
    subjectId: 'oop',
    topic: 'Encapsulation',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is encapsulation in object-oriented programming?',
    options: [
      'Combining data and methods while controlling access',
      'Creating many subclasses',
      'Executing methods in parallel',
      'Converting source code to machine code',
    ],
    correctIndex: 0,
    explanation:
        'Encapsulation bundles state with its operations and exposes a controlled interface.',
  ),
  Question(
    id: 'oop-02',
    subjectId: 'oop',
    topic: 'Inheritance',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What does inheritance primarily let a class do?',
    options: [
      'Hide all of its methods',
      'Reuse and extend behavior from another class',
      'Instantiate an interface directly',
      'Prevent polymorphism',
    ],
    correctIndex: 1,
    explanation:
        'A derived class can reuse and specialize the state or behavior of its base class.',
  ),
  Question(
    id: 'oop-03',
    subjectId: 'oop',
    topic: 'Polymorphism',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is runtime polymorphism commonly achieved through?',
    options: [
      'A static variable',
      'Constructor overloading alone',
      'Method overriding and dynamic dispatch',
      'A private field',
    ],
    correctIndex: 2,
    explanation:
        'Dynamic dispatch selects an overridden implementation based on the object’s runtime type.',
  ),
  Question(
    id: 'oop-04',
    subjectId: 'oop',
    topic: 'Abstraction',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What is the main purpose of abstraction?',
    options: [
      'Store every field publicly',
      'Avoid defining interfaces',
      'Duplicate code between classes',
      'Expose essential operations while hiding implementation details',
    ],
    correctIndex: 3,
    explanation:
        'Abstraction presents a useful contract without requiring users to depend on internal implementation.',
  ),
  Question(
    id: 'oop-05',
    subjectId: 'oop',
    topic: 'Method overloading',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'How are overloaded methods typically distinguished by the compiler?',
    options: [
      'By their parameter lists',
      'Only by their return types',
      'By their local variable names',
      'By the order they are called',
    ],
    correctIndex: 0,
    explanation:
        'Overloads have different parameter signatures; changing only the return type is generally insufficient.',
  ),
  Question(
    id: 'oop-06',
    subjectId: 'oop',
    topic: 'Constructors',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'When is an object constructor generally invoked?',
    options: [
      'Every time a field is read',
      'When an object is initialized',
      'Only when the object is destroyed',
      'Whenever a static method runs',
    ],
    correctIndex: 1,
    explanation:
        'A constructor initializes a new object as part of its creation.',
  ),
  Question(
    id: 'oop-07',
    subjectId: 'oop',
    topic: 'Interfaces',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What does programming to an interface encourage?',
    options: [
      'Direct access to private state',
      'Tight coupling to one class',
      'Dependence on a contract rather than a concrete implementation',
      'Avoiding substitution',
    ],
    correctIndex: 2,
    explanation:
        'Clients coupled to abstractions can work with different implementations of the same contract.',
  ),
  Question(
    id: 'oop-08',
    subjectId: 'oop',
    topic: 'SOLID',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'Which SOLID principle says a subtype should be usable wherever its base type is expected?',
    options: [
      'Single Responsibility Principle',
      'Open/Closed Principle',
      'Liskov Substitution Principle',
      'Dependency Inversion Principle',
    ],
    correctIndex: 2,
    explanation:
        'The Liskov Substitution Principle requires subtypes to preserve the behavioral expectations of their base type.',
  ),
  Question(
    id: 'oop-09',
    subjectId: 'oop',
    topic: 'Composition',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'What does the phrase “favor composition over inheritance” recommend?',
    options: [
      'Never define an interface',
      'Make every class final',
      'Use inheritance for all code reuse',
      'Build behavior by combining collaborators where practical',
    ],
    correctIndex: 3,
    explanation:
        'Composition often reduces rigid hierarchies by delegating behavior to replaceable collaborators.',
  ),
  Question(
    id: 'oop-10',
    subjectId: 'oop',
    topic: 'Dispatch',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'In a language with dynamic dispatch, which implementation is called for an overridden instance method?',
    options: [
      'Always the base-class implementation',
      'The implementation with the shortest body',
      'The implementation selected from the variable name',
      'The implementation selected from the runtime object type',
    ],
    correctIndex: 3,
    explanation:
        'For an overridden virtual method, dynamic dispatch uses the receiver object’s runtime class.',
  ),
  Question(
    id: 'oop-11',
    subjectId: 'oop',
    topic: 'Classes and objects',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'In object-oriented programming, what is an object?',
    options: [
      'A runtime instance with state and behavior defined by its class',
      'A method signature without an implementation',
      'A collection of source files',
      'A compiler optimization rule',
    ],
    correctIndex: 0,
    explanation:
        'An object is an instance of a type that has identity and may hold state while supporting operations.',
  ),
  Question(
    id: 'oop-12',
    subjectId: 'oop',
    topic: 'Access control',
    difficulty: 'Easy',
    type: 'MCQ',
    text: 'What is the purpose of a private member in a class?',
    options: [
      'Make it accessible from every module',
      'Restrict direct access according to the language’s visibility rules',
      'Ensure it is stored in a database',
      'Prevent the class from being instantiated',
    ],
    correctIndex: 1,
    explanation:
        'A private visibility level limits which code can directly access a member, supporting information hiding.',
  ),
  Question(
    id: 'oop-18',
    subjectId: 'oop',
    topic: 'Abstract classes',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'Why can an abstract class commonly not be instantiated directly?',
    options: [
      'It can contain incomplete operations that a concrete subtype must implement',
      'It has no name',
      'It cannot have any methods',
      'It is always a value type',
    ],
    correctIndex: 3,
    explanation:
        'An abstract class may leave behavior unspecified, so a concrete subtype must complete the contract before instantiation.',
  ),
  Question(
    id: 'oop-20',
    subjectId: 'oop',
    topic: 'Dependency injection',
    difficulty: 'Medium',
    type: 'MCQ',
    text: 'What is dependency injection?',
    options: [
      'A subclass directly edits its superclass source',
      'Providing an object’s dependencies from outside rather than constructing them internally',
      'Replacing every object with a global variable',
      'Resolving overloaded methods at runtime',
    ],
    correctIndex: 1,
    explanation:
        'A dependency is supplied to a component, often through a constructor or setter, rather than being hard-coded inside it.',
  ),
  Question(
    id: 'oop-29',
    subjectId: 'oop',
    topic: 'C++ object lifetime',
    difficulty: 'Hard',
    type: 'MCQ',
    text:
        'In C++, when should a polymorphic base class generally have a virtual destructor?',
    options: [
      'Whenever it has a private data member',
      'Only when it is instantiated on the stack',
      'When objects may be deleted through a pointer to the base class',
      'Only when it has no virtual methods',
    ],
    correctIndex: 2,
    explanation:
        'A virtual destructor ensures deleting a derived object through a base pointer invokes the derived destructor as well.',
  ),
];
