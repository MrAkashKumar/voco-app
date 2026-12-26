import 'sound_content.dart';
export 'sound_content.dart';
export 'skill_content.dart';

const topics = [
  'Delivery',
  'Introductions',
  'Booking',
  'Feedback',
  'Handover',
  'Disagreement',
  'Recap',
];

const courseStages = [
  'Start a conversation',
  'Keep it going',
  'Clarify',
  'Explain',
  'Express a view',
  'Put it together',
];

const reflections = [
  'Did I share one detail and invite a reply?',
  'Did I pick up on something the speaker said?',
  'Did I repeat the key detail and check my understanding?',
  'Could someone act on my explanation?',
  'Did I acknowledge their concern and explain my alternative?',
  'Did I confirm who does what next?',
];

class Lesson {
  final String title, opening, model, cue, change, example, transfer, response;
  final List<(String, String)> changes;
  final String? emphasis;
  const Lesson(
    this.title,
    this.opening,
    this.model,
    this.cue,
    this.change,
    this.example,
    this.transfer,
    this.response, {
    this.changes = const [],
    this.emphasis,
  });
}

const lessons = [
  Lesson(
    'New teammate',
    'Welcome! What do you do here?',
    'I’m Sara, a designer. / What do you work on?',
    'Pause after your role. Let the other person answer.',
    'Change your name and role.',
    'I’m Noor, a planner. What’s your role?',
    'A new teammate joins your table. Introduce yourself and ask a question.',
    'I’m Kai. I usually work upstairs. Which team are you joining?',
  ),
  Lesson(
    'Evening class',
    'Is this your first class?',
    'Yes, I’m Dev. / I’m interested in cooking. / What about you?',
    'Stress the first part of cooking.',
    'Try another hobby.',
    'Yes, I’m Dev. I’m interested in painting. What about you?',
    'Your new classmate asks why you joined a music class.',
    'I want to learn guitar. What do you play?',
  ),
  Lesson(
    'Weekend plans',
    'We’re going hiking this weekend.',
    'That sounds like fun! / Where are you going?',
    'Let your curiosity show on “where”.',
    'Ask about the start time.',
    'That sounds like fun! When do you set off?',
    'A friend tells you they are visiting a new museum.',
    'A new museum! What are you hoping to see?',
  ),
  Lesson(
    'A new hobby',
    'I recently started painting.',
    'How often do you paint / outdoors?',
    'Link “how often” into one thought.',
    'Ask about their first painting.',
    'What did you paint first?',
    'A classmate tells you they cycle every morning.',
    'How did you get into cycling?',
  ),
  Lesson(
    'Check a time',
    'Can we move our meeting to Thursday at three?',
    'Just to check, / did you mean three in the afternoon?',
    'Stress the end of af·ter·NOON. Emphasize the time.',
    'Try a different day and time.',
    'Just to check, is that Friday at four in the afternoon?',
    'Your appointment is now at ten. Ask which day.',
    'Could you confirm the day of my ten o’clock appointment?',
    changes: [('Thursday', 'Friday'), ('3 pm', '4 pm')],
    emphasis: 'afternoon',
  ),
  Lesson(
    'A delivery change',
    'Your boxes will arrive on Monday instead.',
    'Could you confirm / the delivery time on Monday?',
    'Make “Monday” clear.',
    'Check if they will arrive by noon.',
    'Could you confirm if the boxes will arrive by noon?',
    'A parcel is coming tomorrow. Make sure it is going to your office.',
    'Just to check, will the parcel arrive at my office tomorrow?',
  ),
  Lesson(
    'Describe a problem',
    'Why did we stop printing?',
    'We ran out of paper, / so I ordered more.',
    'Pause between the problem and its effect.',
    'Explain why a meeting started late.',
    'The train was late, so we started at nine.',
    'Your phone battery died. Explain why you missed a call.',
    'I missed your call because my battery died. Can we talk now?',
  ),
  Lesson(
    'Give directions',
    'How do I get to the bank?',
    'Go straight, / then turn left / opposite the café.',
    'Slow down for each turn.',
    'Change the turn and the landmark.',
    'Go straight, then turn right opposite the park.',
    'A visitor asks for a shop just beyond the library.',
    'Walk to the library, then look for the next door on your right.',
  ),
  Lesson(
    'Suggest a time',
    'Can we meet at eight?',
    'I know it’s urgent. / I’d prefer nine / because my train arrives late.',
    'Pause to acknowledge the request.',
    'Offer another time and reason.',
    'I know it’s urgent. Could we meet at ten after my call?',
    'Your friend wants dinner at six. You work until seven.',
    'I know you’re hungry. Could we eat at seven instead, after work?',
  ),
  Lesson(
    'Set a priority',
    'Let’s paint the room today.',
    'I like the idea, / but fixing the leak / is my priority.',
    'Give the first thought a warm tone.',
    'Suggest a time for painting.',
    'I like the idea. Could we paint after the repair tomorrow?',
    'A colleague wants a new design. Customers are waiting for a fix.',
    'I like the design. Let’s fix the problem first, then sketch tomorrow.',
  ),
  Lesson(
    'Booking mix-up',
    'We booked two seats, but only one is listed.',
    'I see the problem. / I’ll check both names / and call you by noon.',
    'Stress “I’ll” to take responsibility.',
    'Change the number of seats and the deadline.',
    'I’ll check all three names and call you by five.',
    'Two rooms were booked under one name. Agree how to resolve this.',
    'Could you send both names? I’ll check the rooms and reply today.',
  ),
  Lesson(
    'Work handover',
    'Can you take over the orders today?',
    'Yes, I’ll handle orders. / Could you send the list / by ten?',
    'Separate each person’s role.',
    'Change the task and deadline.',
    'I’ll handle bookings. Could you send the details by three?',
    'Your partner needs someone to cover calls. Confirm a handover.',
    'I’ll take calls from noon. Please send the notes by eleven.',
  ),
];

typedef Drill = (String, String, String);
const voiceDrills = <Drill>[
  (
    'Phrase breaks',
    'The labels are ready. / The boxes arrive tomorrow.',
    'Pause at the change of idea.',
  ),
  (
    'Names',
    'I’m Noor. / Meet my teammate Sam.',
    'Give each name a clear beat.',
  ),
  (
    'Number groups',
    'At ten thirty / in room forty.',
    'Say each number as one group.',
  ),
  (
    'Warmth',
    'Thank you / for telling me.',
    'Slow your first few words. Try a warmer ending.',
  ),
  (
    'Word stress',
    'I wanted / the blue one.',
    'Stress “blue”, then “I”. How does the meaning change?',
  ),
  (
    'Deliberate pause',
    'I see your point. / What if we start small?',
    'Pause before suggesting a change.',
  ),
  (
    'Closing cadence',
    'We agreed to try. / Let’s meet tomorrow.',
    'Let your pitch settle on tomorrow.',
  ),
  (
    'Easy start',
    'Hello, / how are you today?',
    'Use an easy speaking voice. Rest whenever you like.',
  ),
  (
    'Clear endings',
    'Pack the bags / and check the tags.',
    'Finish each sound without pushing.',
  ),
  (
    'Pacing',
    'First turn right, / then cross the road.',
    'Give both actions equal time.',
  ),
  (
    'Curiosity',
    'Can we send / the labels today?',
    'Try curiosity, then a firm request. Which word stands out?',
  ),
  (
    'Expression',
    'You’re here / already!',
    'Try surprise, then quiet relief. What changed?',
  ),
  (
    'Smooth linking',
    'Pick it up / and pass it on.',
    'Join “pick it up” smoothly. Try again with “send it out”.',
  ),
  (
    'A gentle pitch lift',
    'Is this your seat? / May I sit here?',
    'Lift your pitch slightly at the end of each question. Ask about a free table next.',
  ),
  (
    'Correct a detail',
    'I said thirteen, / not thirty.',
    'Stress the last part of thirteen and the first part of thirty. Try fourteen and forty.',
  ),
  (
    'A steady stream',
    'We can start now, / or wait for the others.',
    'Say each half comfortably. Pause at the comma, then offer two plans of your own.',
  ),
  (
    'Clear final sounds',
    'She checked the lists / and packed the gifts.',
    'Keep the last sounds in checked and packed short. Avoid adding an extra vowel.',
  ),
  (
    'Emphasis in a list',
    'We need paper, / pencils / and a ruler.',
    'Give each item a beat. Let your pitch settle on the last one. Name three things on your desk.',
  ),
  (
    'A calm interruption',
    'Excuse me, / could I add one point?',
    'Start gently, pause, then stress “one”. Add a suggestion in your own words.',
  ),
  (
    'Confident summary',
    'We fixed the issue. / The next step is testing.',
    'Stress “fixed” and “testing”. Summarise a task you completed and what comes next.',
  ),
];

final studio = List<Drill>.unmodifiable([
  ...voiceDrills,
  for (final sound in soundLessons) (sound.title, sound.words, sound.practice),
]);
const arenaCues = [
  'Keep the first consonant clear.',
  'Let both consonants in each group come through.',
  'Switch gently between S and SH.',
  'Round your lips for W. Touch lower lip to teeth for V.',
  'Try a light tongue tap behind your teeth for L.',
  'Rehearse each half. Hide the text and try from memory.',
  'Pause between ideas. Repeat with a different key word.',
  'Separate S, SH and CH. Say each half slowly, then join them without rushing.',
  'Keep the final consonants audible before the next group begins. Try two clean rounds.',
  'Use three short beats. Start slowly, then try the whole line from memory.',
];

const arena = [
  'Big bags / by Ben',
  'Pat packs / pink pens',
  'Two tall / tin towers',
  'Dan digs / deep ditches',
  'Kim keeps / clean cups',
  'Blue blocks / black boxes',
  'Bright bells / bring smiles',
  'Blue boxes / bright labels',
  'Green grapes / grow slowly',
  'Small snails / slide south',
  'Seven seats / six steps',
  'She shares / soft shoes',
  'Sasha sells / shiny spoons',
  'Sam shares / six shirts',
  'Soft sheets / shade seven seats',
  'We waved / at five vans',
  'Vera wore / a warm vest',
  'Warm waves / cover five caves',
  'We visit / very wide valleys',
  'Will saves / seven woven vests',
  'Lily reads / Riley’s letters',
  'Red lights / line the road',
  'Laura rolls / little red ribbons',
  'Larry rarely / loses letters',
  'Really lovely / lemon rolls',
  'Three friends / threaded thin ribbons',
  'Fresh fruit / from five farms',
  'Thin threads / through thick cloth',
  'Four thoughtful friends / found fresh figs',
  'Three fresh loaves / fell from the shelf',
  'Six swift swimmers / switched lanes twice',
  'Bright blue boats / drift past rocky bridges',
  'Clever cooks / quickly clean cracked cups',
  'Twelve train tickets / slipped through small slots',
  'Three little lorries / rolled round the narrow road',
  'Six shy chefs / chose shiny silver spoons',
  'Sheila switched seats / as Charlie shuffled sheets',
  'Sasha stitched six patches / on seven checked shirts',
  'Chase chose cheese / while Sue sliced shallots',
  'Sharp scissors snipped / six short strips of silk',
  'Max stacked six desks / next to twelve black chests',
  'The guests checked their lists / and packed their last gifts',
  'Kate fixed cracked clocks / while Jack stacked thick blocks',
  'Six skilled scouts / crossed both steep slopes',
  'Frost swept past / the last three street lamps',
  'Three brave brothers / brought bright brass brushes / through the crowded square',
  'Rory rarely lends / Lily’s little blue ruler / to the library clerk',
  'Twelve swift cyclists / switched tracks twice / before the final stretch',
  'Five weary weavers / wove vivid violet vines / into wide wool scarves',
  'Freshly pressed shirts / slipped from six shelves / onto freshly swept steps',
];

const speak = <Drill>[
  (
    'Explain a delay and confirm what you can send today.',
    'The boxes are due Thursday. I can send the labels by three today. Does that help?',
    'Did you include the change, action and time?',
  ),
  (
    'Tell a story about a parcel that went missing.',
    'My parcel went next door. I checked the label and my neighbor brought it over.',
    'What solved the problem?',
  ),
  (
    'Introduce yourself to your new team and ask a question.',
    'Hi, I’m Yu. I handle bookings. What do you work on?',
    'Did you leave room for a reply?',
  ),
  (
    'Describe your perfect weekend to a new friend.',
    'I’d hike near the lake, then cook for friends. What about you?',
    'Did you give a specific detail?',
  ),
  (
    'Choose a time for an appointment and check the location.',
    'Eleven works well. Is that at the town hall?',
    'Did you check where to meet?',
  ),
  (
    'Tell a story about changing travel plans.',
    'My bus was late. I booked a later train and still arrived before dinner.',
    'Were the events in order?',
  ),
  (
    'Paraphrase a concern about unclear instructions. Offer a fix.',
    'It sounds like the steps were confusing. I’ll number them today.',
    'Did you name the issue before the fix?',
  ),
  (
    'Give feedback on a community event.',
    'The music was great. Could we provide seats next time?',
    'Was your suggestion concrete?',
  ),
  (
    'Explain who will handle calls and who will send notes.',
    'I’ll take the calls. Jo, could you send the notes before noon?',
    'Did you name both roles?',
  ),
  (
    'Describe a time someone helped you finish a task.',
    'I was running late. Ray packed the bags while I checked the tickets.',
    'Could a listener picture the help?',
  ),
  (
    'Suggest a compromise between repairs and a fresh design.',
    'The design matters. Let’s finish repairs today and sketch tomorrow.',
    'Did you acknowledge both priorities?',
  ),
  (
    'Disagree respectfully about where to eat.',
    'I like that café too, but it’s busy. Could we try the park?',
    'Did you explain your reason?',
  ),
  (
    'Summarize two decisions and ask about the remaining detail.',
    'We’ll meet Friday and bring lunch. Who will book the room?',
    'Did you close with a clear question?',
  ),
  (
    'Recap a trip with friends and agree on a next step.',
    'We loved the lake but missed the ferry. Shall I check times for next week?',
    'Did you invite a reply?',
  ),
];

typedef Scenario = (String, String, String, String, String);
const connect = <Scenario>[
  (
    'I promised the customer an update. I’m worried we’ll miss it.',
    'What does the customer need first?',
    'We already discussed this.',
    'Ask what matters before proposing a fix.',
    'I hear you. I can send the labels by three. Would that help?',
  ),
  (
    'I’m new here and I don’t know anyone.',
    'Who would you like to meet?',
    'Everyone knows each other here.',
    'An invitation gives them a way in.',
    'Starting can be tough. I’m Mira. Can I introduce you to Jo?',
  ),
  (
    'I can only come after lunch.',
    'Which afternoon slot suits you?',
    'Mornings are quieter.',
    'Respect the time constraint.',
    'Let’s try two. Is the town hall convenient?',
  ),
  (
    'I couldn’t follow the instructions.',
    'Which part was unclear?',
    'I wrote them carefully.',
    'Ask for the confusing step before defending the instructions.',
    'Thanks for telling me. Could we review the first step together?',
  ),
  (
    'I’m worried about missing calls while I’m away.',
    'When will you be away?',
    'I get a lot of calls too.',
    'Clarify timing to arrange cover.',
    'I understand. I can take the calls. Can you send your notes?',
  ),
  (
    'I want the new design finished first.',
    'What makes it urgent?',
    'My plan is better.',
    'Explore the reason for their priority.',
    'I see the deadline matters. Could we finish repairs today and sketch tomorrow?',
  ),
  (
    'We agreed on the day and lunch, but I’m still unsure.',
    'What do we still need to decide?',
    'We agreed already.',
    'Invite the open question.',
    'Yes, Friday and lunch are settled. Shall we confirm the room?',
  ),
  (
    'The customer has already received the labels.',
    'What do they need next?',
    'We should send the labels.',
    'Update your plan when the situation changes.',
    'Good to know. Would a delivery update help now?',
  ),
];
