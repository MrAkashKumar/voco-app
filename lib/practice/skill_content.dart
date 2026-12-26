class SpeakingSkill {
  const SpeakingSkill(this.title, this.tip, this.prompt, this.check);
  final String title, tip, prompt, check;
}

// Each skill reuses the recorded model from the corresponding course lesson.
const speakingSkills = [
  SpeakingSkill(
    'Invite a reply',
    'Share one detail, pause, then ask a question the other person can answer easily.',
    'You meet a neighbour in the lift. Introduce yourself, mention your floor and invite a reply.',
    'Did you give your neighbour a turn to speak?',
  ),
  SpeakingSkill(
    'Find common ground',
    'Name an interest before asking about theirs. A specific hobby gives them something to respond to.',
    'You join a walking group. Say what you enjoy about walking and ask about their favourite route.',
    'Did you share an interest and ask about theirs?',
  ),
  SpeakingSkill(
    'React before asking',
    'Respond to the news first. Match your tone to the news before asking for a detail.',
    'A friend got a new job. Congratulate them and find out when they start.',
    'Did your first words show how you felt about the news?',
  ),
  SpeakingSkill(
    'Go beyond yes or no',
    'Start with how, what or why to invite a story. Pick up a detail they just mentioned.',
    'A colleague says they bake every Sunday. Ask about how the habit began.',
    'Could they answer with just yes or no? Try an open question if so.',
  ),
  SpeakingSkill(
    'Check what you heard',
    'Repeat the detail you heard. Ask about just the part that is unclear.',
    'Your bus leaves at eight. Check whether that means morning or evening.',
    'Did you repeat the time and clear up the uncertainty?',
  ),
  SpeakingSkill(
    'Ask for specifics',
    'Replace a vague question like “What about it?” with a request for one missing detail.',
    'Your interview is on Tuesday. Ask the organiser which building to go to.',
    'Did you name the event and ask for its location?',
  ),
  SpeakingSkill(
    'Explain cause and effect',
    'Put the cause before “so”. Follow it with the action you took. Pause between the two.',
    'It started raining during a picnic. Tell a late friend why the group moved and where to find you.',
    'Will your friend know both why you moved and where to go?',
  ),
  SpeakingSkill(
    'Guide someone clearly',
    'Give one action at a time. Use a landmark the listener can see and pause before the next turn.',
    'From a hotel lobby, guide a guest past reception to the stairs on the right.',
    'Did you give the steps in walking order?',
  ),
  SpeakingSkill(
    'Offer an alternative',
    'Acknowledge their need, suggest another option and give a short reason.',
    'A friend wants to call during your class. Suggest a time that works for you.',
    'Did you give a reason and a specific time to reconnect?',
  ),
  SpeakingSkill(
    'Disagree with care',
    'Name what you like about the idea before explaining what needs to happen first.',
    'Your team wants to print invitations today. The venue is still undecided. Suggest what to do first.',
    'Did you respect the idea while explaining your priority?',
  ),
  SpeakingSkill(
    'Take responsibility',
    'Acknowledge the problem without assigning blame. Say what you will do and when they will hear back.',
    'A customer received the wrong colour. Offer to check stock and promise an update.',
    'Did you commit to a clear action and a realistic deadline?',
  ),
  SpeakingSkill(
    'Agree on next steps',
    'Use “I’ll” for your task and a direct request for theirs. Include a deadline for the handover.',
    'You are planning a trip together. Offer to book tickets and ask your friend to send travel dates.',
    'Is it clear who does each task and by when?',
  ),
];
