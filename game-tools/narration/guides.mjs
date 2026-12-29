// Sound demonstrations are shared by *pronunciation*, never indexed by the
// answer on a card. Spelling and meaning clips are indexed by the tapped word.
export const sounds = {
  see: [['see', 'sea'], 'The hiss in snake. Sss. The vowel in bee. Eee. See.'],
  hear: [['hear', 'here'], 'Start with a little puff of air. Ear. Hear.'],
  their: [['their', 'there', 'they’re'], 'Feel the buzz at the start of this. Add air. There.'],
  pair: [['pair', 'pare', 'pear'], 'Start with the puff in pop. Add air. Pair.'],
  night: [['night', 'knight'], 'Start with the first sound in nose. Add the end of light. Night.'],
  for: [['for', 'four'], 'Ffff. Or. Slide them together. Four.'],
  to: [['to', 'two', 'too'], 'Take the first sound in tap. Add ooh. Two.'],
  week: [['week', 'weak'], 'Stretch the middle. Week. Hear that long E before the last sound?'],
  write: [['write', 'right', 'rite'], 'Say ride. Swap the last sound for the one in hat. Right.'],
  one: [['one', 'won'], 'Start with the sound in we. Add un. One.'],
  new: [['new', 'knew'], 'Start like nose. Change the rest to ooh. New.'],
  threw: [['through', 'threw'], 'Start like three. Three. Change the vowel to ooh. Through.'],
  whole: [['hole', 'whole'], 'Say old. Drop the last sound. Add a puff of air. Hole.'],
  peace: [['peace', 'piece'], 'Say pea. Now add a hiss. Sss. Peace.'],
  whisper: [['whisper'], 'Whis. Per. Whisper. Listen for the start of which.'],
  quiet: [['quiet'], 'Quiet. Two beats, with a tiny tap at the end.'],
  gentle: [['gentle'], 'Gentle. Hear how it starts like giant?'],
  softly: [['softly'], 'Soft. Lee. Softly. Keep that little T in the middle.'],
  babies: [['babies'], 'One baby. Two babies. Hear the buzz at the end?'],
  families: [['families'], 'One family. Two families. Can you hear the ending change?'],
  copies: [['copies'], 'One copy. Two copies. Listen for that final buzz.'],
  cities: [['cities'], 'One city. Two cities. Listen to the end. Cities.'],
}

export const guides = {
  ...Object.fromEntries(Object.entries(sounds).map(([k, [, line]]) => ['blend-' + k, line])),
  'tip-see': 'To see with your eyes, two E’s work together. See.',
  'tip-sea': 'In the salty sea, E and A make that same sound. Sea.',
  'fold-filled': 'Look at the lower strip. Count just the blocks with dots.',
  'fold-all': 'Now count the whole bottom row. Empty blocks count too.',
  'fold-join': 'Bigger blocks, fewer of them. The filled length hasn’t changed!',
  'fold-split': 'Twice as many pieces. Each one’s half the size.',
  'fold-half': 'Four eighths. Join them in pairs. Two quarters! Join again. One half.',
  'fold-retry': 'Let’s follow the little numbers along the bottom strip.',
}
