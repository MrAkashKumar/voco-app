// Each demonstration traces the initial consonant into an open vowel.
enum MouthShape { closed, teeth, round, between, ridge, groove }

class SoundLesson {
  const SoundLesson(
    this.title,
    this.shape,
    this.example,
    this.form,
    this.release,
    this.words,
    this.practice,
  );
  final MouthShape shape;
  final String title, example, form, release, words, practice;
}

const soundLessons = [
  SoundLesson(
    'P · pop',
    MouthShape.closed,
    'pop',
    'Close both lips lightly. Keep your tongue low.',
    'Open your lips with a small puff of air. Let the vowel follow.',
    'pop / park / pair',
    'Ask a friend to park by the path.',
  ),
  SoundLesson(
    'M · mop',
    MouthShape.closed,
    'mop',
    'Bring both lips together gently. Hum with air flowing through your nose.',
    'Keep your voice on as your lips open for the vowel.',
    'mop / map / meet',
    'Tell someone where to meet on the map.',
  ),
  SoundLesson(
    'F · fog',
    MouthShape.teeth,
    'fog',
    'Rest your top teeth lightly against your lower lip.',
    'Let air slide through quietly, then lower your lip for the vowel.',
    'fog / fan / five',
    'Ask for five fresh flowers.',
  ),
  SoundLesson(
    'V · van',
    MouthShape.teeth,
    'van',
    'Touch your lower lip to your upper teeth, as for F.',
    'Add a gentle buzz. Keep your voice on as you open into the vowel.',
    'van / vote / visit',
    'Invite a visitor to see the view.',
  ),
  SoundLesson(
    'W · watch',
    MouthShape.round,
    'watch',
    'Round your lips into a small opening. Lift the back of your tongue.',
    'Glide straight into the vowel as your lips open. Keep your teeth off your lip.',
    'watch / wait / walk',
    'Ask a friend to wait while you check your watch.',
  ),
  SoundLesson(
    'TH · thought',
    MouthShape.between,
    'thought',
    'Let the tongue tip peek between your teeth. Keep it relaxed.',
    'Blow gently without a buzz. Draw the tip back as you start the vowel.',
    'thought / thin / three',
    'Ask for three things you need.',
  ),
  SoundLesson(
    'TH · that',
    MouthShape.between,
    'that',
    'Rest the tongue tip lightly between your teeth.',
    'Make a gentle voiced buzz. Bring the tip back as the vowel starts.',
    'that / this / those',
    'Point out the difference between this and that.',
  ),
  SoundLesson(
    'L · lot',
    MouthShape.ridge,
    'lot',
    'Touch the tongue tip to the ridge just behind your top teeth.',
    'Let your voice flow around the sides of your tongue. Lower the tip into the vowel.',
    'lot / light / look',
    'Ask someone to look for a lost key.',
  ),
  SoundLesson(
    'T · top',
    MouthShape.ridge,
    'top',
    'Place the tip and blade of your tongue on the ridge behind your top teeth. Stop the air briefly.',
    'Release the tongue with a small puff, then say the vowel.',
    'top / time / talk',
    'Suggest a time to talk tomorrow.',
  ),
  SoundLesson(
    'SH · shop',
    MouthShape.groove,
    'shop',
    'Round your lips slightly. Raise the front of your tongue near the roof, leaving a gap.',
    'Make a soft stream of air through the gap. Relax into the vowel.',
    'shop / share / show',
    'Ask a shop assistant to show you a shirt.',
  ),
];
