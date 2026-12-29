// Each station belongs to one browsable shelf. The rest of the atlas stays in story order.
const range = (i, j) => Array.from({ length: j - i + 1 }, (_, n) => i + n)
export const topics = [
  [
    'Pairs and doubles',
    'PawPrint',
    [...range(0, 8), 36, 81, 87],
    'How can we check the total without starting at one?',
  ],
  [
    'Fives and tens',
    'BatteryCharging',
    [...range(9, 26), 38],
    'Can you tap each group as you say the next total?',
  ],
  [
    'Place value and order',
    'Blocks',
    [27, 28, 29, 30, 83, 156],
    'Which digit tells you most about the size of this number?',
  ],
  [
    'Adding and subtracting',
    'Plus',
    [31, 32, 33, 34, 35, 82, 143, 158],
    'Can you undo the last step to check it?',
  ],
  [
    'Times tables',
    'Asterisk',
    [37, 39, 40, 84, 85, 86, 88, 90, 91, 92, 96, 136, 147, 154],
    'What smaller fact could you use to work this one out?',
  ],
  [
    'Sharing and fractions',
    'Divide',
    [41, 42, 43, 89, 93, 94, 95, 139, 141, 159],
    'How can you show that the parts are equal?',
  ],
  [
    'Clocks and how long things take',
    'Clock3',
    [45, 46, 47, 52, 53, 102, 103, 104, 151, 152],
    'What time did we start with? Can you show the jumps on a clock?',
  ],
  [
    'Money and measures',
    'Ruler',
    [48, 49, 50, 51, 99, 100, 101, 145, 146],
    'Which unit will you use? What would change in a smaller unit?',
  ],
  [
    'Multi-step problems',
    'Route',
    [44, 97, 98, 105, 106, 107, 140, 149],
    'Can you tell the story of each step in the calculation?',
  ],
  [
    'Finding details',
    'Search',
    [54, 61, 63, 72, 108, 116, 117, 126, 135, 157, 160],
    'Which words or details rule out the other choices?',
  ],
  [
    'Meaning and vocabulary',
    'BookOpen',
    [55, 64, 69, 73, 109, 112, 129, 138, 153],
    'Which other word would keep the meaning of this line?',
  ],
  [
    'Evidence and inference',
    'Lightbulb',
    [68, 76, 79, 118, 123, 124, 130, 131, 132, 133],
    'Which clue made you think that? What could we still be unsure about?',
  ],
  [
    'Building sentences',
    'ToyBrick',
    [56, 59, 62, 65, 71, 74, 80, 110, 113, 122, 125, 128, 134, 137, 155, 161],
    'What would you say out loud? How do you know where the sentence ends?',
  ],
  ['Grammar', 'Feather', [60, 67, 114, 115, 121], 'Which word helped you decide who is acting, or when?'],
  [
    'Punctuation',
    'PencilLine',
    [57, 66, 77, 120, 127],
    'Try reading the whole sentence aloud. What job is the mark doing?',
  ],
  [
    'Spelling and sound',
    'AudioWaveform',
    [58, 70, 75, 78, 111, 148],
    'What does this word mean here? Can you use it in another sentence?',
  ],
  ['Sequencing', 'ListRestart', [119, 142, 144, 150], 'Which action has to happen first? How do you know?'],
].map(([name, icon, ids, prompt], i) => ({ name, icon, ids, prompt, reading: i >= 9 }))
