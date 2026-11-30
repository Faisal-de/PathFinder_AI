import 'package:flutter/material.dart';

/// Sample profile defaults. Replaced dynamically with Firebase user details when available.
class DummyUser {
  static const name = 'Computer Science Student';
  static const email = 'student@example.com';
  static const program = 'BS Computer Science • Semester 6';
}

/// Shown on Home until a custom career goal is saved on Profile.
const starterCareerGoal =
    'Transition into a Future-Proof Mobile & Cloud Engineering role';

/// Baseline scores (0–100). Replaced by live AI / Firestore evaluation in Phase 2.
const careerFitScore = 78;
const futureProofScore = 84;

/// Legacy string lists retained for backward compatibility.
const skillGaps = [
  'Cloud deployment & serverless architecture basics are light for junior roles.',
  'System design & scalable state management patterns need deeper practice.',
  'Portfolio needs one end-to-end AI-integrated production application.',
];

const pivotBridgeSteps = [
  'Audit current Dart & OOP strengths against target Junior Software Engineer specs.',
  'Build & deploy a cloud-backed mobile capstone with structured API integration.',
  'Conduct mock technical interviews focused on architecture trade-offs.',
];

const preferenceTags = [
  'Data Science',
  'AI & LLMs',
  'Mobile Apps',
  'Cloud & DevOps',
  'Cybersecurity',
  'Full-Stack Web',
  'System Design',
  'Data Engineering',
  'Internships',
  'Final Year Project',
  'UI/UX Architecture',
];

/// Detailed skill gap model for the UI cards (ready for Gemini JSON schema mapping).
class SkillGapItem {
  const SkillGapItem({
    required this.title,
    required this.category,
    required this.priority,
    required this.currentLevel,
    required this.targetLevel,
    required this.recommendation,
  });

  final String title;
  final String category;
  final String priority; // 'High Priority' | 'Moderate' | 'Portfolio'
  final double currentLevel;
  final double targetLevel;
  final String recommendation;
}

const detailedSkillGaps = [
  SkillGapItem(
    title: 'Cloud Functions & Backend Security',
    category: 'Cloud Infrastructure',
    priority: 'High Priority',
    currentLevel: 0.35,
    targetLevel: 0.80,
    recommendation:
        'Implement Firebase Cloud Functions with schema validation and role-based Firestore rules.',
  ),
  SkillGapItem(
    title: 'Reactive State & Layered Architecture',
    category: 'Mobile Engineering',
    priority: 'Moderate',
    currentLevel: 0.55,
    targetLevel: 0.85,
    recommendation:
        'Refactor state flows into decoupled repository and controller layers using Riverpod.',
  ),
  SkillGapItem(
    title: 'Production AI API Integration',
    category: 'Applied AI',
    priority: 'Portfolio',
    currentLevel: 0.40,
    targetLevel: 0.78,
    recommendation:
        'Ship a structured Gemini-powered feature with local offline caching and fallback handling.',
  ),
];

/// Detailed Stepping-Stone Career Pivot Bridge item.
class PivotStepItem {
  const PivotStepItem({
    required this.stageLabel,
    required this.title,
    required this.duration,
    required this.description,
    required this.deliverable,
  });

  final String stageLabel;
  final String title;
  final String duration;
  final String description;
  final String deliverable;
}

const detailedPivotSteps = [
  PivotStepItem(
    stageLabel: 'STEP 01 • FOUNDATION AUDIT',
    title: 'Map Academic Skills to Industry Role',
    duration: 'Week 1',
    description:
        'Align core OOP, data structures, and Flutter UI skills with Junior Cross-Platform & Cloud Engineer benchmarks.',
    deliverable: 'Verified Skill Matrix',
  ),
  PivotStepItem(
    stageLabel: 'STEP 02 • BRIDGE PROJECT',
    title: 'Close Top Cloud & AI Gap via Capstone',
    duration: 'Weeks 2–4',
    description:
        'Build an offline-first mobile app backed by Firestore, local caching, and structured LLM endpoints.',
    deliverable: 'Deployed GitHub & APK Release',
  ),
  PivotStepItem(
    stageLabel: 'STEP 03 • INDUSTRY READINESS',
    title: 'Articulate Architecture in Interviews',
    duration: 'Weeks 5–6',
    description:
        'Prepare concise walkthroughs of system trade-offs, latency caching, and schema reliability.',
    deliverable: 'Interview Pitch & Portfolio Case Study',
  ),
];

/// Role match breakdown for the Career Fit Compass.
class RoleMatchItem {
  const RoleMatchItem({
    required this.roleTitle,
    required this.domain,
    required this.fitScore,
    required this.futureProofScore,
    required this.automationRisk,
  });

  final String roleTitle;
  final String domain;
  final int fitScore;
  final int futureProofScore;
  final String automationRisk;
}

const topRoleMatches = [
  RoleMatchItem(
    roleTitle: 'Mobile & Cross-Platform Engineer',
    domain: 'Mobile & Flutter',
    fitScore: 84,
    futureProofScore: 86,
    automationRisk: 'Low Risk',
  ),
  RoleMatchItem(
    roleTitle: 'Cloud-Native Backend Developer',
    domain: 'Cloud & DevOps',
    fitScore: 76,
    futureProofScore: 89,
    automationRisk: 'Very Low Risk',
  ),
  RoleMatchItem(
    roleTitle: 'Applied AI Solutions Engineer',
    domain: 'AI & Data',
    fitScore: 72,
    futureProofScore: 92,
    automationRisk: 'Future-Leading',
  ),
];

/// Diagnostic assessment question model.
class AssessmentQuestion {
  const AssessmentQuestion(
    this.prompt,
    this.options, {
    this.category = 'Career Diagnostic',
    this.subtitle = 'Select the option that best reflects your academic and technical strengths.',
    this.optionDescriptions = const [],
  });

  final String prompt;
  final List<String> options;
  final String category;
  final String subtitle;
  final List<String> optionDescriptions;
}

const assessmentQuestions = [
  AssessmentQuestion(
    'What kind of tech work sounds most exciting to you?',
    [
      'Building Mobile Apps',
      'Data Science & AI',
      'Websites & Full-Stack Apps',
      'Cloud & Backend Systems',
      'Cybersecurity & Defense',
      'Other / Custom Interest',
      'Not Sure Yet / Match Me Automatically',
    ],
    category: '01 • CAREER INTEREST',
    subtitle: 'Pick the tech area you would enjoy working in most.',
    optionDescriptions: [
      'Creating phone apps with smooth screens (like Flutter or Android).',
      'Analyzing data, building charts, or training smart AI models.',
      'Building complete websites from the front page to the database.',
      'Running servers, APIs, and cloud platforms behind the scenes.',
      'Protecting apps, networks, and user data from hackers.',
      'A niche or personal interest that is not in the list above.',
      'Skip the preset tracks and let the quiz suggest a match.',
    ],
  ),
  AssessmentQuestion(
    'How comfortable are you with coding right now?',
    [
      'Just starting out',
      'Built a few small class projects',
      'Built full apps or websites',
      'Very confident & internship-ready',
    ],
    category: '02 • CURRENT LEVEL',
    subtitle: 'Be honest — this helps us set the right starting difficulty.',
    optionDescriptions: [
      'I know basic concepts like loops and variables, or I am brand new.',
      'I can write simple programs and follow tutorials on my own.',
      'I have connected screens, APIs, or databases in real projects.',
      'I write clean code comfortably and can solve interview problems.',
    ],
  ),
  AssessmentQuestion(
    'How do you prefer to spend most of your workday?',
    [
      'Designing screens people see and tap',
      'Working with numbers, data & patterns',
      'Writing behind-the-scenes app logic',
      'Finding bugs & securing systems',
    ],
    category: '03 • DAILY WORKSTYLE',
    subtitle: 'Helps match you with roles that fit your natural strengths.',
    optionDescriptions: [
      'Focusing on layout, colors, buttons, and user experience.',
      'Cleaning datasets, testing ideas, and finding useful insights.',
      'Building APIs, databases, and making sure everything runs fast.',
      'Testing edge cases, fixing security holes, and monitoring health.',
    ],
  ),
  AssessmentQuestion(
    'How do you feel about math, statistics, and data?',
    [
      'I enjoy stats, graphs & predictions',
      'I am okay with basic math & logic',
      'I prefer building features over math',
    ],
    category: '04 • MATH & DATA',
    subtitle: 'Some fields like Data Science use math daily; others need less.',
    optionDescriptions: [
      'I like probability, spreadsheets, and spotting trends in numbers.',
      'I can handle everyday programming logic and formulas.',
      'I enjoy creating apps and user flows more than heavy math.',
    ],
  ),
  AssessmentQuestion(
    'How do you like to work on projects?',
    [
      'In a team sharing ideas',
      'Mostly on my own with clear tasks',
      'A mix of teamwork and solo focus',
    ],
    category: '05 • TEAM STYLE',
    subtitle: 'Matches you with the right engineering team culture.',
    optionDescriptions: [
      'Brainstorming, pair-coding, and reviewing work with classmates.',
      'Putting on headphones and solving problems independently.',
      'Planning together as a group, then building my part solo.',
    ],
  ),
  AssessmentQuestion(
    'What is your strongest skill right now?',
    [
      'Clean UI & visual design',
      'Problem solving & debugging',
      'Communication & leading a group',
      'Picking up new tools quickly',
    ],
    category: '06 • STRONGEST SKILL',
    subtitle: 'Shows where you already have a head start.',
    optionDescriptions: [
      'Making apps and websites look neat, modern, and easy to use.',
      'Tracing errors and figuring out why code is not working.',
      'Writing docs, presenting demos, and keeping a team organized.',
      'Learning a new framework or library fast when a project needs it.',
    ],
  ),
  AssessmentQuestion(
    'What is your main goal for the next 6 months?',
    [
      'Build my first real portfolio project',
      'Land a junior tech internship',
      'Learn AI, Data Science, or Cloud',
      'Finish a strong Final Year Project',
    ],
    category: '07 • NEXT GOAL',
    subtitle: 'Shapes your immediate action plan and roadmap priorities.',
    optionDescriptions: [
      'Have 1–2 solid live projects to show on my CV and GitHub.',
      'Close my skill gaps and prepare for technical interviews.',
      'Gain hands-on skills in a fast-growing, future-proof field.',
      'Deliver a complete, impressive capstone project for graduation.',
    ],
  ),
  AssessmentQuestion(
    'How much time can you give to learning each week?',
    [
      '2–4 hours a week',
      '5–8 hours a week',
      '10+ hours a week',
    ],
    category: '08 • WEEKLY COMMITMENT',
    subtitle: 'Helps pace your recommendations realistically.',
    optionDescriptions: [
      'Steady weekend progress alongside heavy university classes.',
      'Consistent practice several evenings a week.',
      'Fast-track pace to level up skills as quickly as possible.',
    ],
  ),
];

/// First-question indexes for the open career-interest choices.
const otherInterestIndex = 5;
const notSureInterestIndex = 6;

/// True when a custom interest names a software or tech field.
/// Matches whole words only, so "painting" does not match "ai".
bool interestLooksTechnical(String text) {
  const keywords = {
    'code',
    'coding',
    'programming',
    'software',
    'developer',
    'dev',
    'web',
    'app',
    'mobile',
    'data',
    'ai',
    'ml',
    'cloud',
    'cyber',
    'security',
    'game',
    'ui',
    'ux',
  };
  final words = text.toLowerCase().split(RegExp(r'[^a-z0-9]+'));
  return words.any(keywords.contains);
}

/// Builds an interconnected 8-step diagnostic where each question adapts
/// to the user's earlier answers (chosen field, skill level, and goal).
List<AssessmentQuestion> buildAdaptiveQuestions(
  List<int?> answers, {
  String? customInterest,
}) {
  final trackIndex = answers.isNotEmpty ? (answers[0] ?? 0) : 0;
  final levelIndex = answers.length > 1 ? (answers[1] ?? 0) : 0;
  final goalIndex = answers.length > 6 ? (answers[6] ?? 0) : 0;

  const trackNames = [
    'Mobile Apps',
    'Data Science & AI',
    'Websites & Full-Stack',
    'Cloud & Backend',
    'Cybersecurity',
  ];
  final typedInterest = customInterest?.trim() ?? '';
  final handsOnCustom =
      trackIndex == otherInterestIndex &&
      !interestLooksTechnical(typedInterest);
  final trackName = switch (trackIndex) {
    notSureInterestIndex => 'a career that fits you',
    otherInterestIndex =>
      typedInterest.isEmpty ? 'your chosen field' : typedInterest,
    _ => trackNames[trackIndex.clamp(0, trackNames.length - 1)],
  };
  final isBeginner = levelIndex == 0;

  // Q1: Anchor career interest
  final q1 = assessmentQuestions[0];

  // Q2: Experience tailored to Q1's chosen track
  final q2 = switch (trackIndex) {
    0 => AssessmentQuestion(
        'How much experience do you have building Mobile Apps?',
        [
          'Brand new to mobile apps',
          'Built simple app screens',
          'Built multi-screen apps with APIs',
          'Published or internship-ready',
        ],
        category: '02 • MOBILE EXPERIENCE',
        subtitle: 'Tailored to your interest in Mobile Apps.',
        optionDescriptions: [
          'I have not built a phone app yet, or only tried a tutorial.',
          'I can lay out buttons, text, and basic navigation in Flutter/Android.',
          'I have connected screens to Firebase, REST APIs, or local storage.',
          'I structure clean state management and full app flows comfortably.',
        ],
      ),
    1 => AssessmentQuestion(
        'How much experience do you have with Data Science & AI?',
        [
          'Brand new to data & AI',
          'Know basic Python or Excel charts',
          'Analyzed datasets or trained models',
          'Built end-to-end AI/ML projects',
        ],
        category: '02 • DATA & AI EXPERIENCE',
        subtitle: 'Tailored to your interest in Data Science & AI.',
        optionDescriptions: [
          'I am just starting and want a clear beginner path.',
          'I can write basic Python scripts or explore tables and graphs.',
          'I have used Pandas, SQL, Scikit-Learn, or LLM APIs in projects.',
          'I can clean data, evaluate models, and deploy AI pipelines.',
        ],
      ),
    2 => AssessmentQuestion(
        'How much experience do you have building Websites?',
        [
          'Brand new to web development',
          'Built static HTML/CSS pages',
          'Built interactive JS/React/Flutter web apps',
          'Built full frontend + database apps',
        ],
        category: '02 • WEB EXPERIENCE',
        subtitle: 'Tailored to your interest in Websites & Full-Stack.',
        optionDescriptions: [
          'I have not built a website yet or only followed basic guides.',
          'I can style pages with layouts, colors, and responsive grids.',
          'I use JavaScript/TypeScript or frameworks to handle user actions.',
          'I connect frontends to backend APIs, auth, and SQL/NoSQL databases.',
        ],
      ),
    3 => AssessmentQuestion(
        'How much experience do you have with Cloud & Backend?',
        [
          'Brand new to servers & cloud',
          'Used Firebase or simple REST APIs',
          'Built custom backend APIs & databases',
          'Deployed Docker or cloud services',
        ],
        category: '02 • CLOUD EXPERIENCE',
        subtitle: 'Tailored to your interest in Cloud & Backend.',
        optionDescriptions: [
          'I mostly worked on frontend or class assignments so far.',
          'I have saved/loaded data using Firebase or a starter backend.',
          'I can design database schemas, auth, and REST/GraphQL endpoints.',
          'I have experience with containers, CI/CD, or cloud hosting.',
        ],
      ),
    4 => AssessmentQuestion(
        'How much experience do you have in Cybersecurity?',
        [
          'Brand new to security',
          'Know basic networking & Linux',
          'Solved CTFs or tested web bugs',
          'Audited apps, cloud, or IAM rules',
        ],
        category: '02 • SECURITY EXPERIENCE',
        subtitle: 'Tailored to your interest in Cybersecurity.',
        optionDescriptions: [
          'I am curious about security and want to learn the basics first.',
          'I understand IP addresses, ports, and basic Linux terminal commands.',
          'I have practiced OWASP vulnerabilities or beginner CTF labs.',
          'I can threat-model APIs, permissions, and cloud misconfigurations.',
        ],
      ),
    _ => handsOnCustom
        ? AssessmentQuestion(
            'How much hands-on experience do you have with this so far?',
            [
              'Just starting out',
              'Tried it a few times',
              'Work on it in regular projects',
              'Confident and portfolio-ready',
            ],
            category: '02 • GENERAL EXPERIENCE',
            subtitle: 'Based on the interest you described.',
            optionDescriptions: [
              'I am curious and have only just begun.',
              'I have practiced a little, mostly on my own.',
              'I make or study this often enough to call it a habit.',
              'I can show finished work and explain how I made it.',
            ],
          )
        : AssessmentQuestion(
            'How much coding experience do you have so far?',
            [
              'Brand new to coding',
              'Built a few small class projects',
              'Built full apps or websites',
              'Very confident and internship-ready',
            ],
            category: '02 • GENERAL EXPERIENCE',
            subtitle: trackIndex == notSureInterestIndex
                ? 'We will match a path from your answers.'
                : 'Based on the interest you described.',
            optionDescriptions: [
              'I am just starting and want a clear beginner path.',
              'I can write simple programs and follow tutorials on my own.',
              'I have connected screens, APIs, or databases in real projects.',
              'I write clean code comfortably and can solve interview problems.',
            ],
          ),
  };

  // Q3: Core tooling / first step tailored to Q1 track + Q2 beginner vs experienced
  final q3 = switch (trackIndex) {
    0 => AssessmentQuestion(
        isBeginner
            ? 'Which Mobile App skill do you want to learn first?'
            : 'Which Mobile App area is your strongest right now?',
        [
          'Clean UI, Layouts & Animations',
          'State Management (Riverpod / Bloc)',
          'Firebase & Live API Integration',
          'Offline Storage & Performance',
        ],
        category: '03 • MOBILE FOCUS',
        subtitle: isBeginner
            ? 'Since you are starting fresh, pick what excites you most.'
            : 'Builds on your existing mobile coding experience.',
        optionDescriptions: [
          'Designing smooth, responsive screens that feel great to tap.',
          'Keeping app data organized cleanly across multiple screens.',
          'Fetching live data, login, and AI responses from the cloud.',
          'Caching data locally so the app works fast even offline.',
        ],
      ),
    1 => AssessmentQuestion(
        isBeginner
            ? 'Which Data Science & AI topic sounds best to start with?'
            : 'Which Data & AI skill is your strongest right now?',
        [
          'Python & Data Cleaning (Pandas)',
          'SQL & Data Visualization',
          'Machine Learning & Predictions',
          'LLM Apps & Prompt Engineering',
        ],
        category: '03 • DATA & AI FOCUS',
        subtitle: isBeginner
            ? 'Pick the starting point that matches your curiosity.'
            : 'Helps us spot which Data/AI gaps to close next.',
        optionDescriptions: [
          'Turning messy spreadsheets and CSVs into clean, usable data.',
          'Querying databases and building clear charts for decisions.',
          'Training models to forecast trends or classify outcomes.',
          'Building smart assistants and structured AI workflows.',
        ],
      ),
    2 => AssessmentQuestion(
        isBeginner
            ? 'Which part of Full-Stack Web sounds best to start with?'
            : 'Which Full-Stack area is your strongest right now?',
        [
          'Modern UI (React / Flutter Web / CSS)',
          'Backend APIs (Node / Python / Dart)',
          'Databases (SQL & NoSQL)',
          'Git, Testing & Deployment',
        ],
        category: '03 • FULL-STACK FOCUS',
        subtitle: 'Connected to your Web & Full-Stack selection.',
        optionDescriptions: [
          'Building fast, responsive interfaces users interact with.',
          'Writing server routes, login checks, and business logic.',
          'Designing tables, queries, and fast data storage.',
          'Shipping live websites with clean Git workflows.',
        ],
      ),
    3 => AssessmentQuestion(
        isBeginner
            ? 'Which Cloud & Backend topic do you want to tackle first?'
            : 'Which Cloud & Backend skill is your strongest right now?',
        [
          'REST APIs & Server Logic',
          'Cloud Databases & Auth',
          'Docker & Containers',
          'CI/CD & Cloud Deployment',
        ],
        category: '03 • CLOUD FOCUS',
        subtitle: 'Connected to your Cloud & Backend selection.',
        optionDescriptions: [
          'Handling requests, validation, and structured responses.',
          'Managing Firestore/PostgreSQL rules and user security.',
          'Packaging apps so they run identically everywhere.',
          'Automating tests and deploying updates safely.',
        ],
      ),
    4 => AssessmentQuestion(
        isBeginner
            ? 'Which Cybersecurity area do you want to explore first?'
            : 'Which Cybersecurity skill is your strongest right now?',
        [
          'Networking & Linux Fundamentals',
          'Web & API Security (OWASP)',
          'Cloud IAM & Access Control',
          'Threat Monitoring & Incident Response',
        ],
        category: '03 • SECURITY FOCUS',
        subtitle: 'Connected to your Cybersecurity selection.',
        optionDescriptions: [
          'Understanding how traffic, ports, and operating systems work.',
          'Finding and fixing common bugs like SQLi, XSS, and broken auth.',
          'Locking down cloud permissions and zero-trust policies.',
          'Spotting suspicious logs and defending live systems.',
        ],
      ),
    _ => handsOnCustom
        ? AssessmentQuestion(
            isBeginner
                ? 'What part of this interest do you want to try first?'
                : 'What part of this interest feels strongest right now?',
            [
              'Practicing the basics',
              'Making a complete piece of work',
              'Learning from people who do this well',
              'I am open to whatever fits me best',
            ],
            category: '03 • OPEN FOCUS',
            subtitle: 'Keeps the next steps focused on $trackName.',
            optionDescriptions: [
              'Repeating the core skills until they feel natural.',
              'Finishing something I can show or talk about.',
              'Watching, asking, and copying good examples.',
              'No single focus yet. Match the next steps to my answers.',
            ],
          )
        : AssessmentQuestion(
            isBeginner
                ? 'Which kind of work do you want to try first?'
                : 'Which kind of work feels strongest right now?',
            [
              'Building things people can see and use',
              'Working with data, AI, or automation',
              'Systems, cloud, and behind-the-scenes logic',
              'I am open to whatever fits me best',
            ],
            category: '03 • OPEN FOCUS',
            subtitle: 'Keeps the next steps broad until a track is clear.',
            optionDescriptions: [
              'Screens, apps, and experiences people tap or click.',
              'Data, models, and tools that find patterns or automate work.',
              'Servers, APIs, and the systems that keep products running.',
              'No single area yet. Match the next steps to my answers.',
            ],
          ),
  };

  // Q4: Daily workstyle tailored to Q1 track
  final q4 = AssessmentQuestion(
    'In $trackName, what kind of daily task would you enjoy most?',
    switch (trackIndex) {
      1 => [
          'Exploring data & creating visual stories',
          'Experimenting with ML/AI accuracy',
          'Building automated data pipelines',
        ],
      4 => [
          'Hunting vulnerabilities & testing defenses',
          'Designing secure system rules',
          'Investigating alerts & logs',
        ],
      _ => handsOnCustom
          ? [
              'Practicing the craft itself',
              'Studying examples and improving',
              'Sharing finished work with others',
            ]
          : [
              'Crafting screens & user interactions',
              'Solving logic & backend architecture',
              'Connecting features end-to-end',
            ],
    },
    category: '04 • DAILY WORKSTYLE',
    subtitle: 'Matches you with specific roles inside $trackName.',
    optionDescriptions: switch (trackIndex) {
      1 => [
          'Turning raw numbers into clear charts and business answers.',
          'Testing features and tuning models for better predictions.',
          'Keeping data flowing reliably from sources to dashboards.',
        ],
      4 => [
          'Thinking like an attacker to fix weaknesses before they are exploited.',
          'Setting up safe authentication, encryption, and permissions.',
          'Monitoring systems and responding quickly to threats.',
        ],
      _ => handsOnCustom
          ? [
              'Spending time doing the work until it feels natural.',
              'Looking at strong examples and applying what I learn.',
              'Showing finished work and hearing what people think.',
            ]
          : [
              'Focusing on layout, polish, and smooth user experience.',
              'Making sure data, APIs, and state stay fast and reliable.',
              'Owning a feature from UI button all the way to the database.',
            ],
    },
  );

  // Q5: Math & analytical comfort connected to Q1
  final q5 = AssessmentQuestion(
    handsOnCustom
        ? 'How comfortable are you with the ideas and techniques behind $trackName?'
        : trackIndex == 1
        ? 'Since Data Science & AI uses math daily, how comfortable are you with stats?'
        : 'How comfortable are you with logic, formulas, or data in $trackName?',
    [
      'I enjoy stats, graphs & math',
      'I am okay with basic logic & formulas',
      'I prefer visual building over heavy math',
    ],
    category: '05 • ANALYTICAL FIT',
    subtitle: 'Helps balance theory vs. hands-on building in your roadmap.',
    optionDescriptions: handsOnCustom
        ? [
            'I like understanding why a method works, not only copying it.',
            'I can follow the basic steps without trouble.',
            'I learn fastest by doing the work itself.',
          ]
        : [
            'Probability, averages, and spotting patterns in numbers feel natural.',
            'I can handle everyday coding logic without trouble.',
            'I learn fastest by building real screens and features.',
          ],
  );

  // Q6: Collaboration style connected to Q2 experience
  final q6 = AssessmentQuestion(
    isBeginner
        ? handsOnCustom
              ? 'As a beginner in $trackName, how do you learn best?'
              : 'As a beginner in $trackName, how do you learn and build best?'
        : handsOnCustom
        ? 'When working on $trackName, how do you work best?'
        : 'When building $trackName projects, how do you work best?',
    handsOnCustom
        ? [
            'With a team or mentor',
            'Solo with clear step-by-step goals',
            'A mix of working with others and practicing alone',
          ]
        : [
            'With a team or mentor',
            'Solo with clear step-by-step goals',
            'A mix of group planning & solo coding',
          ],
    category: '06 • LEARNING & TEAM STYLE',
    subtitle: 'Shapes how we recommend projects and study habits.',
    optionDescriptions: handsOnCustom
        ? [
            'Sharing ideas, asking questions, and learning with other people.',
            'Working quietly at my own pace with a clear checklist.',
            'Planning with others, then practicing my part on my own.',
          ]
        : [
            'Sharing ideas, asking questions, and building with classmates.',
            'Working quietly at my own pace with a clear checklist.',
            'Brainstorming together, then coding my part independently.',
          ],
  );

  // Q7: 6-Month Goal tailored to Q1 track + Q2 level
  final q7 = AssessmentQuestion(
    'What is your main goal in $trackName for the next 6 months?',
    [
      isBeginner
          ? 'Build my first $trackName project'
          : 'Ship a standout $trackName portfolio app',
      'Get ready for a $trackName internship',
      'Master in-demand 2026 $trackName tools',
      'Use $trackName for my Final Year Project',
    ],
    category: '07 • 6-MONTH TARGET',
    subtitle: 'Directly sets your priority action items in the final report.',
    optionDescriptions: [
      'Have a real, working project on GitHub to prove my skills.',
      'Close skill gaps and practice for technical interviews.',
      'Learn the exact tools recruiters ask for in 2026.',
      'Deliver a strong, demo-ready capstone project.',
    ],
  );

  // Q8: Weekly time connected to Q7 goal
  final selectedGoalLabel = q7.options[goalIndex.clamp(0, q7.options.length - 1)];
  final q8 = AssessmentQuestion(
    'To reach "$selectedGoalLabel", how much time can you give each week?',
    [
      '2–4 hours a week',
      '5–8 hours a week',
      '10+ hours a week',
    ],
    category: '08 • WEEKLY PACE',
    subtitle: 'Calibrates your timeline based on your chosen 6-month target.',
    optionDescriptions: [
      'Steady weekend progress alongside university classes.',
      'Consistent practice several evenings a week.',
      'Fast-track pace to reach your goal as quickly as possible.',
    ],
  );

  return [q1, q2, q3, q4, q5, q6, q7, q8];
}

/// Resolves a 4-phase roadmap. Prefers a generated list, then CV phases,
/// then a keyword catalog, then the static sample phases.
List<RoadmapPhase> resolveRoadmapPhases({
  Map<String, dynamic>? cvProfile,
  String careerGoal = starterCareerGoal,
  List<Map<String, dynamic>>? generatedPhases,
}) {
  final fromGenerated = _phasesFromMaps(generatedPhases);
  if (fromGenerated.isNotEmpty) return fromGenerated;

  final fromCv = _phasesFromMaps(cvProfile?['roadmapPhases']);
  if (fromCv.isNotEmpty) return fromCv;

  final domainText = _extractDomainText(cvProfile, careerGoal);

  if (domainText.contains('data science') ||
      domainText.contains('pandas') ||
      domainText.contains('machine learning') ||
      domainText.contains('scikit') ||
      domainText.contains('analytics') ||
      domainText.contains('ai') && domainText.contains('data')) {
    return _dataSciencePhases;
  }
  if (domainText.contains('cyber') ||
      domainText.contains('security') ||
      domainText.contains('owasp') ||
      domainText.contains('penetration') ||
      domainText.contains('siem')) {
    return _cybersecurityPhases;
  }
  if (domainText.contains('cloud') ||
      domainText.contains('devops') ||
      domainText.contains('kubernetes') ||
      domainText.contains('docker') ||
      domainText.contains('aws')) {
    return _cloudDevOpsPhases;
  }
  if (domainText.contains('ui/ux') ||
      domainText.contains('figma') ||
      domainText.contains('product design')) {
    return _uiUxPhases;
  }
  if (domainText.contains('full-stack') ||
      domainText.contains('react') ||
      domainText.contains('node') ||
      domainText.contains('web')) {
    return _fullStackPhases;
  }

  return roadmapPhases;
}

List<RoadmapPhase> _phasesFromMaps(Object? rawPhases) {
  if (rawPhases is! List || rawPhases.isEmpty) return const [];
  final parsed = <RoadmapPhase>[];
  for (var i = 0; i < rawPhases.length; i++) {
    final item = rawPhases[i];
    if (item is Map) {
      final m = Map<String, dynamic>.from(item);
      final rawMilestones = m['milestones'];
      final milestones = rawMilestones is List
          ? [for (final s in rawMilestones) s.toString()]
          : const <String>[];
      parsed.add(
        RoadmapPhase(
          m['id']?.toString() ?? 'phase_${i + 1}',
          m['title']?.toString() ?? 'Phase ${i + 1}',
          m['detail']?.toString() ?? '',
          phaseTag: m['phaseTag']?.toString() ?? 'PHASE 0${i + 1}',
          duration: m['duration']?.toString() ?? '2 Weeks',
          milestones: milestones,
        ),
      );
    }
  }
  return parsed;
}

String _extractDomainText(Map<String, dynamic>? cvProfile, String careerGoal) {
  if (cvProfile == null) return careerGoal.toLowerCase();
  final buf = StringBuffer()..write(careerGoal.toLowerCase());
  final tracks = cvProfile['recommendedTracks'];
  if (tracks is List && tracks.isNotEmpty && tracks.first is Map) {
    buf.write(' ${tracks.first['title']} ${tracks.first['reason']}');
  }
  final skills = cvProfile['extractedSkills'];
  if (skills is List) {
    buf.write(' ${skills.join(' ')}');
  }
  return buf.toString().toLowerCase();
}

const _dataSciencePhases = [
  RoadmapPhase(
    'ds_1',
    'Python, SQL & Exploratory Data Analysis',
    'Master data cleaning, feature inspection, and SQL querying on messy real-world datasets.',
    phaseTag: 'PHASE 01',
    duration: 'Weeks 1–2',
    milestones: [
      'Clean & merge 2 multi-table CSV datasets with Pandas',
      'Write window functions & aggregations in PostgreSQL',
      'Publish an EDA notebook with clear visual storytelling',
    ],
  ),
  RoadmapPhase(
    'ds_2',
    'Statistical Inference & Machine Learning',
    'Build supervised/unsupervised models with proper cross-validation and error metrics.',
    phaseTag: 'PHASE 02',
    duration: 'Weeks 3–5',
    milestones: [
      'Train regression & tree-based models in Scikit-Learn',
      'Design an A/B test & evaluate precision/recall trade-offs',
      'Add SHAP feature-importance explanations to your model',
    ],
  ),
  RoadmapPhase(
    'ds_3',
    'End-to-End ML Pipeline & Live Dashboard',
    'Ship a deployed prediction app or BI dashboard backed by reproducible pipelines.',
    phaseTag: 'PHASE 03',
    duration: 'Weeks 6–7',
    milestones: [
      'Wrap your trained model in a FastAPI or Streamlit service',
      'Track experiments & metrics cleanly in GitHub',
      'Present business impact metrics in the README',
    ],
  ),
  RoadmapPhase(
    'ds_4',
    'Data Science Portfolio & Technical Interviews',
    'Prepare SQL, probability, and ML case-study walkthroughs for data roles.',
    phaseTag: 'PHASE 04',
    duration: 'Week 8+',
    milestones: [
      'Complete 15 timed SQL & Python data-manipulation drills',
      'Polish 2 end-to-end case studies on GitHub/Kaggle',
      'Apply to Data Science & ML Analyst internships',
    ],
  ),
];

const _cybersecurityPhases = [
  RoadmapPhase(
    'sec_1',
    'Networking, Linux & Security Foundations',
    'Solidify TCP/IP, DNS, HTTP internals, and Linux command-line administration.',
    phaseTag: 'PHASE 01',
    duration: 'Weeks 1–2',
    milestones: [
      'Inspect live packets and HTTP headers with Wireshark',
      'Practice Linux permissions, SSH hardening & bash scripting',
      'Complete 5 beginner TryHackMe / OverTheWire labs',
    ],
  ),
  RoadmapPhase(
    'sec_2',
    'Web, API & Cloud Vulnerability Testing',
    'Identify and remediate OWASP Top 10 flaws and misconfigured cloud IAM rules.',
    phaseTag: 'PHASE 02',
    duration: 'Weeks 3–5',
    milestones: [
      'Exploit & patch SQLi, XSS, and broken auth in a lab app',
      'Audit Firebase/AWS IAM policies for least-privilege access',
      'Write a concise vulnerability report with CVSS severity',
    ],
  ),
  RoadmapPhase(
    'sec_3',
    'Automated Security Scanner / SIEM Project',
    'Build a portfolio defense tool that detects misconfigurations or suspicious logs.',
    phaseTag: 'PHASE 03',
    duration: 'Weeks 6–7',
    milestones: [
      'Build a Python/Bash scanner for open ports or API headers',
      'Set up alert rules for failed auth & anomaly patterns',
      'Document threat model & mitigations on GitHub',
    ],
  ),
  RoadmapPhase(
    'sec_4',
    'Certifications & SOC / AppSec Launch',
    'Target Security+ / Google Cybersecurity prep and defensive interview scenarios.',
    phaseTag: 'PHASE 04',
    duration: 'Week 8+',
    milestones: [
      'Practice incident-response & log-triage scenarios',
      'Publish 3 CTF write-ups demonstrating methodology',
      'Apply to SOC Analyst & Junior Security roles',
    ],
  ),
];

const _cloudDevOpsPhases = [
  RoadmapPhase(
    'cloud_1',
    'Linux, Containers & Cloud Core',
    'Containerize applications cleanly with Docker and understand cloud networking basics.',
    phaseTag: 'PHASE 01',
    duration: 'Weeks 1–2',
    milestones: [
      'Write multi-stage Dockerfiles for a backend service',
      'Set up local compose stacks with DB & cache',
      'Configure environment secrets & health checks',
    ],
  ),
  RoadmapPhase(
    'cloud_2',
    'CI/CD Pipelines & Serverless APIs',
    'Automate testing, linting, and zero-downtime cloud deployments.',
    phaseTag: 'PHASE 02',
    duration: 'Weeks 3–5',
    milestones: [
      'Build a GitHub Actions CI/CD workflow',
      'Deploy serverless functions with rate-limiting & logging',
      'Define infrastructure-as-code templates',
    ],
  ),
  RoadmapPhase(
    'cloud_3',
    'Observable Multi-Service Capstone',
    'Run a scalable cloud backend with metrics, alerts, and automated backups.',
    phaseTag: 'PHASE 03',
    duration: 'Weeks 6–7',
    milestones: [
      'Add structured logging & latency monitoring',
      'Load-test API endpoints and tune DB indexes',
      'Document architecture diagram on GitHub',
    ],
  ),
  RoadmapPhase(
    'cloud_4',
    'Cloud Certs & Platform Interviews',
    'Prepare distributed-systems trade-offs and cloud practitioner/associate exams.',
    phaseTag: 'PHASE 04',
    duration: 'Week 8+',
    milestones: [
      'Review caching, queues, and horizontal scaling',
      'Complete cloud associate practice exams',
      'Apply to Cloud & DevOps internships',
    ],
  ),
];

const _fullStackPhases = [
  RoadmapPhase(
    'web_1',
    'Modern TypeScript UI & Component Systems',
    'Build accessible, responsive web interfaces with clean state management.',
    phaseTag: 'PHASE 01',
    duration: 'Weeks 1–2',
    milestones: [
      'Build a reusable component library with responsive grids',
      'Add form validation & optimistic UI states',
      'Pass Lighthouse accessibility & performance checks',
    ],
  ),
  RoadmapPhase(
    'web_2',
    'Backend APIs, Auth & Relational/NoSQL DBs',
    'Connect frontend apps to secure REST/GraphQL APIs and persistent databases.',
    phaseTag: 'PHASE 02',
    duration: 'Weeks 3–5',
    milestones: [
      'Implement JWT/OAuth login and role-based routes',
      'Design normalized SQL tables & indexed queries',
      'Write integration tests for core API endpoints',
    ],
  ),
  RoadmapPhase(
    'web_3',
    'Deployed Full-Stack Capstone',
    'Ship an end-to-end production web app with CI/CD and live demo.',
    phaseTag: 'PHASE 03',
    duration: 'Weeks 6–7',
    milestones: [
      'Deploy frontend + backend with custom domain/HTTPS',
      'Add error monitoring & clean API documentation',
      'Record a 2-minute product walkthrough video',
    ],
  ),
  RoadmapPhase(
    'web_4',
    'System Design & Full-Stack Interviews',
    'Practice live coding, API design, and portfolio walkthroughs.',
    phaseTag: 'PHASE 04',
    duration: 'Week 8+',
    milestones: [
      'Solve 20 data-structure & DOM/async problems',
      'Practice designing URL shortener / chat architectures',
      'Apply to Full-Stack Software Engineer roles',
    ],
  ),
];

const _uiUxPhases = [
  RoadmapPhase(
    'ux_1',
    'Design Tokens, Typography & Figma Systems',
    'Build scalable component libraries with consistent spacing, color, and contrast.',
    phaseTag: 'PHASE 01',
    duration: 'Weeks 1–2',
    milestones: [
      'Create a Figma variable/token system (light & dark)',
      'Build auto-layout responsive mobile & web frames',
      'Audit WCAG AA color contrast across components',
    ],
  ),
  RoadmapPhase(
    'ux_2',
    'User Research, Flows & Prototyping',
    'Validate user journeys with wireframes, interactive prototypes, and usability tests.',
    phaseTag: 'PHASE 02',
    duration: 'Weeks 3–5',
    milestones: [
      'Conduct 5 quick user interviews & synthesize pain points',
      'Map end-to-end user flows & edge states',
      'Build a clickable Figma prototype for testing',
    ],
  ),
  RoadmapPhase(
    'ux_3',
    'Design-to-Code Handoff & Capstone',
    'Bridge design and engineering by shipping a polished interactive UI.',
    phaseTag: 'PHASE 03',
    duration: 'Weeks 6–7',
    milestones: [
      'Implement key screens in Flutter or React/CSS',
      'Document interaction specs & states for engineers',
      'Run a 5-user usability test & iterate',
    ],
  ),
  RoadmapPhase(
    'ux_4',
    'UX Case Studies & Portfolio Launch',
    'Present problem, process, trade-offs, and measurable outcomes clearly.',
    phaseTag: 'PHASE 04',
    duration: 'Week 8+',
    milestones: [
      'Publish 2 story-driven UX case studies',
      'Practice 10-minute portfolio design critiques',
      'Apply to Product Design & UI Engineering roles',
    ],
  ),
];

/// Multi-phase roadmap item. [id] is persisted in Firestore.
class RoadmapPhase {
  const RoadmapPhase(
    this.id,
    this.title,
    this.detail, {
    this.phaseTag = 'PHASE',
    this.duration = '2 Weeks',
    this.milestones = const [],
  });

  final String id;
  final String title;
  final String detail;
  final String phaseTag;
  final String duration;
  final List<String> milestones;
}

const roadmapPhases = [
  RoadmapPhase(
    'fundamentals',
    'Core Architecture & Modern UI Craft',
    'Master layered Flutter architecture, reactive state management, and responsive design systems.',
    phaseTag: 'PHASE 01',
    duration: 'Weeks 1–2',
    milestones: ['Clean Widget Tree', 'Theme System', 'Reactive State'],
  ),
  RoadmapPhase(
    'projects',
    'Cloud, Local Cache & AI Capstone Build',
    'Ship an offline-capable mobile application integrating Firestore persistence and structured AI outputs.',
    phaseTag: 'PHASE 02',
    duration: 'Weeks 3–5',
    milestones: ['Firestore Sync', 'Offline Cache', 'Structured AI Schema'],
  ),
  RoadmapPhase(
    'interviews',
    'System Design & Technical Interview Prep',
    'Practice architecture walkthroughs, API trade-off explanations, and live coding challenges.',
    phaseTag: 'PHASE 03',
    duration: 'Weeks 6–7',
    milestones: ['Architecture Pitch', 'Mock Interviews', 'Resume Optimization'],
  ),
  RoadmapPhase(
    'applications',
    'Targeted Internship & Graduate Launch',
    'Submit tailored applications backed by verified GitHub repositories and live demo builds.',
    phaseTag: 'PHASE 04',
    duration: 'Week 8+',
    milestones: ['Portfolio Case Study', 'Targeted Outreach', 'Technical Assessment'],
  ),
];

/// Career Explorer track model (Section 5 & Section 7 of Project Proposal).
class CareerTrack {
  const CareerTrack({
    required this.id,
    required this.title,
    required this.category,
    required this.fitScore,
    required this.futureProofScore,
    required this.demandBadge,
    required this.summary,
    required this.coreSkills,
    required this.recommendedElectives,
    required this.fypIdea,
    required this.advisorPrompts,
    required this.icon,
  });

  final String id;
  final String title;
  final String category;
  final int fitScore;
  final int futureProofScore;
  final String demandBadge;
  final String summary;
  final List<String> coreSkills;
  final List<String> recommendedElectives;
  final String fypIdea;
  final List<String> advisorPrompts;
  final IconData icon;
}

const careerTracks = [
  CareerTrack(
    id: 'mobile_architect',
    title: 'Cross-Platform Mobile & AI Engineer',
    category: 'Mobile & Flutter',
    fitScore: 84,
    futureProofScore: 86,
    demandBadge: 'High Industry Demand',
    summary:
        'Builds intelligent, offline-first iOS and Android applications powered by reactive state management and cloud AI endpoints.',
    coreSkills: ['Flutter & Dart', 'Riverpod', 'Firebase', 'REST / Dio', 'Local Caching'],
    recommendedElectives: [
      'Mobile Application Development',
      'Human-Computer Interaction',
      'Cloud Computing',
    ],
    fypIdea: 'Intelligent Mobile Career Advisor with On-Device Resume Parsing',
    advisorPrompts: [
      'Which portfolio projects impress mobile engineering recruiters most?',
      'How do I transition from basic Flutter UI to production Riverpod architecture?',
      'Why is cross-platform mobile development resilient against AI automation?',
    ],
    icon: Icons.phone_android_rounded,
  ),
  CareerTrack(
    id: 'ai_engineer',
    title: 'Applied AI & LLM Systems Engineer',
    category: 'AI & Data',
    fitScore: 78,
    futureProofScore: 93,
    demandBadge: 'Fastest Growth',
    summary:
        'Designs reliable AI workflows using structured output schemas, retrieval pipelines, and defensive validation layers.',
    coreSkills: ['Prompt & Schema Design', 'Python / Dart', 'Vector Search', 'API Security'],
    recommendedElectives: [
      'Artificial Intelligence',
      'Machine Learning',
      'Natural Language Processing',
    ],
    fypIdea: 'Schema-Enforced Academic & Career Skill Gap Diagnostic Engine',
    advisorPrompts: [
      'How do structured schemas prevent hallucinations in production AI apps?',
      'What math and programming foundations should I prioritize in semester 6?',
      'How can I showcase applied AI skills without expensive GPU hardware?',
    ],
    icon: Icons.psychology_rounded,
  ),
  CareerTrack(
    id: 'cloud_backend',
    title: 'Cloud & Serverless Platform Engineer',
    category: 'Cloud & DevOps',
    fitScore: 76,
    futureProofScore: 89,
    demandBadge: 'Enterprise Core',
    summary:
        'Architects scalable cloud functions, real-time NoSQL databases, authentication flows, and resilient API gateways.',
    coreSkills: ['Cloud Firestore', 'Cloud Functions', 'Docker', 'CI/CD', 'API Design'],
    recommendedElectives: [
      'Distributed Systems',
      'Cloud Computing',
      'Information Security',
    ],
    fypIdea: 'Multi-Tenant Real-Time Student Mentorship & Analytics Backend',
    advisorPrompts: [
      'What cloud security rules should every Firebase app enforce before launch?',
      'How do I bridge from frontend mobile development into cloud architecture?',
      'Which cloud certifications pair best with a Computer Science degree?',
    ],
    icon: Icons.cloud_done_rounded,
  ),
  CareerTrack(
    id: 'fullstack_product',
    title: 'Full-Stack Product Software Engineer',
    category: 'Full-Stack',
    fitScore: 74,
    futureProofScore: 82,
    demandBadge: 'Versatile Track',
    summary:
        'Owns end-to-end product delivery from responsive client interfaces to database modeling and automated testing.',
    coreSkills: ['TypeScript / Dart', 'NoSQL & SQL', 'System Design', 'Git Workflows'],
    recommendedElectives: [
      'Software Engineering',
      'Web Engineering',
      'Database Management Systems',
    ],
    fypIdea: 'University Internship Readiness & Automated Portfolio Evaluator',
    advisorPrompts: [
      'How do I balance breadth vs. depth as a full-stack graduate?',
      'What system design concepts are expected in junior engineer interviews?',
      'How should I structure my GitHub repositories for technical recruiters?',
    ],
    icon: Icons.layers_rounded,
  ),
  CareerTrack(
    id: 'data_science',
    title: 'Data Scientist & Predictive Analytics Engineer',
    category: 'Data Science',
    fitScore: 81,
    futureProofScore: 91,
    demandBadge: 'High Analytical Demand',
    summary:
        'Transforms messy operational datasets into statistical models, forecasts, and executive decision-support dashboards.',
    coreSkills: ['Python & Pandas', 'SQL', 'Scikit-Learn', 'Statistics & A/B Testing', 'Data Visualization'],
    recommendedElectives: [
      'Probability & Statistics',
      'Data Mining',
      'Machine Learning',
    ],
    fypIdea: 'Predictive Student Placement & Market Skill Demand Forecaster',
    advisorPrompts: [
      'Which end-to-end data science projects stand out to hiring managers?',
      'How much statistics vs. deep learning do junior data scientists need?',
      'How do I present model metrics and business impact on my resume?',
    ],
    icon: Icons.analytics_rounded,
  ),
  CareerTrack(
    id: 'cybersecurity',
    title: 'Cybersecurity & Cloud Defense Analyst',
    category: 'Cybersecurity',
    fitScore: 77,
    futureProofScore: 94,
    demandBadge: 'Critical Talent Shortage',
    summary:
        'Secures cloud infrastructure, APIs, and identity systems through threat modeling, penetration testing, and automated SIEM monitoring.',
    coreSkills: ['Network Security', 'OWASP Top 10', 'Linux & Bash', 'IAM & Zero Trust', 'Threat Modeling'],
    recommendedElectives: [
      'Information Security',
      'Computer Networks',
      'Cryptography',
    ],
    fypIdea: 'Automated API Vulnerability & Misconfiguration Scanner for Cloud Apps',
    advisorPrompts: [
      'Which entry-level security certifications matter most for CS graduates?',
      'How do I build a home lab or CTF portfolio that proves practical defense skills?',
      'Why is cybersecurity one of the most AI-resilient engineering careers?',
    ],
    icon: Icons.shield_rounded,
  ),
  CareerTrack(
    id: 'mlops_data_eng',
    title: 'Data & MLOps Pipeline Engineer',
    category: 'AI & Data',
    fitScore: 79,
    futureProofScore: 92,
    demandBadge: 'High Infrastructure Demand',
    summary:
        'Builds reliable ETL/ELT data pipelines, feature stores, and automated model deployment workflows at production scale.',
    coreSkills: ['Apache Spark / SQL', 'Python', 'Docker & Kubernetes', 'Airflow / dbt', 'Data Warehousing'],
    recommendedElectives: [
      'Big Data Analytics',
      'Distributed Systems',
      'Database Management Systems',
    ],
    fypIdea: 'Real-Time Streaming Telemetry & Automated Model Drift Monitor',
    advisorPrompts: [
      'How does Data Engineering differ from Data Science in day-to-day work?',
      'What portfolio pipeline project demonstrates production-ready data skills?',
      'Which cloud data warehouses should I learn first?',
    ],
    icon: Icons.hub_rounded,
  ),
  CareerTrack(
    id: 'ui_ux_product',
    title: 'Product Designer & Design Systems Engineer',
    category: 'UI/UX & Product',
    fitScore: 75,
    futureProofScore: 87,
    demandBadge: 'Design-Tech Hybrid',
    summary:
        'Bridges user research, Figma prototyping, and component-driven frontend engineering to craft high-conversion digital products.',
    coreSkills: ['Figma', 'Design Systems', 'User Research', 'Accessibility (WCAG)', 'Flutter / React UI'],
    recommendedElectives: [
      'Human-Computer Interaction',
      'Software Engineering',
      'Multimedia Systems',
    ],
    fypIdea: 'Accessible Adaptive Career Dashboard & Design Token System',
    advisorPrompts: [
      'How should a CS student structure a UX case study for product teams?',
      'What makes a hybrid designer-engineer valuable in startups?',
      'How do I test usability and accessibility in my academic projects?',
    ],
    icon: Icons.design_services_rounded,
  ),
];
