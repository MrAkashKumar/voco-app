/// Reading practice uses the training scripts only. Checkpoint scripts and
/// voices must stay out of training until independent assessment review.
class Passage {
  final int topic;
  final String transcript;
  final Question main, detail;
  const Passage(this.topic, this.transcript, this.main, this.detail);
}

class Question {
  final String prompt, reason;
  final List<String> answers;
  final int key;
  const Question(this.prompt, this.answers, this.key, this.reason);
}

const regions = ['Singapore', 'Philippines', 'United Kingdom', 'United States'];
const passages = [
  Passage(
    0,
    'The boxes won’t arrive until Thursday. Could you send the labels by three today so we can print them tomorrow?',
    Question(
      'What should you send today?',
      ['Boxes', 'Labels', 'Packing instructions'],
      1,
      'The boxes arrive later. Only the labels are requested.',
    ),
    Question(
      'When are they due?',
      ['Three today', 'Tomorrow morning', 'Thursday'],
      0,
      'Tomorrow is for printing. The labels are needed by three today.',
    ),
  ),
  Passage(
    1,
    'Welcome to the team! Before we start the tour at nine, please tell us your name and what you work on.',
    Question(
      'What should you do first?',
      ['Take a tour', 'Pick a team', 'Introduce yourself'],
      2,
      'The host wants to hear your name and role first.',
    ),
    Question(
      'What starts at nine?',
      ['The tour', 'Lunch', 'Training'],
      0,
      'The host says “the tour at nine”.',
    ),
  ),
  Passage(
    2,
    'We have appointments at eleven or two tomorrow. Both are at the town hall. Please choose one and confirm by noon today.',
    Question(
      'What should you choose?',
      ['A location', 'A date', 'A time'],
      2,
      'The date and place are fixed. Two times are available.',
    ),
    Question(
      'When should you reply?',
      ['Tomorrow', 'By noon today', 'At two'],
      1,
      'Noon today is the confirmation deadline.',
    ),
  ),
  Passage(
    3,
    'Your instructions were useful, but the final two steps were confusing. Could you make those clearer before the team tries again on Friday?',
    Question(
      'What is the concern?',
      ['Unclear instructions', 'Missing equipment', 'A short deadline'],
      0,
      'The last two steps were difficult to follow.',
    ),
    Question(
      'When will the team try again?',
      ['Tuesday', 'Thursday', 'Friday'],
      2,
      'The team plans a new attempt on Friday.',
    ),
  ),
  Passage(
    4,
    'I’m leaving at noon. Could you take over the calls then? Jo can send you the notes before I leave.',
    Question(
      'What will you take over?',
      ['Sending notes', 'Taking calls', 'Booking rooms'],
      1,
      'Jo handles the notes. You are asked to answer calls.',
    ),
    Question(
      'When is the handover?',
      ['Noon', 'Three', 'Five'],
      0,
      '“Then” refers to the noon departure.',
    ),
  ),
  Passage(
    5,
    'We all want a fresh design, but customers are waiting for repairs. Can we agree how to use our only free afternoon?',
    Question(
      'What is being discussed?',
      ['The price', 'A holiday', 'Competing priorities'],
      2,
      'Design and repairs compete for the same afternoon.',
    ),
    Question(
      'Who is waiting for repairs?',
      ['Designers', 'Customers', 'Managers'],
      1,
      'The speaker specifically names customers.',
    ),
  ),
  Passage(
    6,
    'We’ve agreed on Friday and we’ll bring lunch. We still need someone to book the room. Could you ask around?',
    Question(
      'What is still needed?',
      ['Someone to book a room', 'A date', 'A lunch menu'],
      0,
      'Room booking has no owner yet.',
    ),
    Question(
      'Which day is agreed?',
      ['Wednesday', 'Friday', 'Saturday'],
      1,
      'The first decision is Friday.',
    ),
  ),
  Passage(
    0,
    'Our delivery moved to Thursday. We can still prepare the order if the labels arrive today by three. Can you send them?',
    Question(
      'What can keep preparations moving?',
      ['An earlier delivery', 'Receiving the labels', 'Canceling the order'],
      1,
      'Labels allow preparation before the delivery.',
    ),
    Question(
      'When is the delivery expected?',
      ['Thursday', 'Today', 'Next month'],
      0,
      'Today is the label deadline. The delivery moved to Thursday.',
    ),
  ),
  Passage(
    1,
    'We’ve got two new teammates joining today. Let’s go around the room and share our names and roles before lunch.',
    Question(
      'What is planned?',
      ['A role change', 'A room move', 'Introductions'],
      2,
      'Everyone will share a name and role.',
    ),
    Question(
      'How many people are joining?',
      ['One', 'Two', 'Three'],
      1,
      'The speaker mentions two new teammates.',
    ),
  ),
  Passage(
    2,
    'For the town hall appointment, I can offer eleven in the morning or two in the afternoon. The earlier slot fills quickly.',
    Question(
      'What is being offered?',
      ['Two appointment times', 'Two venues', 'Two dates'],
      0,
      'The speaker offers two slots at the same venue.',
    ),
    Question(
      'Which slot fills quickly?',
      ['Two', 'Noon', 'Eleven'],
      2,
      'Eleven is the earlier of the two slots.',
    ),
  ),
  Passage(
    3,
    'The instructions were tricky to follow on a phone. Could we number each step and test the new version on Monday?',
    Question(
      'What needs improving?',
      ['The phone battery', 'The instructions', 'The network'],
      1,
      'Numbering the steps should improve the instructions.',
    ),
    Question(
      'When should they test?',
      ['Monday', 'Friday', 'Sunday'],
      0,
      'Monday is proposed for testing the revision.',
    ),
  ),
  Passage(
    4,
    'Jo will send the notes by eleven. Please look them over before you start taking calls at noon. I’ll be away all afternoon.',
    Question(
      'What is your main assignment?',
      ['Writing notes', 'Arranging lunch', 'Covering calls'],
      2,
      'Read the notes to prepare for taking calls.',
    ),
    Question(
      'Who sends the notes?',
      ['Jo', 'You', 'The caller'],
      0,
      'Jo is named at the start.',
    ),
  ),
  Passage(
    5,
    'Repairs are urgent, and the design team needs feedback by tomorrow. Can you suggest a way to fit both into our schedule?',
    Question(
      'What would help?',
      ['Canceling the design', 'A compromise', 'A longer repair'],
      1,
      'The speaker wants a way to fit both tasks in.',
    ),
    Question(
      'When is feedback due?',
      ['Next month', 'Next week', 'By tomorrow'],
      2,
      'The design team needs a reply by tomorrow.',
    ),
  ),
  Passage(
    6,
    'Friday is confirmed. Everyone is bringing lunch, but we haven’t booked the room. Who can make the booking this afternoon?',
    Question(
      'Which task remains?',
      ['Booking the room', 'Choosing the day', 'Ordering lunch'],
      0,
      'The room still needs a reservation.',
    ),
    Question(
      'When should someone make the booking?',
      ['Tomorrow', 'This afternoon', 'Friday morning'],
      1,
      'Friday is the meeting day. The booking should be made this afternoon.',
    ),
  ),
  Passage(
    0,
    'The printer needs labels today by three to prepare for Thursday’s boxes. Please email them instead of bringing paper copies.',
    Question(
      'What should you send?',
      ['Boxes', 'The printer', 'Labels'],
      2,
      'The printer needs the labels in advance.',
    ),
    Question(
      'How should you send them?',
      ['Email', 'By courier', 'By post'],
      0,
      'The speaker explicitly asks for email.',
    ),
  ),
  Passage(
    1,
    'Our new team starts at ten. Please introduce yourself in one sentence and ask the next person a question about their role.',
    Question(
      'What does the group need to do?',
      ['Submit a report', 'Introduce themselves', 'Choose a leader'],
      1,
      'Everybody should share a brief introduction.',
    ),
    Question(
      'What should the question cover?',
      ['Work hours', 'Travel plans', 'The person’s role'],
      2,
      'The question should be about what the next person does.',
    ),
  ),
];

/// Only for the optional listening check. The first four are form A, the
/// second four form B. Index modulo four is the region in both lists.
/// Never include these scripts in training search, plans or previews.
const checkpoints = [
  Passage(
    2,
    'The workshop is still on Tuesday, but the studio is being painted. Please meet us in the library at half past ten.',
    Question(
      'What has changed?',
      ['The day', 'The venue', 'The subject'],
      1,
      'The studio is being painted, so the workshop moves to the library.',
    ),
    Question(
      'When should you meet?',
      ['Ten', 'Eleven', 'Ten thirty'],
      2,
      '“Half past ten” means thirty minutes after ten.',
    ),
  ),
  Passage(
    4,
    'I can set up the tables before the fair. Could you put the signs by the entrance before the doors open at nine?',
    Question(
      'Which job is yours?',
      ['Putting up signs', 'Opening the doors', 'Setting up tables'],
      0,
      'The speaker offers to set up the tables and asks you to handle the signs.',
    ),
    Question(
      'Where should the signs go?',
      ['By the tables', 'By the entrance', 'In the car park'],
      1,
      '“By the entrance” means next to the way in.',
    ),
  ),
  Passage(
    3,
    'Thanks for the menu. The pictures look lovely, but the prices are hard to read. Could you make them larger by Friday?',
    Question(
      'What should you change?',
      ['The pictures', 'The food', 'The size of the prices'],
      2,
      'The speaker wants larger print for the prices so people can read them.',
    ),
    Question(
      'When is the change due?',
      ['Friday', 'Thursday', 'Monday'],
      0,
      '“By Friday” is the deadline for the larger print.',
    ),
  ),
  Passage(
    0,
    'The blue folders are ready for collection. The red ones are still on order, so please pick up just the blue ones after lunch.',
    Question(
      'What can you collect?',
      ['Red folders', 'Blue folders', 'Both colours'],
      1,
      'Only the blue folders are ready. The red folders have not arrived.',
    ),
    Question(
      'When should you collect them?',
      ['Before lunch', 'At noon', 'After lunch'],
      2,
      'The speaker asks you to wait until after lunch.',
    ),
  ),
  Passage(
    2,
    'The rehearsal is still on Wednesday, but the hall is under repair. Please join us in the music room at half past three.',
    Question(
      'What has changed?',
      ['The place', 'The date', 'The activity'],
      0,
      'The hall is under repair. The music room is the new place.',
    ),
    Question(
      'When should you arrive?',
      ['Three', 'Three thirty', 'Four'],
      1,
      '“Half past three” is thirty minutes after three.',
    ),
  ),
  Passage(
    4,
    'I can arrange the chairs before the talk. Could you leave the programmes on the seats before the guests arrive at six?',
    Question(
      'What should you do?',
      ['Greet the guests', 'Arrange the chairs', 'Lay out programmes'],
      2,
      'The speaker will arrange the chairs and asks you to leave the programmes.',
    ),
    Question(
      'Where do the programmes go?',
      ['On the seats', 'At the door', 'On the stage'],
      0,
      'The speaker says to leave them on the seats.',
    ),
  ),
  Passage(
    3,
    'Thanks for the poster. The colours look great, but the directions are hard to follow. Could you make them clearer by Monday?',
    Question(
      'What needs attention?',
      ['The colours', 'The directions', 'The date'],
      1,
      'The speaker likes the colours and asks for clearer directions.',
    ),
    Question(
      'When should you finish?',
      ['Tuesday', 'Saturday', 'Monday'],
      2,
      '“By Monday” tells you the latest day to finish.',
    ),
  ),
  Passage(
    0,
    'The small uniforms are ready to collect. The large ones are still being made, so please pick up just the small ones after school.',
    Question(
      'What can you collect?',
      ['Small uniforms', 'Both sizes', 'Large uniforms'],
      0,
      'The large uniforms are still being made. Only the small ones are ready.',
    ),
    Question(
      'When should you pick them up?',
      ['Before school', 'After school', 'During lunch'],
      1,
      'The request ends with the words “after school”.',
    ),
  ),
];
