export type Challenge = {
  title: string // short imperative, under 31 chars
  text: string // up to ~150 characters of story / clues / word problem in English
  ask: string // direct question, up to 75 chars
  choices: string[] // choose one, correct FIRST then two plausible distractors. Shuffled by UI.
  order?: boolean // instead of multiple choice, user taps every tile to form this exact sequence (2-6 tiles)
  hint: string // concise, model approach, <=115 characters
  why: string // concise in-world result/explanation, <=120 characters
  visual?:
    | { kind: 'fraction'; total: number; lit: number }
    | { kind: 'clock'; hour: number; minute: number }
    | { kind: 'groups'; count: number; each: number }
  skill: string // adult-facing short name
}
export type Mission = (index: number, seed: number) => Challenge
