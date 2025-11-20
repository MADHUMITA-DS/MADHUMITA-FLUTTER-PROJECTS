// lib/data/quiz_data.dart

final List<Map<String, dynamic>> quizzes = [
  {
    "id": "quiz1",
    "title": "C Programming",
    "questions": [
      {
        "question": "C is a ___ language.",
        "options": ["High-level", "Low-level", "Middle-level", "Assembly"],
        "answer": "Middle-level",
      },
      {
        "question": "The C language was developed at Bell Labs. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which symbol is used to denote a pointer?",
        "options": ["*", "&", "#", "%"],
        "answer": "*",
      },
      {
        "question": "sizeof(char) is always 1. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "What is the default return type of a C function?",
        "options": ["int", "void", "float", "char"],
        "answer": "int",
      },
      {
        "question": "An array in C starts with index 1. (True/False)",
        "options": ["True", "False"],
        "answer": "False",
      },
      {
        "question": "Which of the following is not a storage class in C?",
        "options": ["auto", "static", "register", "volatile"],
        "answer": "volatile",
      },
      {
        "question": "break statement is used to exit a loop. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which function is used to read a string in C?",
        "options": ["scanf", "gets", "printf", "puts"],
        "answer": "gets",
      },
      {
        "question": "Array size must be a constant in C. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which header file is needed for printf?",
        "options": ["stdio.h", "stdlib.h", "string.h", "math.h"],
        "answer": "stdio.h",
      },
      {
        "question": "A pointer can store only memory addresses. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which operator is called the modulus operator?",
        "options": ["+", "-", "%", "/"],
        "answer": "%",
      },
      {
        "question": "main() can return a value. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which loop is guaranteed to execute at least once?",
        "options": ["for", "while", "do-while", "none"],
        "answer": "do-while",
      },
      {
        "question": "String literals are stored in read-only memory. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "What is the size of int on most 32-bit systems?",
        "options": ["2 bytes", "4 bytes", "8 bytes", "16 bytes"],
        "answer": "4 bytes",
      },
      {
        "question": "Enum in C is used for defining constants. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which keyword is used to define macros?",
        "options": ["#define", "macro", "typedef", "struct"],
        "answer": "#define",
      },
      {
        "question": "A function in C can return multiple values. (True/False)",
        "options": ["True", "False"],
        "answer": "False",
      },
    ],
  },
  {
    "id": "quiz2",
    "title": "Python",
    "questions": [
      {
        "question": "Python is an interpreted language. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which of these is not a Python data type?",
        "options": ["list", "tuple", "dict", "array"],
        "answer": "array",
      },
      {
        "question": "Indentation is optional in Python. (True/False)",
        "options": ["True", "False"],
        "answer": "False",
      },
      {
        "question": "Which keyword is used for defining functions?",
        "options": ["func", "define", "def", "function"],
        "answer": "def",
      },
      {
        "question": "Python supports multiple inheritance. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which operator is used for exponentiation?",
        "options": ["^", "**", "//", "%"],
        "answer": "**",
      },
      {
        "question": "Python is case sensitive. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which module in Python is used for regular expressions?",
        "options": ["regex", "pyre", "re", "regexp"],
        "answer": "re",
      },
      {
        "question": "None is same as null in Python. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which keyword is used for exception handling?",
        "options": ["try", "catch", "except", "finally"],
        "answer": "try",
      },
      {
        "question": "Lambda functions are also called anonymous functions. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which library is used for data analysis in Python?",
        "options": ["numpy", "pandas", "matplotlib", "scipy"],
        "answer": "pandas",
      },
      {
        "question": "Python code must be compiled before execution. (True/False)",
        "options": ["True", "False"],
        "answer": "False",
      },
      {
        "question": "Which keyword is used for creating a generator?",
        "options": ["return", "yield", "gen", "func"],
        "answer": "yield",
      },
      {
        "question": "Is Python dynamically typed?",
        "options": ["Yes", "No"],
        "answer": "Yes",
      },
      {
        "question": "Which framework is used for web development in Python?",
        "options": ["Flask", "React", "Spring", "Angular"],
        "answer": "Flask",
      },
      {
        "question": "True/False: Python lists are mutable.",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which is the correct way to install Python libraries?",
        "options": ["install()", "import", "pip install", "setup()"],
        "answer": "pip install",
      },
      {
        "question": "Which keyword is used to import libraries?",
        "options": ["package", "import", "include", "using"],
        "answer": "import",
      },
      {
        "question": "Python was created by Guido van Rossum. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
    ],
  },
  {
  "id": "quiz3",
  "title": "DBMS",
  "questions": [
    {
      "question": "DBMS stands for?",
      "options": [
        "Database Management System",
        "Data Business Management Software",
        "Database Manipulation Service",
        "Data Backup Management System"
      ],
      "answer": "Database Management System",
    },
    {
      "question": "Which of the following is a DBMS software?",
      "options": ["MySQL", "Python", "Linux", "HTML"],
      "answer": "MySQL",
    },
    {
      "question": "In DBMS, a relation is also called a ________.",
      "options": ["Table", "Row", "Column", "Field"],
      "answer": "Table",
    },
    {
      "question": "Primary key can have NULL values.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "Which normal form removes transitive dependency?",
      "options": ["1NF", "2NF", "3NF", "BCNF"],
      "answer": "3NF",
    },
    {
      "question": "Which SQL command is used to remove a table?",
      "options": ["DELETE", "DROP", "REMOVE", "TRUNCATE"],
      "answer": "DROP",
    },
    {
      "question": "Candidate keys are minimal super keys.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which of the following is NOT a type of database model?",
      "options": ["Hierarchical", "Relational", "Network", "Circular"],
      "answer": "Circular",
    },
    {
      "question": "Which operation combines tuples from two relations?",
      "options": ["Join", "Select", "Project", "Union"],
      "answer": "Join",
    },
    {
      "question": "What is a foreign key?",
      "options": [
        "A key that uniquely identifies rows",
        "A key referencing primary key in another table",
        "A duplicate of primary key",
        "None"
      ],
      "answer": "A key referencing primary key in another table",
    },
    {
      "question": "Indexes improve the performance of queries.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which SQL clause is used to group rows?",
      "options": ["WHERE", "GROUP BY", "ORDER BY", "HAVING"],
      "answer": "GROUP BY",
    },
    {
      "question": "Which of the following is a DML command?",
      "options": ["CREATE", "DELETE", "ALTER", "DROP"],
      "answer": "DELETE",
    },
    {
      "question": "Which of the following ensures no duplicate rows?",
      "options": ["Primary Key", "Foreign Key", "Unique Key", "Index"],
      "answer": "Primary Key",
    },
    {
      "question": "SQL is case sensitive.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "What does ACID stand for in DBMS?",
      "options": [
        "Atomicity, Consistency, Isolation, Durability",
        "Access, Control, Integrity, Data",
        "Accuracy, Consistency, Integrity, Durability",
        "Atomicity, Concurrency, Isolation, Database"
      ],
      "answer": "Atomicity, Consistency, Isolation, Durability",
    },
    {
      "question": "Which normal form deals with multivalued dependency?",
      "options": ["2NF", "3NF", "4NF", "BCNF"],
      "answer": "4NF",
    },
    {
      "question": "The result of a SQL SELECT statement is a relation.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which SQL function returns number of rows?",
      "options": ["SUM()", "COUNT()", "MAX()", "AVG()"],
      "answer": "COUNT()",
    },
    {
      "question": "In E-R diagram, rectangles represent?",
      "options": ["Entity", "Attribute", "Relationship", "Key"],
      "answer": "Entity",
    },
  ],
},
{
  "id": "quiz4",
  "title": "Java",
  "questions": [
    {
      "question": "Which of the following is not a Java feature?",
      "options": [
        "Object-Oriented",
        "Portable",
        "Use of pointers",
        "Robust"
      ],
      "answer": "Use of pointers",
    },
    {
      "question": "Who developed Java?",
      "options": [
        "James Gosling",
        "Dennis Ritchie",
        "Guido van Rossum",
        "Bjarne Stroustrup"
      ],
      "answer": "James Gosling",
    },
    {
      "question": "Java is platform-independent.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which of the following is a valid data type in Java?",
      "options": ["integer", "float64", "boolean", "num"],
      "answer": "boolean",
    },
    {
      "question": "Which method is the entry point for Java programs?",
      "options": ["start()", "main()", "run()", "execute()"],
      "answer": "main()",
    },
    {
      "question": "JVM stands for?",
      "options": [
        "Java Variable Machine",
        "Java Virtual Machine",
        "Java Verified Mode",
        "Java Vendor Manager"
      ],
      "answer": "Java Virtual Machine",
    },
    {
      "question": "Which keyword is used to inherit a class in Java?",
      "options": ["extends", "implements", "inherits", "super"],
      "answer": "extends",
    },
    {
      "question": "Java supports multiple inheritance using classes.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "Which of these is a wrapper class in Java?",
      "options": ["int", "Integer", "char", "boolean"],
      "answer": "Integer",
    },
    {
      "question": "Which package contains the Scanner class?",
      "options": [
        "java.io",
        "java.util",
        "java.lang",
        "java.net"
      ],
      "answer": "java.util",
    },
    {
      "question": "What is the default value of a boolean variable?",
      "options": ["true", "false", "0", "null"],
      "answer": "false",
    },
    {
      "question": "String in Java is a primitive data type.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "Which operator is used for object reference comparison?",
      "options": ["==", "equals()", "compare()", "==="],
      "answer": "==",
    },
    {
      "question": "Which exception is thrown when a divide by zero occurs?",
      "options": [
        "NullPointerException",
        "ArithmeticException",
        "NumberFormatException",
        "ArrayIndexOutOfBoundsException"
      ],
      "answer": "ArithmeticException",
    },
    {
      "question": "Which of the following is not an access modifier?",
      "options": ["public", "private", "protected", "friendly"],
      "answer": "friendly",
    },
    {
      "question": "Which keyword is used to define a constant in Java?",
      "options": ["final", "static", "const", "immutable"],
      "answer": "final",
    },
    {
      "question": "Arrays in Java are objects.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which of these collections store unique elements?",
      "options": ["List", "Set", "Map", "Queue"],
      "answer": "Set",
    },
    {
      "question": "Which of these is not part of Java memory area?",
      "options": ["Heap", "Stack", "Registers", "Method Area"],
      "answer": "Registers",
    },
    {
      "question": "Which version of Java introduced lambda expressions?",
      "options": ["Java 6", "Java 7", "Java 8", "Java 11"],
      "answer": "Java 8",
    },
  ],
},
{
  "id": "quiz5",
  "title": "Advanced Java",
  "questions": [
    {
      "question": "Which of the following is not a feature of JDBC?",
      "options": ["Database Independence", "Connection pooling", "API for SQL", "Garbage Collection"],
      "answer": "Garbage Collection",
    },
    {
      "question": "Which package contains the JDBC classes?",
      "options": ["java.sql", "javax.sql", "java.jdbc", "java.database"],
      "answer": "java.sql",
    },
    {
      "question": "Servlets run on the client side.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "Which method in HttpServlet is used for handling POST requests?",
      "options": ["doGet()", "doPost()", "service()", "init()"],
      "answer": "doPost()",
    },
    {
      "question": "JSP stands for?",
      "options": [
        "Java Server Pages",
        "Java Servlet Pages",
        "Java Service Protocol",
        "Java Standard Program"
      ],
      "answer": "Java Server Pages",
    },
    {
      "question": "Which scope in JSP exists for the entire application?",
      "options": ["request", "session", "application", "page"],
      "answer": "application",
    },
    {
      "question": "Which protocol is mostly used in RMI?",
      "options": ["JRMP", "HTTP", "TCP/IP", "SOAP"],
      "answer": "JRMP",
    },
    {
      "question": "RMI allows communication between objects on different JVMs.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which tag is used in JSP to include a file during request time?",
      "options": ["<jsp:useBean>", "<jsp:include>", "<jsp:forward>", "<jsp:param>"],
      "answer": "<jsp:include>",
    },
    {
      "question": "Hibernate is an implementation of which Java specification?",
      "options": ["JPA", "JDBC", "JNDI", "JMX"],
      "answer": "JPA",
    },
    {
      "question": "In Hibernate, which file usually contains database connection details?",
      "options": [
        "hibernate.cfg.xml",
        "persistence.xml",
        "application.properties",
        "hibernate.properties"
      ],
      "answer": "hibernate.cfg.xml",
    },
    {
      "question": "Which annotation in Hibernate is used to mark a class as an entity?",
      "options": ["@Entity", "@Table", "@Column", "@Mapped"],
      "answer": "@Entity",
    },
    {
      "question": "Spring is primarily based on which design pattern?",
      "options": ["Factory", "Singleton", "Dependency Injection", "Builder"],
      "answer": "Dependency Injection",
    },
    {
      "question": "Spring Boot automatically configures beans using @EnableAutoConfiguration.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which module of Spring is used for database access?",
      "options": ["Spring JDBC", "Spring MVC", "Spring Core", "Spring Beans"],
      "answer": "Spring JDBC",
    },
    {
      "question": "What is the default scope of a Spring Bean?",
      "options": ["prototype", "singleton", "request", "session"],
      "answer": "singleton",
    },
    {
      "question": "Which of these is used to handle asynchronous messaging in Java?",
      "options": ["JMS", "JDBC", "JNDI", "JSP"],
      "answer": "JMS",
    },
    {
      "question": "Which persistence API is standardized for ORM in Java?",
      "options": ["JPA", "Hibernate", "EJB", "JDBC"],
      "answer": "JPA",
    },
    {
      "question": "Filters in Servlets are used for preprocessing and postprocessing requests.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "Which interface must be implemented by all servlets?",
      "options": ["Servlet", "HttpServlet", "GenericServlet", "Filter"],
      "answer": "Servlet",
    },
  ],
},
{
  "id": "quiz6",
  "title": "Computer Networks",
  "questions": [
    {
      "question": "Which layer of the OSI model is responsible for end-to-end communication?",
      "options": ["Network Layer", "Transport Layer", "Data Link Layer", "Session Layer"],
      "answer": "Transport Layer",
    },
    {
      "question": "TCP is a connectionless protocol.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "Which protocol is used to translate domain names into IP addresses?",
      "options": ["HTTP", "DNS", "DHCP", "FTP"],
      "answer": "DNS",
    },
    {
      "question": "In IPv4, how many bits are there in an IP address?",
      "options": ["32", "64", "128", "16"],
      "answer": "32",
    },
    {
      "question": "Which of the following is NOT an application layer protocol?",
      "options": ["SMTP", "FTP", "TCP", "HTTP"],
      "answer": "TCP",
    },
    {
      "question": "What does ARP stand for?",
      "options": [
        "Address Resolution Protocol",
        "Automatic Routing Protocol",
        "Advanced Routing Process",
        "Application Resource Protocol"
      ],
      "answer": "Address Resolution Protocol",
    },
    {
      "question": "Which device operates at the Data Link Layer?",
      "options": ["Switch", "Router", "Hub", "Firewall"],
      "answer": "Switch",
    },
    {
      "question": "UDP provides error recovery and flow control.",
      "options": ["True", "False"],
      "answer": "False",
    },
    {
      "question": "Which protocol is used for secure web browsing?",
      "options": ["HTTP", "HTTPS", "FTP", "Telnet"],
      "answer": "HTTPS",
    },
    {
      "question": "In networking, what does QoS stand for?",
      "options": [
        "Quality of Security",
        "Quality of Service",
        "Queue of Signals",
        "Quantity of Storage"
      ],
      "answer": "Quality of Service",
    },
    {
      "question": "Which layer of the OSI model handles encryption?",
      "options": ["Application", "Presentation", "Session", "Transport"],
      "answer": "Presentation",
    },
    {
      "question": "Which of the following is a distance-vector routing protocol?",
      "options": ["OSPF", "BGP", "RIP", "IS-IS"],
      "answer": "RIP",
    },
    {
      "question": "IPv6 addresses are represented using how many bits?",
      "options": ["32", "64", "128", "256"],
      "answer": "128",
    },
    {
      "question": "Which protocol is used by email clients to retrieve messages?",
      "options": ["SMTP", "IMAP", "FTP", "DNS"],
      "answer": "IMAP",
    },
    {
      "question": "CSMA/CD is used in Ethernet networks.",
      "options": ["True", "False"],
      "answer": "True",
    },
    {
      "question": "What is the maximum length of a MAC address?",
      "options": ["32 bits", "48 bits", "64 bits", "128 bits"],
      "answer": "48 bits",
    },
    {
      "question": "Which device breaks up collision domains?",
      "options": ["Hub", "Router", "Repeater", "Bridge"],
      "answer": "Router",
    },
    {
      "question": "Which protocol dynamically assigns IP addresses?",
      "options": ["ARP", "RARP", "DHCP", "NAT"],
      "answer": "DHCP",
    },
    {
      "question": "The ping command uses which protocol?",
      "options": ["TCP", "UDP", "ICMP", "HTTP"],
      "answer": "ICMP",
    },
    {
      "question": "Which layer is responsible for logical addressing?",
      "options": ["Data Link Layer", "Network Layer", "Transport Layer", "Physical Layer"],
      "answer": "Network Layer",
    },
  ],
},
 {
    "id": "quiz7",
    "title": "Flutter",
    "questions": [
      {
        "question": "Flutter uses Dart as its programming language. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which widget is used to arrange children vertically?",
        "options": ["Row", "Column", "Stack", "Container"],
        "answer": "Column",
      },
      {
        "question": "StatelessWidget has mutable state. (True/False)",
        "options": ["True", "False"],
        "answer": "False",
      },
      {
        "question": "Which method is used to notify Flutter that the state has changed?",
        "options": ["refresh()", "setState()", "update()", "rebuild()"],
        "answer": "setState()",
      },
      {
        "question": "Which property controls the main axis alignment in Row/Column?",
        "options": ["mainAxisSize", "mainAxisAlignment", "crossAxisAlignment", "alignment"],
        "answer": "mainAxisAlignment",
      },
      {
        "question": "Hot reload preserves the state of the app. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which package manager is used for Flutter dependencies?",
        "options": ["npm", "pub (pubspec.yaml)", "pip", "composer"],
        "answer": "pub (pubspec.yaml)",
      },
      {
        "question": "Which widget provides scrolling for a list of items?",
        "options": ["ListView", "Row", "Column", "GridView"],
        "answer": "ListView",
      },
      {
        "question": "Which command creates a new Flutter project?",
        "options": ["flutter start", "flutter create", "flutter new", "dart create"],
        "answer": "flutter create",
      },
      {
        "question": "Which widget is used to detect gestures like taps?",
        "options": ["GestureDetector", "InkWell", "Listener", "Both GestureDetector and InkWell"],
        "answer": "Both GestureDetector and InkWell",
      },
      {
        "question": "Which of these is used for reactive UI in Flutter?",
        "options": ["setState", "Streams", "ValueNotifier", "All of these"],
        "answer": "All of these",
      },
      {
        "question": "Scaffold provides the basic visual layout structure like AppBar and body. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which widget is best for rendering a large, lazily-built list?",
        "options": ["ListView", "SingleChildScrollView", "ListView.builder", "Column"],
        "answer": "ListView.builder",
      },
      {
        "question": "Which object provides app-level theming in Flutter?",
        "options": ["Theme", "ThemeData", "ThemeProvider", "AppTheme"],
        "answer": "ThemeData",
      },
      {
        "question": "Which mixin helps implement animations easily?",
        "options": ["TickerProviderStateMixin", "AnimationMixin", "StateMixin", "AnimatedMixin"],
        "answer": "TickerProviderStateMixin",
      },
      {
        "question": "To navigate to a new screen, use Navigator.push. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which widget lays children on top of each other?",
        "options": ["Row", "Column", "Stack", "Flex"],
        "answer": "Stack",
      },
      {
        "question": "Which plugin is commonly used for state management by Google?",
        "options": ["provider", "bloc", "redux", "mobx"],
        "answer": "provider",
      },
      {
        "question": "Which method is part of the Widget lifecycle in StatefulWidget?",
        "options": ["initState", "start", "buildState", "onCreate"],
        "answer": "initState",
      },
      {
        "question": "Which layout widget sizes its child to the child's intrinsic size?",
        "options": ["Expanded", "SizedBox", "IntrinsicWidth", "Flexible"],
        "answer": "IntrinsicWidth",
      },
    ],
  },

  {
    "id": "quiz8",
    "title": "General Knowledge",
    "questions": [
      {
        "question": "The capital of France is Paris. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which planet is known as the Red Planet?",
        "options": ["Venus", "Mars", "Jupiter", "Saturn"],
        "answer": "Mars",
      },
      {
        "question": "Who wrote 'Romeo and Juliet'?",
        "options": ["Charles Dickens", "William Shakespeare", "Mark Twain", "Leo Tolstoy"],
        "answer": "William Shakespeare",
      },
      {
        "question": "Which is the largest ocean on Earth?",
        "options": ["Atlantic", "Indian", "Arctic", "Pacific"],
        "answer": "Pacific",
      },
      {
        "question": "The Great Wall of China is visible from the Moon. (True/False)",
        "options": ["True", "False"],
        "answer": "False",
      },
      {
        "question": "Who is known as the father of modern physics?",
        "options": ["Isaac Newton", "Albert Einstein", "Galileo Galilei", "Niels Bohr"],
        "answer": "Albert Einstein",
      },
      {
        "question": "Which country hosted the 2016 Summer Olympics?",
        "options": ["China", "Brazil", "UK", "Russia"],
        "answer": "Brazil",
      },
      {
        "question": "Which is the longest river in the world?",
        "options": ["Amazon", "Nile", "Yangtze", "Mississippi"],
        "answer": "Nile",
      },
      {
        "question": "Which element has the chemical symbol 'O'?",
        "options": ["Gold", "Oxygen", "Osmium", "Iron"],
        "answer": "Oxygen",
      },
      {
        "question": "Mount Everest is the tallest mountain above sea level. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which country is famous for the Eiffel Tower?",
        "options": ["Italy", "France", "Germany", "Spain"],
        "answer": "France",
      },
      {
        "question": "Which famous scientist formulated the laws of motion?",
        "options": ["Newton", "Einstein", "Tesla", "Curie"],
        "answer": "Newton",
      },
      {
        "question": "Which city is the capital of Japan?",
        "options": ["Osaka", "Kyoto", "Tokyo", "Hiroshima"],
        "answer": "Tokyo",
      },
      {
        "question": "Which organ pumps blood around the body?",
        "options": ["Liver", "Brain", "Heart", "Lungs"],
        "answer": "Heart",
      },
      {
        "question": "Which gas do plants primarily absorb for photosynthesis?",
        "options": ["Oxygen", "Nitrogen", "Carbon Dioxide", "Hydrogen"],
        "answer": "Carbon Dioxide",
      },
      {
        "question": "Which continent is the Sahara Desert located in?",
        "options": ["Asia", "Africa", "Australia", "South America"],
        "answer": "Africa",
      },
      {
        "question": "The currency of the United States is the Dollar. (True/False)",
        "options": ["True", "False"],
        "answer": "True",
      },
      {
        "question": "Which language is primarily spoken in Brazil?",
        "options": ["Spanish", "Portuguese", "English", "French"],
        "answer": "Portuguese",
      },
      {
        "question": "Which invention is attributed to Alexander Graham Bell?",
        "options": ["Light bulb", "Telephone", "Radio", "Internet"],
        "answer": "Telephone",
      },
      {
        "question": "Which continent has the most countries?",
        "options": ["Africa", "Asia", "Europe", "South America"],
        "answer": "Africa",
      },
    ],
  },

  
];

/// ✅ Helper: get quiz by ID
Map<String, dynamic>? getQuizById(String id) {
  try {
    return quizzes.firstWhere((quiz) => quiz["id"] == id);
  } catch (e) {
    return null;
  }
}
