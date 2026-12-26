// Authored Phase 1 catalogue. IDs survive reordering and copy edits.
class WordEntry {
  const WordEntry({
    required this.id,
    required this.stage,
    required this.term,
    required this.type,
    required this.meaning,
    required this.example,
    required this.prompt,
    required this.stress,
    required this.usage,
    this.forms = const [],
  });

  final String id, term, type, meaning, example, prompt, stress;
  final int stage;
  final String usage;
  final List<String> forms;
}

class SpokenPrompt {
  const SpokenPrompt(this.cue, this.model);
  final String cue, model;
}

class Situation {
  const Situation(this.id, this.title, this.prompts);
  final String id, title;
  final List<SpokenPrompt> prompts;
}

class GrammarStage {
  const GrammarStage({
    required this.number,
    required this.title,
    required this.focus,
    required this.patterns,
    required this.sample,
    required this.situations,
    required this.question,
    required this.choices,
    required this.answer,
    required this.explanation,
    required this.transfer,
  });

  final int number, answer;
  final String title, focus, question, explanation, transfer;
  final List<({String label, String sentence})> patterns;
  final String sample;
  final List<Situation> situations;
  final List<String> choices;

  String get checkId => 'grammar-check-$number-v1';
}

const dictionary = <WordEntry>[
  WordEntry(
    id: "word-introduce-1",
    stage: 1,
    term: "introduce",
    type: "verb",
    meaning: "Tell people your name or someone else’s",
    example: "Let me introduce my teammate, Noor.",
    prompt: "Introduce a friend.",
    stress: "in-tro-DUCE",
    usage:
        "Introduce someone to another person. Use “myself” when you give your own name.",
    forms: ["introduces", "introduced", "introducing"],
  ),
  WordEntry(
    id: "word-teammate-1",
    stage: 1,
    term: "teammate",
    type: "noun",
    meaning: "Someone on the same team",
    example: "My teammate handles the bookings.",
    prompt: "Describe a teammate’s role.",
    stress: "TEAM-mate",
    usage: "Use “my teammate” or “a teammate” for one person.",
    forms: ["teammates", "team mate", "team mates"],
  ),
  WordEntry(
    id: "word-usually-1",
    stage: 1,
    term: "usually",
    type: "adverb",
    meaning: "On most occasions",
    example: "I usually cycle to work.",
    prompt: "Share a morning habit.",
    stress: "U-su-al-ly",
    usage: "Put “usually” before the main verb, or after “am”, “is” or “are”.",
  ),
  WordEntry(
    id: "word-join-1",
    stage: 1,
    term: "join",
    type: "verb",
    meaning: "Become part of a group or activity",
    example: "Can I join your group?",
    prompt: "Ask to take part in a class.",
    stress: "JOIN",
    usage: "Say “join the group” without adding “to”.",
    forms: ["joins", "joined", "joining"],
  ),
  WordEntry(
    id: "word-interested-in-1",
    stage: 1,
    term: "interested in",
    type: "phrase",
    meaning: "Wanting to know or do more about something",
    example: "I’m interested in learning pottery.",
    prompt: "Name a hobby using an -ing verb.",
    stress: "IN-ter-est-ed in",
    usage: "Follow “in” with a noun or an -ing verb.",
  ),
  WordEntry(
    id: "word-nice-to-meet-you-1",
    stage: 1,
    term: "nice to meet you",
    type: "phrase",
    meaning: "A friendly greeting at a first meeting",
    example: "Nice to meet you, Sam.",
    prompt: "Greet someone and add a question.",
    stress: "NICE to MEET you",
    usage:
        "Use this at a first meeting. Say “Nice to see you again” when you already know someone.",
  ),
  WordEntry(
    id: "word-recently-1",
    stage: 2,
    term: "recently",
    type: "adverb",
    meaning: "A short time ago",
    example: "Have you seen any good films recently?",
    prompt: "Ask about a recent activity.",
    stress: "RE-cent-ly",
    usage: "Try “Have you … recently?” to ask about the near past.",
  ),
  WordEntry(
    id: "word-how-often-1",
    stage: 2,
    term: "how often",
    type: "question phrase",
    meaning: "Ask about frequency",
    example: "How often do you swim?",
    prompt: "Ask about music practice.",
    stress: "how OF-ten",
    usage: "Answer with a frequency such as “twice a week”.",
  ),
  WordEntry(
    id: "word-outdoors-1",
    stage: 2,
    term: "outdoors",
    type: "adverb",
    meaning: "Outside a building",
    example: "Do you paint outdoors?",
    prompt: "Ask where someone exercises.",
    stress: "out-DOORS",
    usage:
        "Use “outdoors” on its own after a verb. Say “outdoor” before a noun.",
  ),
  WordEntry(
    id: "word-get-into-1",
    stage: 2,
    term: "get into",
    type: "phrase",
    meaning: "Begin to enjoy an activity",
    example: "How did you get into cycling?",
    prompt: "Ask about someone’s first hobby.",
    stress: "get IN-to",
    usage: "Name the activity after “into”, as in “get into running”.",
    forms: ["gets into", "got into", "getting into", "gotten into"],
  ),
  WordEntry(
    id: "word-what-about-you-1",
    stage: 2,
    term: "what about you",
    type: "question",
    meaning: "Invite the other person to answer in turn",
    example: "I prefer tea. What about you?",
    prompt: "Share a preference and invite theirs.",
    stress: "what a-BOUT YOU",
    usage:
        "Use this after answering a question to invite the other person to respond.",
  ),
  WordEntry(
    id: "word-sound-like-1",
    stage: 2,
    term: "sound like",
    type: "phrase",
    meaning: "Give an impression",
    example: "That sounds like a great trip.",
    prompt: "React to a weekend story.",
    stress: "SOUND like",
    usage:
        "Use “like” before a noun. Leave it out before an adjective, as in “That sounds fun.”",
    forms: ["sounds like", "sounded like", "sounding like"],
  ),
  WordEntry(
    id: "word-confirm-1",
    stage: 3,
    term: "confirm",
    type: "verb",
    meaning: "Check or state that a detail is correct",
    example: "Could you confirm the time?",
    prompt: "Check a room number.",
    stress: "con-FIRM",
    usage:
        "Name the detail after “confirm”, or ask “Can you confirm whether …?”",
    forms: ["confirms", "confirmed", "confirming"],
  ),
  WordEntry(
    id: "word-clarify-1",
    stage: 3,
    term: "clarify",
    type: "verb",
    meaning: "Make something easier to understand",
    example: "Could you clarify the last point?",
    prompt: "Ask about an unclear instruction.",
    stress: "CLAR-i-fy",
    usage: "Name the part you want someone to explain.",
    forms: ["clarifies", "clarified", "clarifying"],
  ),
  WordEntry(
    id: "word-appointment-1",
    stage: 3,
    term: "appointment",
    type: "noun",
    meaning: "A planned time to meet someone",
    example: "My appointment is at ten.",
    prompt: "Ask to change the time.",
    stress: "ap-POINT-ment",
    usage: "Say “make an appointment” or “book an appointment”.",
    forms: ["appointments"],
  ),
  WordEntry(
    id: "word-afternoon-1",
    stage: 3,
    term: "afternoon",
    type: "noun",
    meaning: "The part of the day after noon and before evening",
    example: "Are you free this afternoon?",
    prompt: "Offer a time after lunch.",
    stress: "af-ter-NOON",
    usage: "Say “in the afternoon” but “this afternoon”.",
    forms: ["afternoons"],
  ),
  WordEntry(
    id: "word-by-1",
    stage: 3,
    term: "by",
    type: "preposition",
    meaning: "No later than a stated time",
    example: "Please reply by noon.",
    prompt: "Ask for a reply before a deadline.",
    stress: "BY",
    usage: "“By Friday” includes Friday. “Before Friday” does not.",
  ),
  WordEntry(
    id: "word-just-to-check-1",
    stage: 3,
    term: "just to check",
    type: "phrase",
    meaning: "Politely introduce a request for confirmation",
    example: "Just to check, is that Friday?",
    prompt: "Check whether a call is online.",
    stress: "just to CHECK",
    usage:
        "Add a short question after this phrase to check your understanding.",
  ),
  WordEntry(
    id: "word-because-1",
    stage: 4,
    term: "because",
    type: "conjunction",
    meaning: "Introduces a reason",
    example: "I walked because the bus was full.",
    prompt: "Explain why you arrived early.",
    stress: "be-CAUSE",
    usage: "Give the cause after “because”.",
  ),
  WordEntry(
    id: "word-so-1",
    stage: 4,
    term: "so",
    type: "conjunction",
    meaning: "Introduces a result",
    example: "It rained, so we stayed inside.",
    prompt: "Describe what a delay caused.",
    stress: "SO",
    usage: "Put the result after “so”.",
  ),
  WordEntry(
    id: "word-run-out-of-1",
    stage: 4,
    term: "run out of",
    type: "phrase",
    meaning: "Use all of something",
    example: "We ran out of paper.",
    prompt: "Explain why you stopped cooking.",
    stress: "run OUT of",
    usage: "Put the thing that is gone after “of”.",
    forms: ["runs out of", "ran out of", "running out of"],
  ),
  WordEntry(
    id: "word-halfway-1",
    stage: 4,
    term: "halfway",
    type: "adverb",
    meaning: "At the middle of a process or journey",
    example: "We stopped halfway through the tour.",
    prompt: "Describe a pause in a task.",
    stress: "half-WAY",
    usage: "Use “halfway through” for an activity or process.",
  ),
  WordEntry(
    id: "word-opposite-1",
    stage: 4,
    term: "opposite",
    type: "preposition",
    meaning: "Across from something",
    example: "The café is opposite the bank.",
    prompt: "Locate a shop.",
    stress: "OP-po-site",
    usage: "Put the landmark directly after “opposite”.",
  ),
  WordEntry(
    id: "word-then-1",
    stage: 4,
    term: "then",
    type: "adverb",
    meaning: "At the next step",
    example: "Go straight, then turn right.",
    prompt: "Give two directions.",
    stress: "THEN",
    usage: "Use “then” to move from one instruction to the next.",
  ),
  WordEntry(
    id: "word-prefer-1",
    stage: 5,
    term: "prefer",
    type: "verb",
    meaning: "Like one option more",
    example: "I’d prefer an earlier train.",
    prompt: "Choose between two times.",
    stress: "pre-FER",
    usage: "To compare choices, say “I prefer tea to coffee.”",
    forms: ["prefers", "preferred", "preferring"],
  ),
  WordEntry(
    id: "word-instead-1",
    stage: 5,
    term: "instead",
    type: "adverb",
    meaning: "As a replacement",
    example: "Can we walk instead?",
    prompt: "Suggest another activity.",
    stress: "in-STEAD",
    usage: "Use “instead of” before the option you are replacing.",
  ),
  WordEntry(
    id: "word-would-you-mind-1",
    stage: 5,
    term: "would you mind",
    type: "phrase",
    meaning: "Ask someone politely to do something",
    example: "Would you mind closing the door?",
    prompt: "Ask someone to wait.",
    stress: "would you MIND",
    usage: "Follow “mind” with an -ing verb such as “waiting”.",
  ),
  WordEntry(
    id: "word-priority-1",
    stage: 5,
    term: "priority",
    type: "noun",
    meaning: "Something needing attention first",
    example: "Our first priority is safety.",
    prompt: "Explain what matters most today.",
    stress: "pri-OR-i-ty",
    usage: "Say “top priority” for the most important item.",
    forms: ["priorities"],
  ),
  WordEntry(
    id: "word-acknowledge-1",
    stage: 5,
    term: "acknowledge",
    type: "verb",
    meaning: "Show that you recognize something",
    example: "I want to acknowledge your concern.",
    prompt: "Recognize a teammate’s effort.",
    stress: "ac-KNOW-ledge",
    usage: "Name the effort or concern you recognize. You can still disagree.",
    forms: ["acknowledges", "acknowledged", "acknowledging"],
  ),
  WordEntry(
    id: "word-how-about-1",
    stage: 5,
    term: "how about",
    type: "phrase",
    meaning: "Introduce a suggestion",
    example: "How about meeting after lunch?",
    prompt: "Suggest a new venue.",
    stress: "how a-BOUT",
    usage: "Follow this phrase with a noun or an -ing verb.",
  ),
  WordEntry(
    id: "word-available-1",
    stage: 6,
    term: "available",
    type: "adjective",
    meaning: "Free to use or ready to help",
    example: "Is a smaller room available?",
    prompt: "Ask about a seat.",
    stress: "a-VAIL-a-ble",
    usage: "For a meeting, ask “Are you available at …?”",
  ),
  WordEntry(
    id: "word-booking-1",
    stage: 6,
    term: "booking",
    type: "noun",
    meaning: "An arrangement to keep a place for someone",
    example: "I’d like to change my booking.",
    prompt: "Correct a reservation date.",
    stress: "BOOK-ing",
    usage: "Say “make”, “change” or “cancel” a booking.",
    forms: ["bookings"],
  ),
  WordEntry(
    id: "word-approve-1",
    stage: 6,
    term: "approve",
    type: "verb",
    meaning: "Officially agree to something",
    example: "Can you approve the draft today?",
    prompt: "Ask for a decision.",
    stress: "ap-PROVE",
    usage:
        "Use “approve the plan” to give permission. “Approve of” means to think well of something.",
    forms: ["approves", "approved", "approving"],
  ),
  WordEntry(
    id: "word-handover-1",
    stage: 6,
    term: "handover",
    type: "noun",
    meaning: "A transfer of work or responsibility",
    example: "Let’s plan the handover for Monday.",
    prompt: "Name who takes over.",
    stress: "HAND-o-ver",
    usage: "Use “handover” for the event and “hand over” for the action.",
    forms: ["handovers"],
  ),
  WordEntry(
    id: "word-follow-up-1",
    stage: 6,
    term: "follow up",
    type: "phrase",
    meaning: "Contact again or take another step",
    example: "I’ll follow up with the supplier.",
    prompt: "Promise a later call.",
    stress: "fol-low UP",
    usage: "Follow up with a person or on an issue.",
    forms: ["follows up", "followed up", "following up"],
  ),
  WordEntry(
    id: "word-in-case-1",
    stage: 6,
    term: "in case",
    type: "phrase",
    meaning: "To prepare for a possibility",
    example: "Take a copy in case the original gets lost.",
    prompt: "Offer a backup plan.",
    stress: "in CASE",
    usage: "Name a possible problem after “in case” to explain a precaution.",
  ),
];

const stages = <GrammarStage>[
  GrammarStage(
    number: 1,
    patterns: [
      (label: 'Role', sentence: 'I’m a teacher.'),
      (label: 'Routine', sentence: 'I teach every Tuesday.'),
    ],
    sample: 'Hi, I’m Alex. I live upstairs. Have you just moved in?',
    title: "Introductions",
    focus:
        "Use “I’m” for identity or state and a simple present verb for routines. “I’m work here” becomes “I work here.” “I’m working here this week” describes a temporary situation.",
    question: "She ___ here.",
    choices: ["work", "works"],
    answer: 1,
    explanation:
        "In a positive simple present statement, she normally takes the verb ending -s. Compare “Does she work here?”",
    transfer:
        "Meet a neighbor in a lift. Share one detail and invite a reply. Did you leave room for the other person to speak?",
    situations: [
      Situation("1A", "New teammate", [
        SpokenPrompt(
          "Give your name and role",
          "I’m Sara. I’m a designer on the mobile team.",
        ),
        SpokenPrompt(
          "Say where you usually work",
          "I usually work from home on Fridays.",
        ),
        SpokenPrompt("Invite your teammate to speak", "What do you work on?"),
      ]),
      Situation("1B", "Evening class", [
        SpokenPrompt(
          "Introduce yourself to the person beside you",
          "Hi, I’m Dev. Is this your first class too?",
        ),
        SpokenPrompt(
          "Share an interest and a routine",
          "I enjoy cooking. I try a new recipe every Sunday.",
        ),
        SpokenPrompt("Ask about a shared interest", "Do you like cooking too?"),
      ]),
    ],
  ),
  GrammarStage(
    number: 2,
    patterns: [
      (label: 'Present', sentence: 'Where do you play?'),
      (label: 'Past', sentence: 'Where did you play?'),
    ],
    sample:
        'What kind of music did they play? Was it your first time hearing that band?',
    title: "Follow-up questions",
    focus:
        "Use do or does for present questions and did for past questions with ordinary verbs. The following verb stays in its base form. “Where did you went?” becomes “Where did you go?”",
    question: "Does your friend ___ chess?",
    choices: ["plays", "play"],
    answer: 1,
    explanation:
        "Does already carries the agreement. When “what” is the subject, as in “What happened?”, no extra did is needed.",
    transfer:
        "Someone mentions a concert. Ask one question about the music and another based on their reply.",
    situations: [
      Situation("2A", "Weekend", [
        SpokenPrompt(
          "Your friend went hiking. Ask where",
          "Where did you go hiking?",
        ),
        SpokenPrompt(
          "Ask about the trip using the past of be",
          "How was the weather?",
        ),
        SpokenPrompt(
          "Respond to “We missed the bus”",
          "Oh no! How did you get home?",
        ),
      ]),
      Situation("2B", "Hobby", [
        SpokenPrompt(
          "Your classmate paints. Ask about frequency",
          "How often do you paint?",
        ),
        SpokenPrompt(
          "Their sister paints too. Ask about her",
          "Does she paint outdoors?",
        ),
        SpokenPrompt(
          "Ask what started their interest",
          "What made you try painting?",
        ),
      ]),
    ],
  ),
  GrammarStage(
    number: 3,
    patterns: [
      (label: 'Direct', sentence: 'When does it start?'),
      (label: 'Polite', sentence: 'Could you tell me when it starts?'),
    ],
    sample:
        'Which entrance should I use? And just to check, do you mean eight in the morning?',
    title: "Clarify",
    focus:
        "A direct question can be “When does it start?” After “Could you tell me”, use statement order, as in “Could you tell me when it starts?” Use at for a clock time, on for a day and in for a general part of the day.",
    question: "Do you know ___?",
    choices: ["where is the entrance", "where the entrance is"],
    answer: 1,
    explanation:
        "“Do you know” starts the question. After “where”, keep the subject before the verb in “the entrance is”.",
    transfer:
        "You hear “Meet me at the station at eight.” Check the entrance and whether the speaker means morning or evening.",
    situations: [
      Situation("3A", "Appointment", [
        SpokenPrompt(
          "Check the day and time",
          "Just to check, are we meeting on Thursday at three?",
        ),
        SpokenPrompt(
          "Check which part of the day",
          "Did you mean ten in the morning?",
        ),
        SpokenPrompt(
          "Ask politely about the room",
          "Could you tell me which room we’re in?",
        ),
      ]),
      Situation("3B", "Delivery", [
        SpokenPrompt(
          "Check if the date changed",
          "Has the delivery moved to Friday?",
        ),
        SpokenPrompt(
          "Ask when the driver will arrive",
          "Could you confirm when the driver will arrive?",
        ),
        SpokenPrompt(
          "Repeat the arrangement for confirmation",
          "So I should be home by noon, right?",
        ),
      ]),
    ],
  ),
  GrammarStage(
    number: 4,
    patterns: [
      (label: 'Reason', sentence: 'I walked because the bus was late.'),
      (label: 'Result', sentence: 'The bus was late, so I walked.'),
    ],
    sample:
        'The bridge is closed, so take the next left. Walk past the park. Then turn right at the café.',
    title: "Explain",
    focus:
        "Because introduces a reason. So introduces a result. “Because the bus was late, so I missed the train” can become “I missed the train because the bus was late.” For instructions, lead with a verb.",
    question: "The gate was locked, ___ we used another entrance.",
    choices: ["because", "so"],
    answer: 1,
    explanation:
        "“So” links the locked gate to its result. “Because” would introduce a reason instead.",
    transfer:
        "Explain a route change to a visitor in three sentences. Can they identify the reason and the next action?",
    situations: [
      Situation("4A", "A problem", [
        SpokenPrompt(
          "Say what happened",
          "The printer stopped halfway through the job.",
        ),
        SpokenPrompt(
          "Give a reason",
          "I couldn’t finish because we ran out of paper.",
        ),
        SpokenPrompt(
          "Explain the result and your next action",
          "The shop was closed, so I ordered paper online.",
        ),
      ]),
      Situation("4B", "Directions", [
        SpokenPrompt(
          "Give the first step",
          "First, take the lift to the second floor.",
        ),
        SpokenPrompt(
          "Link two instructions",
          "Turn left, then walk past reception.",
        ),
        SpokenPrompt(
          "Give a landmark and check understanding",
          "The office is opposite the stairs. Can you see it?",
        ),
      ]),
    ],
  ),
  GrammarStage(
    number: 5,
    patterns: [
      (label: 'Suggestion', sentence: 'Could we wait here?'),
      (label: 'Request', sentence: 'Would you mind waiting here?'),
    ],
    sample:
        'That restaurant sounds lovely. I’m on a tight budget. How about the café near the park instead?',
    title: "Opinions",
    focus:
        "Could softens a suggestion. After would you mind, use an -ing form when asking someone to do something. “Would you mind to wait?” becomes “Would you mind waiting?”",
    question: "Could we ___ the call?",
    choices: ["moving", "move"],
    answer: 1,
    explanation:
        "Could takes the base verb. Compare “How about moving the call?”",
    transfer:
        "A friend wants an expensive restaurant. Acknowledge their choice, explain your budget and offer another idea.",
    situations: [
      Situation("5A", "Meeting time", [
        SpokenPrompt(
          "Suggest moving a meeting",
          "Could we meet at four instead?",
        ),
        SpokenPrompt(
          "Make a polite request",
          "Would you mind sending a new invitation?",
        ),
        SpokenPrompt(
          "Give a reason without blaming anyone",
          "I’d prefer Friday because the whole team can join.",
        ),
      ]),
      Situation("5B", "Priorities", [
        SpokenPrompt(
          "Recognize the other view",
          "I see why the deadline matters.",
        ),
        SpokenPrompt(
          "Contrast your view respectfully",
          "I agree it’s urgent, but we still need a safety check.",
        ),
        SpokenPrompt(
          "Offer an alternative",
          "How about testing the change before lunch?",
        ),
      ]),
    ],
  ),
  GrammarStage(
    number: 6,
    patterns: [
      (label: 'Condition', sentence: 'If the room is free, we can use it.'),
      (label: 'Commitment', sentence: 'If it opens up, I’ll call.'),
    ],
    sample:
        'Can you confirm that five boxes will arrive today? We can collect the rest tomorrow. I’ll call your office at nine.',
    title: "Next steps",
    focus:
        "For realistic future plans, use present tense in the if clause and will for a predicted result or commitment. “If the room will open up, I’ll call” becomes “If the room opens up, I’ll call.”",
    question: "If she ___ tonight, I’ll explain.",
    choices: ["calls", "will call"],
    answer: 0,
    explanation:
        "Use the simple present after “if” for this ordinary future condition.",
    transfer:
        "A supplier can deliver only part of an order. Confirm the quantity, propose a backup and summarize who will call whom. Could a listener act on your summary?",
    situations: [
      Situation("6A", "Booking", [
        SpokenPrompt(
          "Explain the mismatch calmly",
          "I booked two nights, but the email shows one.",
        ),
        SpokenPrompt(
          "Ask for a possible solution",
          "If another room is available, could we move there?",
        ),
        SpokenPrompt(
          "Confirm the agreed action",
          "You’ll update the booking and email me today, right?",
        ),
      ]),
      Situation("6B", "Handover", [
        SpokenPrompt(
          "Summarize what is ready",
          "I’ve finished the notes and shared the draft.",
        ),
        SpokenPrompt(
          "Name a dependency and a commitment",
          "If you approve it by three, I’ll send it today.",
        ),
        SpokenPrompt(
          "Clarify who owns the next step",
          "Can we confirm who will follow up tomorrow?",
        ),
      ]),
    ],
  ),
];
